-------------------------------------------------------------------------------
--  Flight Control System - Shared Data Package Body
-------------------------------------------------------------------------------

with Flight_Config;

package body Shared_Data is

   --=========================================================================
   --  Simulation_Control Implementation
   --=========================================================================

   protected body Simulation_Control is

      procedure Set_State (State : Simulation_State) is
      begin
         Current_State := State;
      end Set_State;

      function Get_State return Simulation_State is
      begin
         return Current_State;
      end Get_State;

      procedure Start is
      begin
         Current_State := Running;
      end Start;

      procedure Stop is
      begin
         Current_State := Stopped;
      end Stop;

      procedure Pause is
      begin
         if Current_State = Running then
            Current_State := Paused;
         end if;
      end Pause;

      procedure Resume is
      begin
         if Current_State = Paused then
            Current_State := Running;
         end if;
      end Resume;

      function Is_Running return Boolean is
      begin
         return Current_State = Running;
      end Is_Running;

      function Is_Paused return Boolean is
      begin
         return Current_State = Paused;
      end Is_Paused;

      procedure Request_Shutdown is
      begin
         Shutdown_Flag := True;
         Current_State := Stopped;
      end Request_Shutdown;

      function Shutdown_Requested return Boolean is
      begin
         return Shutdown_Flag;
      end Shutdown_Requested;

   end Simulation_Control;

   --=========================================================================
   --  Sensor_Data Implementation
   --=========================================================================

   protected body Sensor_Data is

      procedure Set_IMU (Data : IMU_Sensor.IMU_Data) is
      begin
         IMU_Data_Cache := Data;
      end Set_IMU;

      function Get_IMU return IMU_Sensor.IMU_Data is
      begin
         return IMU_Data_Cache;
      end Get_IMU;

      procedure Set_Barometer (Data : Barometer_Sensor.Barometer_Data) is
      begin
         Baro_Data_Cache := Data;
      end Set_Barometer;

      function Get_Barometer return Barometer_Sensor.Barometer_Data is
      begin
         return Baro_Data_Cache;
      end Get_Barometer;

      procedure Set_Airspeed (Data : Airspeed_Sensor.Airspeed_Data) is
      begin
         Airspeed_Data_Cache := Data;
      end Set_Airspeed;

      function Get_Airspeed return Airspeed_Sensor.Airspeed_Data is
      begin
         return Airspeed_Data_Cache;
      end Get_Airspeed;

      function Get_Orientation return Orientation_Type is
      begin
         return IMU_Data_Cache.Orientation;
      end Get_Orientation;

      function Get_Altitude return Altitude_Type is
      begin
         return Baro_Data_Cache.Altitude;
      end Get_Altitude;

      function Get_IAS return Speed_Type is
      begin
         return Airspeed_Data_Cache.IAS;
      end Get_IAS;

   end Sensor_Data;

   --=========================================================================
   --  Control_Data Implementation
   --=========================================================================

   protected body Control_Data is

      procedure Set_Setpoint (Setpoint : Flight_Controller.Attitude_Setpoint) is
      begin
         Current_Setpoint := Setpoint;
      end Set_Setpoint;

      function Get_Setpoint return Flight_Controller.Attitude_Setpoint is
      begin
         return Current_Setpoint;
      end Get_Setpoint;

      procedure Set_Outputs (Outputs : Flight_Controller.Control_Outputs) is
      begin
         Current_Outputs := Outputs;
      end Set_Outputs;

      function Get_Outputs return Flight_Controller.Control_Outputs is
      begin
         return Current_Outputs;
      end Get_Outputs;

      procedure Set_Mode (Mode : Flight_Controller.Control_Mode) is
      begin
         Current_Mode := Mode;
      end Set_Mode;

      function Get_Mode return Flight_Controller.Control_Mode is
      begin
         return Current_Mode;
      end Get_Mode;

      procedure Set_Pitch_PID (Kp, Ki, Kd : PID_Gain_Type) is
      begin
         Pitch_Kp := Kp;
         Pitch_Ki := Ki;
         Pitch_Kd := Kd;
         PID_Update_Flag := True;
      end Set_Pitch_PID;

      procedure Set_Roll_PID (Kp, Ki, Kd : PID_Gain_Type) is
      begin
         Roll_Kp := Kp;
         Roll_Ki := Ki;
         Roll_Kd := Kd;
         PID_Update_Flag := True;
      end Set_Roll_PID;

      procedure Set_Yaw_PID (Kp, Ki, Kd : PID_Gain_Type) is
      begin
         Yaw_Kp := Kp;
         Yaw_Ki := Ki;
         Yaw_Kd := Kd;
         PID_Update_Flag := True;
      end Set_Yaw_PID;

      function Get_Pitch_Kp return PID_Gain_Type is
      begin
         return Pitch_Kp;
      end Get_Pitch_Kp;

      function Get_Pitch_Ki return PID_Gain_Type is
      begin
         return Pitch_Ki;
      end Get_Pitch_Ki;

      function Get_Pitch_Kd return PID_Gain_Type is
      begin
         return Pitch_Kd;
      end Get_Pitch_Kd;

      function Get_Roll_Kp return PID_Gain_Type is
      begin
         return Roll_Kp;
      end Get_Roll_Kp;

      function Get_Roll_Ki return PID_Gain_Type is
      begin
         return Roll_Ki;
      end Get_Roll_Ki;

      function Get_Roll_Kd return PID_Gain_Type is
      begin
         return Roll_Kd;
      end Get_Roll_Kd;

      function Get_Yaw_Kp return PID_Gain_Type is
      begin
         return Yaw_Kp;
      end Get_Yaw_Kp;

      function Get_Yaw_Ki return PID_Gain_Type is
      begin
         return Yaw_Ki;
      end Get_Yaw_Ki;

      function Get_Yaw_Kd return PID_Gain_Type is
      begin
         return Yaw_Kd;
      end Get_Yaw_Kd;

      function PID_Update_Pending return Boolean is
      begin
         return PID_Update_Flag;
      end PID_Update_Pending;

      procedure Clear_PID_Update_Flag is
      begin
         PID_Update_Flag := False;
      end Clear_PID_Update_Flag;

   end Control_Data;

   --=========================================================================
   --  Telemetry_Data Implementation
   --=========================================================================

   protected body Telemetry_Data is

      procedure Update (Data : Telemetry.Telemetry_Data) is
      begin
         Current_Data := Data;
      end Update;

      function Get return Telemetry.Telemetry_Data is
      begin
         return Current_Data;
      end Get;

      procedure Set_Alarm (Alarm : Alarm_Type) is
      begin
         Current_Data.Alarm_State := Alarm;
      end Set_Alarm;

      function Get_Alarm return Alarm_Type is
      begin
         return Current_Data.Alarm_State;
      end Get_Alarm;

      procedure Clear_Alarm is
      begin
         Current_Data.Alarm_State := No_Alarm;
      end Clear_Alarm;

   end Telemetry_Data;

   --=========================================================================
   --  Command_Queue Implementation
   --=========================================================================

   protected body Command_Queue is

      procedure Push (Cmd : Command_Record) is
      begin
         if Count < Queue_Size then
            Tail := (Tail mod Queue_Size) + 1;
            Commands (Tail) := Cmd;
            Count := Count + 1;
         end if;
      end Push;

      entry Pop (Cmd : out Command_Record) when Count > 0 is
      begin
         Head := (Head mod Queue_Size) + 1;
         Cmd := Commands (Head);
         Count := Count - 1;
      end Pop;

      function Is_Empty return Boolean is
      begin
         return Count = 0;
      end Is_Empty;

      procedure Clear is
      begin
         Head := 0;
         Tail := 0;
         Count := 0;
      end Clear;

   end Command_Queue;

end Shared_Data;
