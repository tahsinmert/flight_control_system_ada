-------------------------------------------------------------------------------
--  Flight Control System - IMU Sensor Package Body
-------------------------------------------------------------------------------

with Random_Utils;
with Math_Utils;
with Ada.Real_Time;

package body IMU_Sensor is

   --  Global simulation state
   Sim_State : IMU_Simulation_State;

   --  Current IMU data
   Current_Data : IMU_Data;

   ---------------------------------------------------------------------------
   procedure Initialize (
      Noise_Level : Float_64 := 0.01;
      Drift_Rate  : Float_64 := 0.001
   ) is
   begin
      Random_Utils.Initialize_Random_From_Clock;

      Sim_State := (
         Current_Pitch  => 0.0,
         Current_Roll   => 0.0,
         Current_Yaw    => 0.0,
         Target_Pitch   => 0.0,
         Target_Roll    => 0.0,
         Target_Yaw     => 0.0,
         Pitch_Rate     => 0.0,
         Roll_Rate      => 0.0,
         Yaw_Rate       => 0.0,
         Pitch_Drift    => 0.0,
         Roll_Drift     => 0.0,
         Yaw_Drift      => 0.0,
         Noise_Level    => Noise_Level,
         Drift_Rate     => Drift_Rate,
         Turbulence     => 0.0,
         Total_Time     => 0.0,
         Calibration    => (Is_Valid => False, others => <>),
         Is_Initialized => True
      );

      Current_Data := (
         Accelerometer => (X => 0.0, Y => 0.0, Z => 1.0),
         Gyroscope     => (X => 0.0, Y => 0.0, Z => 0.0),
         Orientation   => (Pitch => 0.0, Roll => 0.0, Yaw => 0.0),
         Temperature   => 25.0,
         State         => (
            ID            => Sensor_IMU,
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
      Initialize (Sim_State.Noise_Level, Sim_State.Drift_Rate);
   end Reset;

   ---------------------------------------------------------------------------
   procedure Update (Delta_Time : Float_64) is
      use Math_Utils;

      Smooth_Factor : constant Float_64 := 0.1;

      --  Noise and drift
      Pitch_Noise : Float_64;
      Roll_Noise  : Float_64;
      Yaw_Noise   : Float_64;

      --  Turbulence effects
      Turb_Pitch : Float_64 := 0.0;
      Turb_Roll  : Float_64 := 0.0;
      Turb_Yaw   : Float_64 := 0.0;
   begin
      if not Sim_State.Is_Initialized then
         Initialize;
      end if;

      --  Update total time
      Sim_State.Total_Time := Sim_State.Total_Time + Delta_Time;

      --  Generate noise
      Pitch_Noise := Random_Utils.Gaussian_Noise (0.0, Sim_State.Noise_Level);
      Roll_Noise := Random_Utils.Gaussian_Noise (0.0, Sim_State.Noise_Level);
      Yaw_Noise := Random_Utils.Gaussian_Noise (0.0, Sim_State.Noise_Level);

      --  Update drift
      Sim_State.Pitch_Drift := Random_Utils.Simulate_Drift (
         Sim_State.Pitch_Drift, Sim_State.Drift_Rate, Delta_Time);
      Sim_State.Roll_Drift := Random_Utils.Simulate_Drift (
         Sim_State.Roll_Drift, Sim_State.Drift_Rate, Delta_Time);
      Sim_State.Yaw_Drift := Random_Utils.Simulate_Drift (
         Sim_State.Yaw_Drift, Sim_State.Drift_Rate, Delta_Time);

      --  Calculate turbulence
      if Sim_State.Turbulence > 0.0 then
         Turb_Pitch := Random_Utils.White_Noise (Sim_State.Turbulence * 5.0);
         Turb_Roll := Random_Utils.White_Noise (Sim_State.Turbulence * 8.0);
         Turb_Yaw := Random_Utils.White_Noise (Sim_State.Turbulence * 3.0);
      end if;

      --  Move current values toward target (smooth transition)
      Sim_State.Current_Pitch := Low_Pass_Filter (
         Sim_State.Target_Pitch + Turb_Pitch,
         Sim_State.Current_Pitch,
         1.0 - Smooth_Factor
      );

      Sim_State.Current_Roll := Low_Pass_Filter (
         Sim_State.Target_Roll + Turb_Roll,
         Sim_State.Current_Roll,
         1.0 - Smooth_Factor
      );

      Sim_State.Current_Yaw := Low_Pass_Filter (
         Sim_State.Target_Yaw + Turb_Yaw,
         Sim_State.Current_Yaw,
         1.0 - Smooth_Factor
      );

      --  Apply angular rates
      Sim_State.Current_Pitch := Sim_State.Current_Pitch +
         Sim_State.Pitch_Rate * Delta_Time;
      Sim_State.Current_Roll := Sim_State.Current_Roll +
         Sim_State.Roll_Rate * Delta_Time;
      Sim_State.Current_Yaw := Sim_State.Current_Yaw +
         Sim_State.Yaw_Rate * Delta_Time;

      --  Clamp angles
      Sim_State.Current_Pitch := Math_Utils.Clamp (Sim_State.Current_Pitch, -89.0, 89.0);
      Sim_State.Current_Roll := Math_Utils.Clamp (Sim_State.Current_Roll, -179.0, 179.0);

      --  Normalize yaw
      while Sim_State.Current_Yaw > 180.0 loop
         Sim_State.Current_Yaw := Sim_State.Current_Yaw - 360.0;
      end loop;
      while Sim_State.Current_Yaw < -180.0 loop
         Sim_State.Current_Yaw := Sim_State.Current_Yaw + 360.0;
      end loop;

      --  Update orientation (with noise and drift)
      declare
         Final_Pitch : Float_64;
         Final_Roll  : Float_64;
         Final_Yaw   : Float_64;
      begin
         Final_Pitch := Sim_State.Current_Pitch +
            Sim_State.Pitch_Drift + Pitch_Noise;
         Final_Roll := Sim_State.Current_Roll +
            Sim_State.Roll_Drift + Roll_Noise;
         Final_Yaw := Sim_State.Current_Yaw +
            Sim_State.Yaw_Drift + Yaw_Noise;

         --  Check limits
         Final_Pitch := Math_Utils.Clamp (Final_Pitch, -90.0, 90.0);
         Final_Roll := Math_Utils.Clamp (Final_Roll, -180.0, 180.0);
         Final_Yaw := Math_Utils.Clamp (Final_Yaw, -180.0, 180.0);

         Current_Data.Orientation := (
            Pitch => Pitch_Type (Final_Pitch),
            Roll  => Roll_Type (Final_Roll),
            Yaw   => Yaw_Type (Final_Yaw)
         );
      end;

      --  Update accelerometer data
      --  Rotate gravity vector based on pitch and roll
      declare
         Ax, Ay, Az : Float_64;
      begin
         --  Gravity vector components based on pitch and roll
         Ax := -Sin_Deg (Sim_State.Current_Pitch);
         Ay := Sin_Deg (Sim_State.Current_Roll) *
               Cos_Deg (Sim_State.Current_Pitch);
         Az := Cos_Deg (Sim_State.Current_Roll) *
               Cos_Deg (Sim_State.Current_Pitch);

         --  Add noise
         Ax := Ax + Random_Utils.Gaussian_Noise (0.0, Sim_State.Noise_Level * 0.1);
         Ay := Ay + Random_Utils.Gaussian_Noise (0.0, Sim_State.Noise_Level * 0.1);
         Az := Az + Random_Utils.Gaussian_Noise (0.0, Sim_State.Noise_Level * 0.1);

         --  Clamp and assign
         Current_Data.Accelerometer := (
            X => Acceleration_Type (Math_Utils.Clamp (Ax, -20.0, 20.0)),
            Y => Acceleration_Type (Math_Utils.Clamp (Ay, -20.0, 20.0)),
            Z => Acceleration_Type (Math_Utils.Clamp (Az, -20.0, 20.0))
         );
      end;

      --  Update gyroscope data
      declare
         Gx, Gy, Gz : Float_64;
      begin
         Gx := Sim_State.Roll_Rate +
            Random_Utils.Gaussian_Noise (0.0, Sim_State.Noise_Level * 10.0);
         Gy := Sim_State.Pitch_Rate +
            Random_Utils.Gaussian_Noise (0.0, Sim_State.Noise_Level * 10.0);
         Gz := Sim_State.Yaw_Rate +
            Random_Utils.Gaussian_Noise (0.0, Sim_State.Noise_Level * 10.0);

         Current_Data.Gyroscope := (
            X => Angular_Rate_Type (Math_Utils.Clamp (Gx, -500.0, 500.0)),
            Y => Angular_Rate_Type (Math_Utils.Clamp (Gy, -500.0, 500.0)),
            Z => Angular_Rate_Type (Math_Utils.Clamp (Gz, -500.0, 500.0))
         );
      end;

      --  Temperature simulation (slight variation)
      declare
         Temp : Float_64 := Float_64 (Current_Data.Temperature);
      begin
         Temp := Temp + Random_Utils.Gaussian_Noise (0.0, 0.01);
         Temp := Math_Utils.Clamp (Temp, -50.0, 80.0);
         Current_Data.Temperature := Temperature_Type (Temp);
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
   function Get_Data return IMU_Data is
   begin
      return Current_Data;
   end Get_Data;

   ---------------------------------------------------------------------------
   function Get_Orientation return Orientation_Type is
   begin
      return Current_Data.Orientation;
   end Get_Orientation;

   ---------------------------------------------------------------------------
   function Get_Accelerometer return Accelerometer_Data is
   begin
      return Current_Data.Accelerometer;
   end Get_Accelerometer;

   ---------------------------------------------------------------------------
   function Get_Gyroscope return Gyroscope_Data is
   begin
      return Current_Data.Gyroscope;
   end Get_Gyroscope;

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
   procedure Set_Target_Orientation (
      Target_Pitch : Pitch_Type;
      Target_Roll  : Roll_Type;
      Target_Yaw   : Yaw_Type
   ) is
   begin
      Sim_State.Target_Pitch := Float_64 (Target_Pitch);
      Sim_State.Target_Roll := Float_64 (Target_Roll);
      Sim_State.Target_Yaw := Float_64 (Target_Yaw);
   end Set_Target_Orientation;

   ---------------------------------------------------------------------------
   procedure Apply_Motion (
      Pitch_Rate : Angular_Rate_Type;
      Roll_Rate  : Angular_Rate_Type;
      Yaw_Rate   : Angular_Rate_Type
   ) is
   begin
      Sim_State.Pitch_Rate := Float_64 (Pitch_Rate);
      Sim_State.Roll_Rate := Float_64 (Roll_Rate);
      Sim_State.Yaw_Rate := Float_64 (Yaw_Rate);
   end Apply_Motion;

   ---------------------------------------------------------------------------
   procedure Apply_Turbulence (Intensity : Float_64) is
   begin
      Sim_State.Turbulence := Math_Utils.Clamp (Intensity, 0.0, 1.0);
   end Apply_Turbulence;

   ---------------------------------------------------------------------------
   procedure Set_Noise_Level (Level : Float_64) is
   begin
      Sim_State.Noise_Level := Math_Utils.Clamp (Level, 0.0, 1.0);
   end Set_Noise_Level;

   ---------------------------------------------------------------------------
   procedure Calibrate is
   begin
      --  Simple calibration: reset current drift
      Sim_State.Pitch_Drift := 0.0;
      Sim_State.Roll_Drift := 0.0;
      Sim_State.Yaw_Drift := 0.0;

      Sim_State.Calibration.Is_Valid := True;
      Current_Data.State.Is_Calibrated := True;
   end Calibrate;

end IMU_Sensor;
