-------------------------------------------------------------------------------
--  Flight Control System - Flight Tasks Package
--
--  Real-time task definitions.
--  Each task runs at a different frequency.
-------------------------------------------------------------------------------

with Flight_Types; use Flight_Types;

package Flight_Tasks is

   --=========================================================================
   --  Task States
   --=========================================================================

   type Task_Status is (
      Task_Idle,
      Task_Running,
      Task_Paused,
      Task_Error,
      Task_Terminated
   );

   --=========================================================================
   --  Task Statistics
   --=========================================================================

   type Task_Statistics is record
      Cycle_Count      : Natural := 0;
      Last_Cycle_Time  : Float_64 := 0.0;
      Max_Cycle_Time   : Float_64 := 0.0;
      Min_Cycle_Time   : Float_64 := Float_64'Last;
      Avg_Cycle_Time   : Float_64 := 0.0;
      Overrun_Count    : Natural := 0;
   end record;

   --=========================================================================
   --  Task Types
   --=========================================================================

   --  Sensor Task (100 Hz)
   --  Updates IMU, Barometer and Airspeed sensors
   task type Sensor_Task_Type is
      entry Start;
      entry Stop;
      entry Get_Status (Status : out Task_Status);
      entry Get_Statistics (Stats : out Task_Statistics);
   end Sensor_Task_Type;

   --  Control Task (50 Hz)
   --  Performs PID calculations
   task type Control_Task_Type is
      entry Start;
      entry Stop;
      entry Get_Status (Status : out Task_Status);
      entry Get_Statistics (Stats : out Task_Statistics);
   end Control_Task_Type;

   --  Command Task (10 Hz)
   --  Handles user commands
   task type Command_Task_Type is
      entry Start;
      entry Stop;
      entry Get_Status (Status : out Task_Status);
      entry Get_Statistics (Stats : out Task_Statistics);
   end Command_Task_Type;

   --  Logger Task (10 Hz)
   --  Updates telemetry data
   task type Logger_Task_Type is
      entry Start;
      entry Stop;
      entry Get_Status (Status : out Task_Status);
      entry Get_Statistics (Stats : out Task_Statistics);
   end Logger_Task_Type;

   --=========================================================================
   --  Global Task Objects
   --=========================================================================

   Sensor_Task  : Sensor_Task_Type;
   Control_Task : Control_Task_Type;
   Command_Task : Command_Task_Type;
   Logger_Task  : Logger_Task_Type;

   --=========================================================================
   --  Task Management
   --=========================================================================

   --  Start all tasks
   procedure Start_All_Tasks;

   --  Stop all tasks
   procedure Stop_All_Tasks;

   --  Are all tasks running?
   function All_Tasks_Running return Boolean;

end Flight_Tasks;
