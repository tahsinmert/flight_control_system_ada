-------------------------------------------------------------------------------
--  Flight Control System - Telemetry Package Body
-------------------------------------------------------------------------------

with Ada.Real_Time;
with Flight_Config;

package body Telemetry is

   --  Current telemetry data
   Current_Data : Telemetry_Data;

   --  Log buffer
   Log_Buffer_Size : constant := 100;
   type Log_Buffer_Array is array (1 .. Log_Buffer_Size) of Log_Entry;
   Log_Buffer : Log_Buffer_Array;
   Log_Index : Natural := 0;
   Log_Count : Natural := 0;

   --  Initialization state
   Is_Initialized : Boolean := False;

   --  Simulation start time
   Sim_Start_Time : Ada.Real_Time.Time;

   ---------------------------------------------------------------------------
   procedure Initialize is
   begin
      Current_Data := (
         Timestamp       => 0.0,
         Airspeed        => 0.0,
         True_Airspeed   => 0.0,
         Altitude        => 0.0,
         Vertical_Speed  => 0.0,
         Pitch           => 0.0,
         Roll            => 0.0,
         Yaw             => 0.0,
         Accel_X         => 0.0,
         Accel_Y         => 0.0,
         Accel_Z         => 1.0,
         Gyro_X          => 0.0,
         Gyro_Y          => 0.0,
         Gyro_Z          => 0.0,
         Elevator_Output => 0.0,
         Aileron_Output  => 0.0,
         Rudder_Output   => 0.0,
         Pitch_Error     => 0.0,
         Roll_Error      => 0.0,
         Yaw_Error       => 0.0,
         IMU_Health      => Healthy,
         Baro_Health     => Healthy,
         Airspeed_Health => Healthy,
         Sys_Status      => Status_OK,
         Alarm_State     => No_Alarm,
         Sim_State       => Stopped,
         Control_Mode    => Flight_Controller.Mode_Stabilize,
         Temperature     => 15.0,
         Pressure        => 1013.25,
         Mach_Number     => 0.0
      );

      Log_Index := 0;
      Log_Count := 0;

      Sim_Start_Time := Ada.Real_Time.Clock;
      Is_Initialized := True;

      Log_Info ("Telemetry system initialized");
   end Initialize;

   ---------------------------------------------------------------------------
   procedure Update is
      use Ada.Real_Time;

      IMU_Data : IMU_Sensor.IMU_Data;
      Baro_Data : Barometer_Sensor.Barometer_Data;
      Air_Data : Airspeed_Sensor.Airspeed_Data;
      Ctrl_Outputs : Flight_Controller.Control_Outputs;
      Ctrl_States : Flight_Controller.Controller_States;

      Elapsed : Time_Span;
   begin
      if not Is_Initialized then
         Initialize;
      end if;

      --  Update timestamp
      Elapsed := Clock - Sim_Start_Time;
      Current_Data.Timestamp :=
         Timestamp_Type (To_Duration (Elapsed));

      --  Get IMU data
      IMU_Data := IMU_Sensor.Get_Data;
      Current_Data.Pitch := IMU_Data.Orientation.Pitch;
      Current_Data.Roll := IMU_Data.Orientation.Roll;
      Current_Data.Yaw := IMU_Data.Orientation.Yaw;
      Current_Data.Accel_X := IMU_Data.Accelerometer.X;
      Current_Data.Accel_Y := IMU_Data.Accelerometer.Y;
      Current_Data.Accel_Z := IMU_Data.Accelerometer.Z;
      Current_Data.Gyro_X := IMU_Data.Gyroscope.X;
      Current_Data.Gyro_Y := IMU_Data.Gyroscope.Y;
      Current_Data.Gyro_Z := IMU_Data.Gyroscope.Z;
      Current_Data.IMU_Health := IMU_Data.State.Health;

      --  Get barometer data
      Baro_Data := Barometer_Sensor.Get_Data;
      Current_Data.Altitude := Baro_Data.Altitude;
      Current_Data.Vertical_Speed := Baro_Data.Altitude_Rate;
      Current_Data.Pressure := Baro_Data.Pressure;
      Current_Data.Temperature := Baro_Data.Temperature;
      Current_Data.Baro_Health := Baro_Data.State.Health;

      --  Get airspeed data
      Air_Data := Airspeed_Sensor.Get_Data;
      Current_Data.Airspeed := Air_Data.IAS;
      Current_Data.True_Airspeed := Air_Data.TAS;
      Current_Data.Mach_Number := Air_Data.Mach;
      Current_Data.Airspeed_Health := Air_Data.State.Health;

      --  Get control outputs
      Ctrl_Outputs := Flight_Controller.Get_Outputs;
      Current_Data.Elevator_Output := Ctrl_Outputs.Elevator;
      Current_Data.Aileron_Output := Ctrl_Outputs.Aileron;
      Current_Data.Rudder_Output := Ctrl_Outputs.Rudder;

      --  Get PID states
      Ctrl_States := Flight_Controller.Get_States;
      Current_Data.Pitch_Error := Ctrl_States.Pitch_State.Error;
      Current_Data.Roll_Error := Ctrl_States.Roll_State.Error;
      Current_Data.Yaw_Error := Ctrl_States.Yaw_State.Error;

      --  Get control mode
      Current_Data.Control_Mode := Flight_Controller.Get_Mode;

      --  Check alarms
      Check_Alarms;

      --  Update system status
      declare
         Any_Fault : Boolean := False;
         Any_Warning : Boolean := False;
      begin
         --  Check sensor health
         if Current_Data.IMU_Health = Faulty or
            Current_Data.IMU_Health = Disconnected or
            Current_Data.Baro_Health = Faulty or
            Current_Data.Baro_Health = Disconnected or
            Current_Data.Airspeed_Health = Faulty or
            Current_Data.Airspeed_Health = Disconnected
         then
            Any_Fault := True;
         end if;

         if Current_Data.IMU_Health = Degraded or
            Current_Data.Baro_Health = Degraded or
            Current_Data.Airspeed_Health = Degraded
         then
            Any_Warning := True;
         end if;

         --  Check alarm state
         if Current_Data.Alarm_State /= No_Alarm then
            Any_Warning := True;
         end if;

         --  Set system status
         if Any_Fault then
            Current_Data.Sys_Status := Status_Error;
         elsif Any_Warning then
            Current_Data.Sys_Status := Status_Warning;
         else
            Current_Data.Sys_Status := Status_OK;
         end if;
      end;

   exception
      when others =>
         Current_Data.Sys_Status := Status_Error;
         Log_Error ("Telemetry update error");
   end Update;

   ---------------------------------------------------------------------------
   function Get_Data return Telemetry_Data is
   begin
      return Current_Data;
   end Get_Data;

   ---------------------------------------------------------------------------
   procedure Set_Simulation_State (State : Flight_Types.Simulation_State) is
   begin
      Current_Data.Sim_State := State;

      case State is
         when Running =>
            Log_Info ("Simulation started");
         when Stopped =>
            Log_Info ("Simulation stopped");
         when Paused =>
            Log_Info ("Simulation paused");
         when Emergency =>
            Log_Critical ("EMERGENCY STATE");
      end case;
   end Set_Simulation_State;

   ---------------------------------------------------------------------------
   function Get_Simulation_State return Flight_Types.Simulation_State is
   begin
      return Current_Data.Sim_State;
   end Get_Simulation_State;

   ---------------------------------------------------------------------------
   procedure Set_Alarm (Alarm : Alarm_Type) is
   begin
      Current_Data.Alarm_State := Alarm;

      if Alarm /= No_Alarm then
         case Alarm is
            when Low_Altitude =>
               Log_Warning ("LOW ALTITUDE ALARM");
            when High_Speed =>
               Log_Warning ("HIGH SPEED ALARM");
            when Stall_Warning =>
               Log_Critical ("STALL WARNING");
            when Sensor_Failure =>
               Log_Error ("SENSOR FAILURE");
            when Control_Failure =>
               Log_Error ("CONTROL FAILURE");
            when System_Overload =>
               Log_Error ("SYSTEM OVERLOAD");
            when No_Alarm =>
               null;
         end case;
      end if;
   end Set_Alarm;

   ---------------------------------------------------------------------------
   function Get_Alarm return Alarm_Type is
   begin
      return Current_Data.Alarm_State;
   end Get_Alarm;

   ---------------------------------------------------------------------------
   procedure Clear_Alarm is
   begin
      Current_Data.Alarm_State := No_Alarm;
      Log_Info ("Alarm cleared");
   end Clear_Alarm;

   ---------------------------------------------------------------------------
   procedure Set_System_Status (Status : System_Status) is
   begin
      Current_Data.Sys_Status := Status;
   end Set_System_Status;

   ---------------------------------------------------------------------------
   function Get_System_Status return System_Status is
   begin
      return Current_Data.Sys_Status;
   end Get_System_Status;

   ---------------------------------------------------------------------------
   procedure Log (Level : Log_Level; Message : String) is
      use Ada.Real_Time;

      Entry_Record : Log_Entry;
      Msg_Length : Natural;
   begin
      --  Limit message length
      if Message'Length > Max_Log_Message_Length then
         Msg_Length := Max_Log_Message_Length;
      else
         Msg_Length := Message'Length;
      end if;

      --  Create log entry
      Entry_Record.Timestamp := Current_Data.Timestamp;
      Entry_Record.Level := Level;
      Entry_Record.Message := (others => ' ');
      Entry_Record.Message (1 .. Msg_Length) :=
         Message (Message'First .. Message'First + Msg_Length - 1);
      Entry_Record.Length := Msg_Length;

      --  Add to buffer
      Log_Index := (Log_Index mod Log_Buffer_Size) + 1;
      Log_Buffer (Log_Index) := Entry_Record;

      if Log_Count < Log_Buffer_Size then
         Log_Count := Log_Count + 1;
      end if;
   end Log;

   ---------------------------------------------------------------------------
   procedure Log_Debug (Message : String) is
   begin
      Log (Log_Debug, Message);
   end Log_Debug;

   procedure Log_Info (Message : String) is
   begin
      Log (Log_Info, Message);
   end Log_Info;

   procedure Log_Warning (Message : String) is
   begin
      Log (Log_Warning, Message);
   end Log_Warning;

   procedure Log_Error (Message : String) is
   begin
      Log (Log_Error, Message);
   end Log_Error;

   procedure Log_Critical (Message : String) is
   begin
      Log (Log_Critical, Message);
   end Log_Critical;

   ---------------------------------------------------------------------------
   function Get_Last_Log return Log_Entry is
   begin
      if Log_Count = 0 then
         return (Timestamp => 0.0, Level => Log_Info,
                 Message => (others => ' '), Length => 0);
      else
         return Log_Buffer (Log_Index);
      end if;
   end Get_Last_Log;

   ---------------------------------------------------------------------------
   function Get_Log_Count return Natural is
   begin
      return Log_Count;
   end Get_Log_Count;

   ---------------------------------------------------------------------------
   procedure Check_Alarms is
   begin
      --  Low altitude check
      if Current_Data.Altitude < Flight_Config.Min_Safe_Altitude and
         Current_Data.Sim_State = Running
      then
         if Current_Data.Alarm_State = No_Alarm then
            Set_Alarm (Low_Altitude);
         end if;
         return;
      end if;

      --  Stall warning
      if Current_Data.Airspeed < Flight_Config.Stall_Speed and
         Current_Data.Airspeed > 10.0 and
         Current_Data.Sim_State = Running
      then
         if Current_Data.Alarm_State = No_Alarm then
            Set_Alarm (Stall_Warning);
         end if;
         return;
      end if;

      --  High speed check
      if Current_Data.Airspeed > Flight_Config.Max_Safe_Speed then
         if Current_Data.Alarm_State = No_Alarm then
            Set_Alarm (High_Speed);
         end if;
         return;
      end if;

      --  Sensor failure check
      if Current_Data.IMU_Health = Faulty or
         Current_Data.Baro_Health = Faulty or
         Current_Data.Airspeed_Health = Faulty
      then
         if Current_Data.Alarm_State = No_Alarm then
            Set_Alarm (Sensor_Failure);
         end if;
         return;
      end if;

      --  Clear alarm if condition no longer valid
      if Current_Data.Alarm_State /= No_Alarm then
         declare
            Alarm_Still_Valid : Boolean := False;
         begin
            case Current_Data.Alarm_State is
               when Low_Altitude =>
                  Alarm_Still_Valid :=
                     Current_Data.Altitude < Flight_Config.Min_Safe_Altitude;
               when Stall_Warning =>
                  Alarm_Still_Valid :=
                     Current_Data.Airspeed < Flight_Config.Stall_Speed and
                     Current_Data.Airspeed > 10.0;
               when High_Speed =>
                  Alarm_Still_Valid :=
                     Current_Data.Airspeed > Flight_Config.Max_Safe_Speed;
               when Sensor_Failure =>
                  Alarm_Still_Valid :=
                     Current_Data.IMU_Health = Faulty or
                     Current_Data.Baro_Health = Faulty or
                     Current_Data.Airspeed_Health = Faulty;
               when others =>
                  null;
            end case;

            if not Alarm_Still_Valid then
               Clear_Alarm;
            end if;
         end;
      end if;
   end Check_Alarms;

   ---------------------------------------------------------------------------
   function Is_Alarm_Active (Alarm : Alarm_Type) return Boolean is
   begin
      return Current_Data.Alarm_State = Alarm;
   end Is_Alarm_Active;

end Telemetry;
