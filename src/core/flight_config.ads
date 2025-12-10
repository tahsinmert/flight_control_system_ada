-------------------------------------------------------------------------------
--  Flight Control System - Configuration Package
--
--  This package contains system-wide configuration parameters.
--  All adjustable values are centrally defined here.
-------------------------------------------------------------------------------

with Flight_Types; use Flight_Types;

package Flight_Config is

   --=========================================================================
   --  Simulation Configuration
   --=========================================================================

   --  Simulation time step (seconds)
   Simulation_Time_Step : constant Float_64 := 0.01;

   --  Maximum simulation time (seconds)
   Max_Simulation_Time : constant Float_64 := 3600.0;

   --=========================================================================
   --  Sensor Configuration
   --=========================================================================

   --  IMU Sensor
   IMU_Noise_Level      : constant Float_64 := 0.01;
   IMU_Drift_Rate       : constant Float_64 := 0.001;
   IMU_Sample_Rate      : constant Milliseconds := 10;

   --  Barometer
   Baro_Noise_Level     : constant Float_64 := 0.5;
   Baro_Sample_Rate     : constant Milliseconds := 20;

   --  Airspeed Sensor
   Airspeed_Noise_Level : constant Float_64 := 0.2;
   Airspeed_Sample_Rate : constant Milliseconds := 20;

   --=========================================================================
   --  PID Control Configuration
   --=========================================================================

   --  Pitch PID defaults
   Pitch_Kp_Default     : constant PID_Gain_Type := 2.0;
   Pitch_Ki_Default     : constant PID_Gain_Type := 0.5;
   Pitch_Kd_Default     : constant PID_Gain_Type := 0.1;

   --  Roll PID defaults
   Roll_Kp_Default      : constant PID_Gain_Type := 2.5;
   Roll_Ki_Default      : constant PID_Gain_Type := 0.3;
   Roll_Kd_Default      : constant PID_Gain_Type := 0.15;

   --  Yaw PID defaults
   Yaw_Kp_Default       : constant PID_Gain_Type := 1.5;
   Yaw_Ki_Default       : constant PID_Gain_Type := 0.2;
   Yaw_Kd_Default       : constant PID_Gain_Type := 0.08;

   --  PID output limits
   PID_Output_Limit     : constant Float_64 := 1.0;
   PID_Integral_Limit   : constant Float_64 := 10.0;

   --=========================================================================
   --  Alarm Thresholds
   --=========================================================================

   --  Altitude alarms
   Min_Safe_Altitude    : constant Altitude_Type := 500.0;
   Max_Safe_Altitude    : constant Altitude_Type := 40000.0;

   --  Speed alarms
   Stall_Speed          : constant Speed_Type := 60.0;
   Max_Safe_Speed       : constant Speed_Type := 350.0;

   --  Attitude alarms
   Max_Pitch_Angle      : constant Float_64 := 30.0;
   Max_Roll_Angle       : constant Float_64 := 60.0;

   --=========================================================================
   --  Task Timing Configuration
   --=========================================================================

   --  Task periods (milliseconds)
   Sensor_Task_Period   : constant Milliseconds := 10;
   Control_Task_Period  : constant Milliseconds := 20;
   Command_Task_Period  : constant Milliseconds := 100;
   Logger_Task_Period   : constant Milliseconds := 100;
   GUI_Task_Period      : constant Milliseconds := 33;

   --=========================================================================
   --  Telemetry Configuration
   --=========================================================================

   --  Log buffer size
   Telemetry_Buffer_Size : constant := 1000;

   --  Log file path
   Log_File_Path : constant String := "flight_log.txt";

   --=========================================================================
   --  GUI Configuration
   --=========================================================================

   --  Window dimensions
   Window_Width         : constant := 1200;
   Window_Height        : constant := 800;

   --  Update rates
   Display_Refresh_Rate : constant Milliseconds := 33;

end Flight_Config;
