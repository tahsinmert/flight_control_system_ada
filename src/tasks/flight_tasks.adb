-------------------------------------------------------------------------------
--  Flight Control System - Flight Tasks Package Body
-------------------------------------------------------------------------------

with Ada.Real_Time; use Ada.Real_Time;
with Flight_Config;
with Shared_Data;
with IMU_Sensor;
with Barometer_Sensor;
with Airspeed_Sensor;
with Flight_Controller;
with Telemetry;

package body Flight_Tasks is

   --=========================================================================
   --  Sensor_Task Implementation (100 Hz)
   --=========================================================================

   task body Sensor_Task_Type is
      Period : constant Time_Span :=
         Ada.Real_Time.Milliseconds (Integer (Flight_Config.Sensor_Task_Period));
      Next_Time : Time;

      Status : Task_Status := Task_Idle;
      Stats : Task_Statistics;

      Cycle_Start : Time;
      Cycle_Duration : Time_Span;
      Delta_Time : constant Float_64 :=
         Float_64 (Flight_Config.Sensor_Task_Period) / 1000.0;
   begin
      --  Initialize sensors
      IMU_Sensor.Initialize;
      Barometer_Sensor.Initialize (Initial_Altitude => 5000.0);
      Airspeed_Sensor.Initialize (Initial_Airspeed => 150.0);

      loop
         select
            accept Start do
               Status := Task_Running;
               Next_Time := Clock + Period;
            end Start;
         or
            accept Stop do
               Status := Task_Idle;
            end Stop;
         or
            accept Get_Status (Status : out Task_Status) do
               Status := Sensor_Task_Type.Status;
            end Get_Status;
         or
            accept Get_Statistics (Stats : out Task_Statistics) do
               Stats := Sensor_Task_Type.Stats;
            end Get_Statistics;
         or
            delay until Next_Time;

            if Status = Task_Running and
               Shared_Data.Simulation_Control.Is_Running
            then
               Cycle_Start := Clock;

               --  Update sensors
               IMU_Sensor.Update (Delta_Time);
               Barometer_Sensor.Update (Delta_Time);
               Airspeed_Sensor.Update (
                  Delta_Time,
                  Barometer_Sensor.Get_Altitude,
                  Barometer_Sensor.Get_Data.Temperature
               );

               --  Update shared data
               Shared_Data.Sensor_Data.Set_IMU (IMU_Sensor.Get_Data);
               Shared_Data.Sensor_Data.Set_Barometer (Barometer_Sensor.Get_Data);
               Shared_Data.Sensor_Data.Set_Airspeed (Airspeed_Sensor.Get_Data);

               --  Update statistics
               Cycle_Duration := Clock - Cycle_Start;
               Stats.Cycle_Count := Stats.Cycle_Count + 1;
               Stats.Last_Cycle_Time :=
                  Float_64 (To_Duration (Cycle_Duration)) * 1000.0;

               if Stats.Last_Cycle_Time > Stats.Max_Cycle_Time then
                  Stats.Max_Cycle_Time := Stats.Last_Cycle_Time;
               end if;

               if Stats.Last_Cycle_Time < Stats.Min_Cycle_Time then
                  Stats.Min_Cycle_Time := Stats.Last_Cycle_Time;
               end if;

               Stats.Avg_Cycle_Time :=
                  (Stats.Avg_Cycle_Time * Float_64 (Stats.Cycle_Count - 1) +
                   Stats.Last_Cycle_Time) / Float_64 (Stats.Cycle_Count);

               --  Overrun check
               if Stats.Last_Cycle_Time >
                  Float_64 (Flight_Config.Sensor_Task_Period)
               then
                  Stats.Overrun_Count := Stats.Overrun_Count + 1;
               end if;
            end if;

            Next_Time := Next_Time + Period;

            --  Shutdown check
            exit when Shared_Data.Simulation_Control.Shutdown_Requested;
         end select;
      end loop;

      Status := Task_Terminated;
   exception
      when others =>
         Status := Task_Error;
   end Sensor_Task_Type;

   --=========================================================================
   --  Control_Task Implementation (50 Hz)
   --=========================================================================

   task body Control_Task_Type is
      Period : constant Time_Span :=
         Ada.Real_Time.Milliseconds (Integer (Flight_Config.Control_Task_Period));
      Next_Time : Time;

      Status : Task_Status := Task_Idle;
      Stats : Task_Statistics;

      Cycle_Start : Time;
      Cycle_Duration : Time_Span;
      Delta_Time : constant Float_64 :=
         Float_64 (Flight_Config.Control_Task_Period) / 1000.0;

      Orientation : Orientation_Type;
      Setpoint : Flight_Controller.Attitude_Setpoint;
   begin
      --  Initialize controller
      Flight_Controller.Initialize;

      loop
         select
            accept Start do
               Status := Task_Running;
               Next_Time := Clock + Period;
            end Start;
         or
            accept Stop do
               Status := Task_Idle;
            end Stop;
         or
            accept Get_Status (Status : out Task_Status) do
               Status := Control_Task_Type.Status;
            end Get_Status;
         or
            accept Get_Statistics (Stats : out Task_Statistics) do
               Stats := Control_Task_Type.Stats;
            end Get_Statistics;
         or
            delay until Next_Time;

            if Status = Task_Running and
               Shared_Data.Simulation_Control.Is_Running
            then
               Cycle_Start := Clock;

               --  Check for PID update
               if Shared_Data.Control_Data.PID_Update_Pending then
                  Flight_Controller.Set_Pitch_Gains (
                     Shared_Data.Control_Data.Get_Pitch_Kp,
                     Shared_Data.Control_Data.Get_Pitch_Ki,
                     Shared_Data.Control_Data.Get_Pitch_Kd
                  );
                  Flight_Controller.Set_Roll_Gains (
                     Shared_Data.Control_Data.Get_Roll_Kp,
                     Shared_Data.Control_Data.Get_Roll_Ki,
                     Shared_Data.Control_Data.Get_Roll_Kd
                  );
                  Flight_Controller.Set_Yaw_Gains (
                     Shared_Data.Control_Data.Get_Yaw_Kp,
                     Shared_Data.Control_Data.Get_Yaw_Ki,
                     Shared_Data.Control_Data.Get_Yaw_Kd
                  );
                  Shared_Data.Control_Data.Clear_PID_Update_Flag;
               end if;

               --  Get current orientation
               Orientation := Shared_Data.Sensor_Data.Get_Orientation;

               --  Get target setpoint
               Setpoint := Shared_Data.Control_Data.Get_Setpoint;

               --  Set control mode
               Flight_Controller.Set_Mode (
                  Shared_Data.Control_Data.Get_Mode
               );

               --  PID calculation
               Flight_Controller.Update (
                  Orientation => Orientation,
                  Setpoint    => Setpoint,
                  Delta_Time  => Delta_Time
               );

               --  Share outputs
               Shared_Data.Control_Data.Set_Outputs (
                  Flight_Controller.Get_Outputs
               );

               --  Update statistics
               Cycle_Duration := Clock - Cycle_Start;
               Stats.Cycle_Count := Stats.Cycle_Count + 1;
               Stats.Last_Cycle_Time :=
                  Float_64 (To_Duration (Cycle_Duration)) * 1000.0;

               if Stats.Last_Cycle_Time > Stats.Max_Cycle_Time then
                  Stats.Max_Cycle_Time := Stats.Last_Cycle_Time;
               end if;

               if Stats.Last_Cycle_Time < Stats.Min_Cycle_Time then
                  Stats.Min_Cycle_Time := Stats.Last_Cycle_Time;
               end if;

               Stats.Avg_Cycle_Time :=
                  (Stats.Avg_Cycle_Time * Float_64 (Stats.Cycle_Count - 1) +
                   Stats.Last_Cycle_Time) / Float_64 (Stats.Cycle_Count);

               if Stats.Last_Cycle_Time >
                  Float_64 (Flight_Config.Control_Task_Period)
               then
                  Stats.Overrun_Count := Stats.Overrun_Count + 1;
               end if;
            end if;

            Next_Time := Next_Time + Period;

            exit when Shared_Data.Simulation_Control.Shutdown_Requested;
         end select;
      end loop;

      Status := Task_Terminated;
   exception
      when others =>
         Status := Task_Error;
   end Control_Task_Type;

   --=========================================================================
   --  Command_Task Implementation (10 Hz)
   --=========================================================================

   task body Command_Task_Type is
      Period : constant Time_Span :=
         Ada.Real_Time.Milliseconds (Integer (Flight_Config.Command_Task_Period));
      Next_Time : Time;

      Status : Task_Status := Task_Idle;
      Stats : Task_Statistics;

      Cycle_Start : Time;
      Cycle_Duration : Time_Span;

      Cmd : Shared_Data.Command_Record;
   begin
      loop
         select
            accept Start do
               Status := Task_Running;
               Next_Time := Clock + Period;
            end Start;
         or
            accept Stop do
               Status := Task_Idle;
            end Stop;
         or
            accept Get_Status (Status : out Task_Status) do
               Status := Command_Task_Type.Status;
            end Get_Status;
         or
            accept Get_Statistics (Stats : out Task_Statistics) do
               Stats := Command_Task_Type.Stats;
            end Get_Statistics;
         or
            delay until Next_Time;

            if Status = Task_Running then
               Cycle_Start := Clock;

               --  Process command queue
               while not Shared_Data.Command_Queue.Is_Empty loop
                  select
                     Shared_Data.Command_Queue.Pop (Cmd);

                     case Cmd.Command is
                        when Shared_Data.Cmd_Start =>
                           Shared_Data.Simulation_Control.Start;

                        when Shared_Data.Cmd_Stop =>
                           Shared_Data.Simulation_Control.Stop;

                        when Shared_Data.Cmd_Pause =>
                           Shared_Data.Simulation_Control.Pause;

                        when Shared_Data.Cmd_Resume =>
                           Shared_Data.Simulation_Control.Resume;

                        when Shared_Data.Cmd_Reset =>
                           IMU_Sensor.Reset;
                           Barometer_Sensor.Reset;
                           Airspeed_Sensor.Reset;
                           Flight_Controller.Reset;

                        when Shared_Data.Cmd_Calibrate =>
                           IMU_Sensor.Calibrate;
                           Barometer_Sensor.Calibrate;
                           Airspeed_Sensor.Calibrate;

                        when Shared_Data.Cmd_Set_Mode =>
                           Shared_Data.Control_Data.Set_Mode (Cmd.Mode_Param);

                        when Shared_Data.Cmd_Set_Altitude =>
                           Barometer_Sensor.Set_Target_Altitude (
                              Flight_Types.Altitude_Type (Cmd.Float_Param)
                           );

                        when Shared_Data.Cmd_Set_Airspeed =>
                           Airspeed_Sensor.Set_Target_Airspeed (
                              Flight_Types.Speed_Type (Cmd.Float_Param)
                           );

                        when Shared_Data.Cmd_Apply_Turbulence =>
                           IMU_Sensor.Apply_Turbulence (Cmd.Float_Param);

                        when others =>
                           null;
                     end case;
                  or
                     delay 0.001;
                     exit;
                  end select;
               end loop;

               --  Update statistics
               Cycle_Duration := Clock - Cycle_Start;
               Stats.Cycle_Count := Stats.Cycle_Count + 1;
               Stats.Last_Cycle_Time :=
                  Float_64 (To_Duration (Cycle_Duration)) * 1000.0;

               if Stats.Last_Cycle_Time > Stats.Max_Cycle_Time then
                  Stats.Max_Cycle_Time := Stats.Last_Cycle_Time;
               end if;

               if Stats.Last_Cycle_Time < Stats.Min_Cycle_Time then
                  Stats.Min_Cycle_Time := Stats.Last_Cycle_Time;
               end if;

               Stats.Avg_Cycle_Time :=
                  (Stats.Avg_Cycle_Time * Float_64 (Stats.Cycle_Count - 1) +
                   Stats.Last_Cycle_Time) / Float_64 (Stats.Cycle_Count);
            end if;

            Next_Time := Next_Time + Period;

            exit when Shared_Data.Simulation_Control.Shutdown_Requested;
         end select;
      end loop;

      Status := Task_Terminated;
   exception
      when others =>
         Status := Task_Error;
   end Command_Task_Type;

   --=========================================================================
   --  Logger_Task Implementation (10 Hz)
   --=========================================================================

   task body Logger_Task_Type is
      Period : constant Time_Span :=
         Ada.Real_Time.Milliseconds (Integer (Flight_Config.Logger_Task_Period));
      Next_Time : Time;

      Status : Task_Status := Task_Idle;
      Stats : Task_Statistics;

      Cycle_Start : Time;
      Cycle_Duration : Time_Span;
   begin
      --  Initialize telemetry
      Telemetry.Initialize;

      loop
         select
            accept Start do
               Status := Task_Running;
               Next_Time := Clock + Period;
            end Start;
         or
            accept Stop do
               Status := Task_Idle;
            end Stop;
         or
            accept Get_Status (Status : out Task_Status) do
               Status := Logger_Task_Type.Status;
            end Get_Status;
         or
            accept Get_Statistics (Stats : out Task_Statistics) do
               Stats := Logger_Task_Type.Stats;
            end Get_Statistics;
         or
            delay until Next_Time;

            if Status = Task_Running then
               Cycle_Start := Clock;

               --  Update simulation state
               Telemetry.Set_Simulation_State (
                  Shared_Data.Simulation_Control.Get_State
               );

               --  Update telemetry
               Telemetry.Update;

               --  Update shared telemetry data
               Shared_Data.Telemetry_Data.Update (Telemetry.Get_Data);

               --  Update statistics
               Cycle_Duration := Clock - Cycle_Start;
               Stats.Cycle_Count := Stats.Cycle_Count + 1;
               Stats.Last_Cycle_Time :=
                  Float_64 (To_Duration (Cycle_Duration)) * 1000.0;

               if Stats.Last_Cycle_Time > Stats.Max_Cycle_Time then
                  Stats.Max_Cycle_Time := Stats.Last_Cycle_Time;
               end if;

               if Stats.Last_Cycle_Time < Stats.Min_Cycle_Time then
                  Stats.Min_Cycle_Time := Stats.Last_Cycle_Time;
               end if;

               Stats.Avg_Cycle_Time :=
                  (Stats.Avg_Cycle_Time * Float_64 (Stats.Cycle_Count - 1) +
                   Stats.Last_Cycle_Time) / Float_64 (Stats.Cycle_Count);
            end if;

            Next_Time := Next_Time + Period;

            exit when Shared_Data.Simulation_Control.Shutdown_Requested;
         end select;
      end loop;

      Status := Task_Terminated;
   exception
      when others =>
         Status := Task_Error;
   end Logger_Task_Type;

   --=========================================================================
   --  Task Management
   --=========================================================================

   procedure Start_All_Tasks is
   begin
      Sensor_Task.Start;
      Control_Task.Start;
      Command_Task.Start;
      Logger_Task.Start;
   end Start_All_Tasks;

   procedure Stop_All_Tasks is
   begin
      Sensor_Task.Stop;
      Control_Task.Stop;
      Command_Task.Stop;
      Logger_Task.Stop;
   end Stop_All_Tasks;

   function All_Tasks_Running return Boolean is
      S1, S2, S3, S4 : Task_Status;
   begin
      Sensor_Task.Get_Status (S1);
      Control_Task.Get_Status (S2);
      Command_Task.Get_Status (S3);
      Logger_Task.Get_Status (S4);

      return S1 = Task_Running and S2 = Task_Running and
             S3 = Task_Running and S4 = Task_Running;
   end All_Tasks_Running;

end Flight_Tasks;
