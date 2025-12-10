-------------------------------------------------------------------------------
--  Flight Control System - Shared Data Package
--
--  Protected objects for inter-task data sharing.
--  Provides thread-safe data access.
-------------------------------------------------------------------------------

with Flight_Types; use Flight_Types;
with IMU_Sensor;
with Barometer_Sensor;
with Airspeed_Sensor;
with Flight_Controller;
with Telemetry;

package Shared_Data is

   --=========================================================================
   --  Simulation Control (Protected Object)
   --=========================================================================

   protected Simulation_Control is
      --  Get/set simulation state
      procedure Set_State (State : Simulation_State);
      function Get_State return Simulation_State;

      --  Start/Stop
      procedure Start;
      procedure Stop;
      procedure Pause;
      procedure Resume;

      --  Is running?
      function Is_Running return Boolean;
      function Is_Paused return Boolean;

      --  Shutdown signal
      procedure Request_Shutdown;
      function Shutdown_Requested return Boolean;

   private
      Current_State : Simulation_State := Stopped;
      Shutdown_Flag : Boolean := False;
   end Simulation_Control;

   --=========================================================================
   --  Sensor Data (Protected Object)
   --=========================================================================

   protected Sensor_Data is
      --  Get/set IMU data
      procedure Set_IMU (Data : IMU_Sensor.IMU_Data);
      function Get_IMU return IMU_Sensor.IMU_Data;

      --  Get/set barometer data
      procedure Set_Barometer (Data : Barometer_Sensor.Barometer_Data);
      function Get_Barometer return Barometer_Sensor.Barometer_Data;

      --  Get/set airspeed sensor data
      procedure Set_Airspeed (Data : Airspeed_Sensor.Airspeed_Data);
      function Get_Airspeed return Airspeed_Sensor.Airspeed_Data;

      --  Get orientation (from IMU)
      function Get_Orientation return Orientation_Type;

      --  Get altitude (from barometer)
      function Get_Altitude return Altitude_Type;

      --  Get airspeed
      function Get_IAS return Speed_Type;

   private
      IMU_Data_Cache : IMU_Sensor.IMU_Data;
      Baro_Data_Cache : Barometer_Sensor.Barometer_Data;
      Airspeed_Data_Cache : Airspeed_Sensor.Airspeed_Data;
   end Sensor_Data;

   --=========================================================================
   --  Control Data (Protected Object)
   --=========================================================================

   protected Control_Data is
      --  Set target attitude
      procedure Set_Setpoint (Setpoint : Flight_Controller.Attitude_Setpoint);
      function Get_Setpoint return Flight_Controller.Attitude_Setpoint;

      --  Get control outputs
      procedure Set_Outputs (Outputs : Flight_Controller.Control_Outputs);
      function Get_Outputs return Flight_Controller.Control_Outputs;

      --  Set control mode
      procedure Set_Mode (Mode : Flight_Controller.Control_Mode);
      function Get_Mode return Flight_Controller.Control_Mode;

      --  Set PID gains
      procedure Set_Pitch_PID (Kp, Ki, Kd : PID_Gain_Type);
      procedure Set_Roll_PID (Kp, Ki, Kd : PID_Gain_Type);
      procedure Set_Yaw_PID (Kp, Ki, Kd : PID_Gain_Type);

      --  Get PID gains
      function Get_Pitch_Kp return PID_Gain_Type;
      function Get_Pitch_Ki return PID_Gain_Type;
      function Get_Pitch_Kd return PID_Gain_Type;
      function Get_Roll_Kp return PID_Gain_Type;
      function Get_Roll_Ki return PID_Gain_Type;
      function Get_Roll_Kd return PID_Gain_Type;
      function Get_Yaw_Kp return PID_Gain_Type;
      function Get_Yaw_Ki return PID_Gain_Type;
      function Get_Yaw_Kd return PID_Gain_Type;

      --  PID update pending?
      function PID_Update_Pending return Boolean;
      procedure Clear_PID_Update_Flag;

   private
      Current_Setpoint : Flight_Controller.Attitude_Setpoint;
      Current_Outputs : Flight_Controller.Control_Outputs;
      Current_Mode : Flight_Controller.Control_Mode :=
                     Flight_Controller.Mode_Stabilize;

      --  PID gains
      Pitch_Kp, Pitch_Ki, Pitch_Kd : PID_Gain_Type := 1.0;
      Roll_Kp, Roll_Ki, Roll_Kd : PID_Gain_Type := 1.0;
      Yaw_Kp, Yaw_Ki, Yaw_Kd : PID_Gain_Type := 1.0;

      --  Update flag
      PID_Update_Flag : Boolean := False;
   end Control_Data;

   --=========================================================================
   --  Telemetry Data (Protected Object)
   --=========================================================================

   protected Telemetry_Data is
      --  Update telemetry data
      procedure Update (Data : Telemetry.Telemetry_Data);
      function Get return Telemetry.Telemetry_Data;

      --  Get/set alarm state
      procedure Set_Alarm (Alarm : Alarm_Type);
      function Get_Alarm return Alarm_Type;
      procedure Clear_Alarm;

   private
      Current_Data : Telemetry.Telemetry_Data;
   end Telemetry_Data;

   --=========================================================================
   --  Command Queue (Protected Object)
   --=========================================================================

   type Command_Type is (
      Cmd_None,
      Cmd_Start,
      Cmd_Stop,
      Cmd_Pause,
      Cmd_Resume,
      Cmd_Reset,
      Cmd_Calibrate,
      Cmd_Set_Mode,
      Cmd_Update_PID,
      Cmd_Set_Altitude,
      Cmd_Set_Airspeed,
      Cmd_Apply_Turbulence
   );

   type Command_Record is record
      Command : Command_Type := Cmd_None;
      Float_Param : Float_64 := 0.0;
      Mode_Param : Flight_Controller.Control_Mode :=
                   Flight_Controller.Mode_Stabilize;
   end record;

   --  Command queue size
   Queue_Size : constant := 32;
   type Command_Array is array (1 .. Queue_Size) of Command_Record;

   protected Command_Queue is
      --  Add command
      procedure Push (Cmd : Command_Record);

      --  Get command (if available)
      entry Pop (Cmd : out Command_Record);

      --  Is queue empty?
      function Is_Empty return Boolean;

      --  Clear queue
      procedure Clear;

   private

      Commands : Command_Array;
      Head : Natural := 0;
      Tail : Natural := 0;
      Count : Natural := 0;
   end Command_Queue;

end Shared_Data;
