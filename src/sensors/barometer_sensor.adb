-------------------------------------------------------------------------------
--  Flight Control System - Barometer Sensor Package Body
-------------------------------------------------------------------------------

with Random_Utils;
with Math_Utils;
with Ada.Real_Time;
with Ada.Numerics.Elementary_Functions;

package body Barometer_Sensor is

   --  Global simulation state
   Sim_State : Barometer_Simulation_State;

   --  Current data
   Current_Data : Barometer_Data;

   --  ISA constants
   ISA_Sea_Level_Pressure : constant Float_64 := 1013.25;
   ISA_Sea_Level_Temp     : constant Float_64 := 288.15;
   ISA_Lapse_Rate         : constant Float_64 := 0.0065;
   ISA_Gas_Constant       : constant Float_64 := 287.05;
   ISA_Gravity            : constant Float_64 := 9.80665;

   ---------------------------------------------------------------------------
   --  Calculate altitude from pressure (barometric formula)
   ---------------------------------------------------------------------------
   function Pressure_To_Altitude (
      Pressure : Float_64;
      QNH      : Float_64
   ) return Float_64 is
      use Ada.Numerics.Elementary_Functions;

      Pressure_Ratio : Float_64;
      Altitude_Meters : Float_64;
      Exp_Val : constant Float_64 :=
         ISA_Gas_Constant * ISA_Lapse_Rate / ISA_Gravity;
   begin
      if Pressure <= 0.0 or QNH <= 0.0 then
         return 0.0;
      end if;

      Pressure_Ratio := Pressure / QNH;

      --  Troposphere formula using exp(log(x)*y) for x**y
      Altitude_Meters := (ISA_Sea_Level_Temp / ISA_Lapse_Rate) *
         (1.0 - Float_64 (Exp (Float (Log (Float (Pressure_Ratio))) *
            Float (Exp_Val))));

      --  Convert to feet
      return Altitude_Meters * 3.28084;
   end Pressure_To_Altitude;

   ---------------------------------------------------------------------------
   --  Calculate pressure from altitude
   ---------------------------------------------------------------------------
   function Altitude_To_Pressure (
      Altitude_Feet : Float_64;
      QNH           : Float_64
   ) return Float_64 is
      use Ada.Numerics.Elementary_Functions;

      Altitude_Meters : Float_64;
      Exponent : Float_64;
      Base : Float_64;
   begin
      Altitude_Meters := Altitude_Feet * 0.3048;

      --  Troposphere formula (inverse)
      Exponent := ISA_Gravity / (ISA_Gas_Constant * ISA_Lapse_Rate);
      Base := 1.0 - (ISA_Lapse_Rate * Altitude_Meters / ISA_Sea_Level_Temp);

      if Base <= 0.0 then
         return 0.0;
      end if;

      --  Use exp(log(x)*y) for x**y
      return QNH * Float_64 (Exp (Float (Log (Float (Base))) *
         Float (Exponent)));
   end Altitude_To_Pressure;

   ---------------------------------------------------------------------------
   --  Expected temperature at altitude (ISA)
   ---------------------------------------------------------------------------
   function ISA_Temperature (Altitude_Feet : Float_64) return Float_64 is
      Altitude_Meters : constant Float_64 := Altitude_Feet * 0.3048;
   begin
      return 15.0 - (ISA_Lapse_Rate * Altitude_Meters);
   end ISA_Temperature;

   ---------------------------------------------------------------------------
   procedure Initialize (
      Initial_Altitude : Altitude_Type := 0.0;
      Noise_Level      : Float_64 := 0.5
   ) is
   begin
      Random_Utils.Initialize_Random_From_Clock;

      Sim_State := (
         Current_Altitude  => Float_64 (Initial_Altitude),
         Target_Altitude   => Float_64 (Initial_Altitude),
         Climb_Rate        => 0.0,
         Previous_Altitude => Float_64 (Initial_Altitude),
         QNH               => ISA_Sea_Level_Pressure,
         Noise_Level       => Noise_Level,
         Total_Time        => 0.0,
         Is_Initialized    => True
      );

      Current_Data := (
         Pressure      => Pressure_Type (Altitude_To_Pressure (
                             Float_64 (Initial_Altitude), ISA_Sea_Level_Pressure)),
         Temperature   => Temperature_Type (ISA_Temperature (Float_64 (Initial_Altitude))),
         Altitude      => Initial_Altitude,
         Altitude_Rate => 0.0,
         QNH           => Pressure_Type (ISA_Sea_Level_Pressure),
         State         => (
            ID            => Sensor_Barometer,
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
   procedure Update (Delta_Time : Float_64) is
      use Math_Utils;

      Smooth_Factor : constant Float_64 := 0.05;
      New_Altitude  : Float_64;
      Altitude_Diff : Float_64;
   begin
      if not Sim_State.Is_Initialized then
         Initialize;
      end if;

      --  Update total time
      Sim_State.Total_Time := Sim_State.Total_Time + Delta_Time;

      --  Save previous altitude (for vertical speed)
      Sim_State.Previous_Altitude := Sim_State.Current_Altitude;

      --  Apply climb/descent
      if Abs_Val (Sim_State.Climb_Rate) > 0.1 then
         --  feet/min to feet/sec conversion
         Sim_State.Current_Altitude := Sim_State.Current_Altitude +
            (Sim_State.Climb_Rate / 60.0) * Delta_Time;
      else
         --  Smooth transition to target altitude
         Sim_State.Current_Altitude := Low_Pass_Filter (
            Sim_State.Target_Altitude,
            Sim_State.Current_Altitude,
            1.0 - Smooth_Factor
         );
      end if;

      --  Check altitude limits
      Sim_State.Current_Altitude := Math_Utils.Clamp (
         Sim_State.Current_Altitude, -1000.0, 50000.0);

      --  Add noise
      New_Altitude := Sim_State.Current_Altitude +
         Random_Utils.Gaussian_Noise (0.0, Sim_State.Noise_Level);

      --  Clamp
      New_Altitude := Math_Utils.Clamp (New_Altitude, -1000.0, 50000.0);

      --  Assign altitude
      Current_Data.Altitude := Altitude_Type (New_Altitude);

      --  Calculate pressure
      declare
         Calculated_Pressure : Float_64;
      begin
         Calculated_Pressure := Altitude_To_Pressure (New_Altitude, Sim_State.QNH);
         --  Pressure noise
         Calculated_Pressure := Calculated_Pressure +
            Random_Utils.Gaussian_Noise (0.0, Sim_State.Noise_Level * 0.1);
         Calculated_Pressure := Math_Utils.Clamp (Calculated_Pressure, 100.0, 1200.0);
         Current_Data.Pressure := Pressure_Type (Calculated_Pressure);
      end;

      --  Calculate temperature
      declare
         Calculated_Temp : Float_64;
      begin
         Calculated_Temp := ISA_Temperature (New_Altitude);
         --  Temperature noise
         Calculated_Temp := Calculated_Temp +
            Random_Utils.Gaussian_Noise (0.0, 0.1);
         Calculated_Temp := Math_Utils.Clamp (Calculated_Temp, -100.0, 100.0);
         Current_Data.Temperature := Temperature_Type (Calculated_Temp);
      end;

      --  Calculate vertical speed (feet/min)
      Altitude_Diff := Sim_State.Current_Altitude - Sim_State.Previous_Altitude;
      if Delta_Time > 0.0 then
         Current_Data.Altitude_Rate := (Altitude_Diff / Delta_Time) * 60.0;
      end if;

      --  Update QNH
      Current_Data.QNH := Pressure_Type (Sim_State.QNH);

      --  Update timestamp
      Current_Data.Timestamp := Timestamp_Type (Sim_State.Total_Time);

      --  Update sensor state
      Update_Sensor_State (Current_Data.State, True);

   exception
      when others =>
         Update_Sensor_State (Current_Data.State, False);
   end Update;

   ---------------------------------------------------------------------------
   function Get_Data return Barometer_Data is
   begin
      return Current_Data;
   end Get_Data;

   ---------------------------------------------------------------------------
   function Get_Altitude return Altitude_Type is
   begin
      return Current_Data.Altitude;
   end Get_Altitude;

   ---------------------------------------------------------------------------
   function Get_Pressure return Pressure_Type is
   begin
      return Current_Data.Pressure;
   end Get_Pressure;

   ---------------------------------------------------------------------------
   function Get_Vertical_Speed return Float_64 is
   begin
      return Current_Data.Altitude_Rate;
   end Get_Vertical_Speed;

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
   procedure Set_Target_Altitude (Target : Altitude_Type) is
   begin
      Sim_State.Target_Altitude := Float_64 (Target);
   end Set_Target_Altitude;

   ---------------------------------------------------------------------------
   procedure Set_Climb_Rate (Rate : Float_64) is
   begin
      Sim_State.Climb_Rate := Math_Utils.Clamp (Rate, -6000.0, 6000.0);
   end Set_Climb_Rate;

   ---------------------------------------------------------------------------
   procedure Set_QNH (Pressure : Pressure_Type) is
   begin
      Sim_State.QNH := Float_64 (Pressure);
   end Set_QNH;

   ---------------------------------------------------------------------------
   procedure Set_Noise_Level (Level : Float_64) is
   begin
      Sim_State.Noise_Level := Math_Utils.Clamp (Level, 0.0, 10.0);
   end Set_Noise_Level;

   ---------------------------------------------------------------------------
   procedure Calibrate (Reference_Altitude : Altitude_Type := 0.0) is
   begin
      --  Adjust QNH based on current altitude
      Sim_State.QNH := Altitude_To_Pressure (
         Float_64 (Reference_Altitude), ISA_Sea_Level_Pressure);
      Current_Data.State.Is_Calibrated := True;
   end Calibrate;

end Barometer_Sensor;
