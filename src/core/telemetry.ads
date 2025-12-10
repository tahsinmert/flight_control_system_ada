-------------------------------------------------------------------------------
--  Flight Control System - Telemetry Package
--
--  Manages and stores telemetry data.
--  Centrally collects all sensor and control data.
-------------------------------------------------------------------------------

with Flight_Types; use Flight_Types;
with Sensor_Base; use Sensor_Base;
with IMU_Sensor;
with Barometer_Sensor;
with Airspeed_Sensor;
with Flight_Controller;
with PID_Controller;

package Telemetry is

   --=========================================================================
   --  Telemetry Data Structure
   --=========================================================================

   --  Main telemetry data
   type Telemetry_Data is record
      --  Timestamp
      Timestamp       : Timestamp_Type := 0.0;

      --  Flight data
      Airspeed        : Speed_Type := 0.0;
      True_Airspeed   : Speed_Type := 0.0;
      Altitude        : Altitude_Type := 0.0;
      Vertical_Speed  : Float_64 := 0.0;

      --  Orientation
      Pitch           : Pitch_Type := 0.0;
      Roll            : Roll_Type := 0.0;
      Yaw             : Yaw_Type := 0.0;

      --  Acceleration and angular rates
      Accel_X         : Acceleration_Type := 0.0;
      Accel_Y         : Acceleration_Type := 0.0;
      Accel_Z         : Acceleration_Type := 1.0;
      Gyro_X          : Angular_Rate_Type := 0.0;
      Gyro_Y          : Angular_Rate_Type := 0.0;
      Gyro_Z          : Angular_Rate_Type := 0.0;

      --  PID outputs
      Elevator_Output : Control_Output_Type := 0.0;
      Aileron_Output  : Control_Output_Type := 0.0;
      Rudder_Output   : Control_Output_Type := 0.0;

      --  PID error values
      Pitch_Error     : Float_64 := 0.0;
      Roll_Error      : Float_64 := 0.0;
      Yaw_Error       : Float_64 := 0.0;

      --  Sensor health status
      IMU_Health      : Sensor_Health := Healthy;
      Baro_Health     : Sensor_Health := Healthy;
      Airspeed_Health : Sensor_Health := Healthy;

      --  System status
      Sys_Status      : Flight_Types.System_Status := Status_OK;
      Alarm_State     : Alarm_Type := No_Alarm;
      Sim_State       : Flight_Types.Simulation_State := Stopped;

      --  Control mode
      Control_Mode    : Flight_Controller.Control_Mode :=
                        Flight_Controller.Mode_Stabilize;

      --  Environmental data
      Temperature     : Temperature_Type := 15.0;
      Pressure        : Pressure_Type := 1013.25;
      Mach_Number     : Float_64 := 0.0;
   end record;

   --=========================================================================
   --  Telemetry Log Entry
   --=========================================================================

   Max_Log_Message_Length : constant := 256;

   subtype Log_Message is String (1 .. Max_Log_Message_Length);

   type Log_Level is (
      Log_Debug,
      Log_Info,
      Log_Warning,
      Log_Error,
      Log_Critical
   );

   type Log_Entry is record
      Timestamp : Timestamp_Type := 0.0;
      Level     : Log_Level := Log_Info;
      Message   : Log_Message := (others => ' ');
      Length    : Natural := 0;
   end record;

   --=========================================================================
   --  Public Interface
   --=========================================================================

   --  Initialize telemetry system
   procedure Initialize;

   --  Update telemetry data
   procedure Update;

   --  Get current telemetry data
   function Get_Data return Telemetry_Data;

   --  Set/get simulation state
   procedure Set_Simulation_State (State : Flight_Types.Simulation_State);
   function Get_Simulation_State return Flight_Types.Simulation_State;

   --  Set/get alarm state
   procedure Set_Alarm (Alarm : Alarm_Type);
   function Get_Alarm return Alarm_Type;
   procedure Clear_Alarm;

   --  Set/get system status
   procedure Set_System_Status (Status : System_Status);
   function Get_System_Status return System_Status;

   --=========================================================================
   --  Log Functions
   --=========================================================================

   --  Add log message
   procedure Log (Level : Log_Level; Message : String);

   --  Shortcut log functions
   procedure Log_Debug (Message : String);
   procedure Log_Info (Message : String);
   procedure Log_Warning (Message : String);
   procedure Log_Error (Message : String);
   procedure Log_Critical (Message : String);

   --  Get last log entry
   function Get_Last_Log return Log_Entry;

   --  Get log count
   function Get_Log_Count return Natural;

   --=========================================================================
   --  Alarm Controls
   --=========================================================================

   --  Check alarm thresholds
   procedure Check_Alarms;

   --  Check if specific alarm is active
   function Is_Alarm_Active (Alarm : Alarm_Type) return Boolean;

end Telemetry;
