-------------------------------------------------------------------------------
--  Flight Control System - IMU Sensor Package
--
--  IMU (Inertial Measurement Unit) sensor simulation.
--  Generates accelerometer and gyroscope data.
--  Calculates pitch, roll, yaw angles.
-------------------------------------------------------------------------------

with Flight_Types; use Flight_Types;
with Sensor_Base; use Sensor_Base;

package IMU_Sensor is

   --=========================================================================
   --  IMU Data Types
   --=========================================================================

   --  Accelerometer data (in g)
   type Accelerometer_Data is record
      X : Acceleration_Type := 0.0;
      Y : Acceleration_Type := 0.0;
      Z : Acceleration_Type := 1.0;
   end record;

   --  Gyroscope data (degrees/second)
   type Gyroscope_Data is record
      X : Angular_Rate_Type := 0.0;
      Y : Angular_Rate_Type := 0.0;
      Z : Angular_Rate_Type := 0.0;
   end record;

   --  Full IMU data
   type IMU_Data is record
      Accelerometer : Accelerometer_Data;
      Gyroscope     : Gyroscope_Data;
      Orientation   : Orientation_Type;
      Temperature   : Temperature_Type := 25.0;
      State         : Sensor_State := (
         ID            => Sensor_IMU,
         Health        => Healthy,
         Status        => Status_OK,
         others        => <>
      );
      Timestamp     : Timestamp_Type := 0.0;
   end record;

   --=========================================================================
   --  IMU Simulation State
   --=========================================================================

   --  Internal state for IMU simulation
   type IMU_Simulation_State is private;

   --=========================================================================
   --  Public Interface
   --=========================================================================

   --  Initialize IMU
   procedure Initialize (
      Noise_Level : Float_64 := 0.01;
      Drift_Rate  : Float_64 := 0.001
   );

   --  Reset IMU
   procedure Reset;

   --  Update IMU data (call each loop)
   procedure Update (Delta_Time : Float_64);

   --  Get current IMU data
   function Get_Data return IMU_Data;

   --  Get current orientation
   function Get_Orientation return Orientation_Type;

   --  Get accelerometer data
   function Get_Accelerometer return Accelerometer_Data;

   --  Get gyroscope data
   function Get_Gyroscope return Gyroscope_Data;

   --  Get sensor state
   function Get_State return Sensor_State;

   --  Get sensor health
   function Get_Health return Sensor_Health;

   --=========================================================================
   --  Simulation Controls
   --=========================================================================

   --  Set target orientation (for simulation)
   procedure Set_Target_Orientation (
      Target_Pitch : Pitch_Type;
      Target_Roll  : Roll_Type;
      Target_Yaw   : Yaw_Type
   );

   --  Add motion simulation
   procedure Apply_Motion (
      Pitch_Rate : Angular_Rate_Type;
      Roll_Rate  : Angular_Rate_Type;
      Yaw_Rate   : Angular_Rate_Type
   );

   --  Add turbulence
   procedure Apply_Turbulence (Intensity : Float_64);

   --  Set noise level
   procedure Set_Noise_Level (Level : Float_64);

   --  Calibrate
   procedure Calibrate;

private

   type IMU_Simulation_State is record
      --  Current values
      Current_Pitch : Float_64 := 0.0;
      Current_Roll  : Float_64 := 0.0;
      Current_Yaw   : Float_64 := 0.0;

      --  Target values
      Target_Pitch  : Float_64 := 0.0;
      Target_Roll   : Float_64 := 0.0;
      Target_Yaw    : Float_64 := 0.0;

      --  Angular rates
      Pitch_Rate    : Float_64 := 0.0;
      Roll_Rate     : Float_64 := 0.0;
      Yaw_Rate      : Float_64 := 0.0;

      --  Drift accumulation
      Pitch_Drift   : Float_64 := 0.0;
      Roll_Drift    : Float_64 := 0.0;
      Yaw_Drift     : Float_64 := 0.0;

      --  Simulation parameters
      Noise_Level   : Float_64 := 0.01;
      Drift_Rate    : Float_64 := 0.001;
      Turbulence    : Float_64 := 0.0;

      --  Total simulation time
      Total_Time    : Float_64 := 0.0;

      --  Calibration data
      Calibration   : Calibration_Data := (others => <>);

      --  Initialized flag
      Is_Initialized : Boolean := False;
   end record;

end IMU_Sensor;
