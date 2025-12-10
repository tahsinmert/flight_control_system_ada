-------------------------------------------------------------------------------
--  Flight Control System - Airspeed Sensor Package Body
-------------------------------------------------------------------------------

with Random_Utils;
with Math_Utils;
with Ada.Real_Time;
with Ada.Numerics.Elementary_Functions;

package body Airspeed_Sensor is

   --  Global simulation state
   Sim_State : Airspeed_Simulation_State;

   --  Current data
   Current_Data : Airspeed_Data;

   --  Constants
   Speed_Of_Sound_Sea_Level : constant Float_64 := 661.5;
   Air_Density_Sea_Level    : constant Float_64 := 1.225;

   ---------------------------------------------------------------------------
   --  Calculate TAS from IAS
   ---------------------------------------------------------------------------
   function IAS_To_TAS (
      IAS         : Float_64;
      Altitude    : Float_64;
      Temperature : Float_64
   ) return Float_64 is
      use Ada.Numerics.Elementary_Functions;

      --  ISA temperature (Kelvin)
      ISA_Temp : constant Float_64 := 288.15 - 0.0065 * (Altitude * 0.3048);
      --  Actual temperature (Kelvin)
      Actual_Temp : constant Float_64 := Temperature + 273.15;

      --  Density ratio (sigma)
      Sigma : Float_64;
      Base : Float_64;
   begin
      --  Simplified density ratio calculation using exp(log(x)*y)
      Base := 1.0 - 0.0000068756 * (Altitude * 0.3048);
      if Base <= 0.0 then
         Sigma := 0.1;
      else
         Sigma := Float_64 (Exp (Float (Log (Float (Base))) * 4.2561));
      end if;

      if Sigma < 0.1 then
         Sigma := 0.1;
      end if;

      return IAS / Float_64 (Sqrt (Float (Sigma))) *
             Float_64 (Sqrt (Float (Actual_Temp / ISA_Temp)));
   end IAS_To_TAS;

   ---------------------------------------------------------------------------
   --  Calculate Mach number
   ---------------------------------------------------------------------------
   function Calculate_Mach (
      TAS         : Float_64;
      Temperature : Float_64
   ) return Float_64 is
      use Ada.Numerics.Elementary_Functions;

      Temp_Kelvin : constant Float_64 := Temperature + 273.15;
      Speed_Of_Sound : Float_64;
   begin
      if Temp_Kelvin < 200.0 then
         return 0.0;
      end if;

      Speed_Of_Sound := 38.967 * Float_64 (Sqrt (Float (Temp_Kelvin)));

      if Speed_Of_Sound < 1.0 then
         return 0.0;
      end if;

      return TAS / Speed_Of_Sound;
   end Calculate_Mach;

   ---------------------------------------------------------------------------
   --  Calculate dynamic pressure
   ---------------------------------------------------------------------------
   function Calculate_Dynamic_Pressure (IAS : Float_64) return Float_64 is
      V_Mps : constant Float_64 := IAS * 0.514444;
   begin
      return 0.5 * Air_Density_Sea_Level * V_Mps * V_Mps / 100.0;
   end Calculate_Dynamic_Pressure;

   ---------------------------------------------------------------------------
   procedure Initialize (
      Initial_Airspeed : Speed_Type := 0.0;
      Noise_Level      : Float_64 := 0.2
   ) is
   begin
      Random_Utils.Initialize_Random_From_Clock;

      Sim_State := (
         Current_Speed   => Float_64 (Initial_Airspeed),
         Target_Speed    => Float_64 (Initial_Airspeed),
         Acceleration    => 0.0,
         Noise_Level     => Noise_Level,
         Total_Time      => 0.0,
         Is_Initialized  => True
      );

      Current_Data := (
         IAS           => Initial_Airspeed,
         TAS           => Initial_Airspeed,
         Mach          => 0.0,
         Dynamic_Press => 0.0,
         State         => (
            ID            => Sensor_Airspeed,
            Health        => Healthy,
            Status        => Status_OK,
            Last_Update   => Ada.Real_Time.Clock,
            Update_Count  => 0,
            Error_Count   => 0,
            Is_Calibrated => False
         ),
         Timestamp     => 0.0
      );
   end Initialize;

   ---------------------------------------------------------------------------
   procedure Reset is
   begin
      Initialize (0.0, Sim_State.Noise_Level);
   end Reset;

   ---------------------------------------------------------------------------
   procedure Update (
      Delta_Time   : Float_64;
      Altitude     : Altitude_Type := 0.0;
      Temperature  : Temperature_Type := 15.0
   ) is
      use Math_Utils;

      Smooth_Factor : constant Float_64 := 0.1;
      New_Speed     : Float_64;
      Noisy_IAS     : Float_64;
   begin
      if not Sim_State.Is_Initialized then
         Initialize;
      end if;

      --  Update total time
      Sim_State.Total_Time := Sim_State.Total_Time + Delta_Time;

      --  Apply acceleration
      if Abs_Val (Sim_State.Acceleration) > 0.01 then
         Sim_State.Current_Speed := Sim_State.Current_Speed +
            Sim_State.Acceleration * Delta_Time;
      else
         --  Smooth transition to target speed
         Sim_State.Current_Speed := Low_Pass_Filter (
            Sim_State.Target_Speed,
            Sim_State.Current_Speed,
            1.0 - Smooth_Factor
         );
      end if;

      --  Check speed limits
      Sim_State.Current_Speed := Math_Utils.Clamp (Sim_State.Current_Speed, 0.0, 1000.0);

      --  Add noise
      Noisy_IAS := Sim_State.Current_Speed +
         Random_Utils.Gaussian_Noise (0.0, Sim_State.Noise_Level);

      --  No negative speed
      Noisy_IAS := Max (0.0, Noisy_IAS);
      Noisy_IAS := Math_Utils.Clamp (Noisy_IAS, 0.0, 1000.0);

      --  Assign IAS
      Current_Data.IAS := Speed_Type (Noisy_IAS);

      --  Calculate TAS
      declare
         Calculated_TAS : Float_64;
      begin
         Calculated_TAS := IAS_To_TAS (
            Noisy_IAS,
            Float_64 (Altitude),
            Float_64 (Temperature)
         );
         Calculated_TAS := Math_Utils.Clamp (Calculated_TAS, 0.0, 1000.0);
         Current_Data.TAS := Speed_Type (Calculated_TAS);

         --  Calculate Mach
         Current_Data.Mach := Calculate_Mach (
            Calculated_TAS, Float_64 (Temperature));
         Current_Data.Mach := Math_Utils.Clamp (Current_Data.Mach, 0.0, 3.0);
      end;

      --  Calculate dynamic pressure
      declare
         Dynamic_P : Float_64;
      begin
         Dynamic_P := Calculate_Dynamic_Pressure (Noisy_IAS);
         Dynamic_P := Math_Utils.Clamp (Dynamic_P, 0.0, 2000.0);
         Current_Data.Dynamic_Press := Pressure_Type (Dynamic_P);
      end;

      --  Update timestamp
      Current_Data.Timestamp := Timestamp_Type (Sim_State.Total_Time);

      --  Update sensor state
      Update_Sensor_State (Current_Data.State, True);

   exception
      when others =>
         Update_Sensor_State (Current_Data.State, False);
   end Update;

   ---------------------------------------------------------------------------
   function Get_Data return Airspeed_Data is
   begin
      return Current_Data;
   end Get_Data;

   ---------------------------------------------------------------------------
   function Get_IAS return Speed_Type is
   begin
      return Current_Data.IAS;
   end Get_IAS;

   ---------------------------------------------------------------------------
   function Get_TAS return Speed_Type is
   begin
      return Current_Data.TAS;
   end Get_TAS;

   ---------------------------------------------------------------------------
   function Get_Mach return Float_64 is
   begin
      return Current_Data.Mach;
   end Get_Mach;

   ---------------------------------------------------------------------------
   function Get_State return Sensor_State is
   begin
      return Current_Data.State;
   end Get_State;

   ---------------------------------------------------------------------------
   function Get_Health return Sensor_Health is
   begin
      return Current_Data.State.Health;
   end Get_Health;

   ---------------------------------------------------------------------------
   procedure Set_Target_Airspeed (Target : Speed_Type) is
   begin
      Sim_State.Target_Speed := Float_64 (Target);
   end Set_Target_Airspeed;

   ---------------------------------------------------------------------------
   procedure Set_Acceleration (Accel : Float_64) is
   begin
      Sim_State.Acceleration := Math_Utils.Clamp (Accel, -50.0, 50.0);
   end Set_Acceleration;

   ---------------------------------------------------------------------------
   procedure Set_Noise_Level (Level : Float_64) is
   begin
      Sim_State.Noise_Level := Math_Utils.Clamp (Level, 0.0, 10.0);
   end Set_Noise_Level;

   ---------------------------------------------------------------------------
   procedure Calibrate is
   begin
      Current_Data.State.Is_Calibrated := True;
   end Calibrate;

end Airspeed_Sensor;
