-------------------------------------------------------------------------------
--  Flight Control System - Main Program
--
--  Flight Control System Simulation Main Program
--
--  This program is a fully functional flight control system simulation
--  with real-time sensor simulation, PID control and GTKAda-based GUI.
--
--  Platform: macOS (Apple Silicon M4 Pro)
--  Requirements:
--    - GNAT Community Edition
--    - GTK3 (Homebrew installation)
--    - GTKAda
--
--  Author: Flight Control System Team
--  Date: 2024
-------------------------------------------------------------------------------

with Ada.Text_IO;
with Ada.Real_Time;
with Ada.Exceptions;

--  Core packages
with Flight_Types;
with Flight_Config;
with Telemetry;

--  Sensor packages
with IMU_Sensor;
with Barometer_Sensor;
with Airspeed_Sensor;

--  Control packages
with Flight_Controller;

--  Task packages
with Flight_Tasks;
with Shared_Data;

--  GUI packages
with GUI_Main;

procedure Flight_Control_Main is
   use Ada.Text_IO;
   use Ada.Real_Time;

   --  Program start time
   Start_Time : Time;

begin
   --  Welcome message
   Put_Line ("==============================================================");
   Put_Line ("         FLIGHT CONTROL SYSTEM SIMULATION                     ");
   Put_Line ("                                                              ");
   Put_Line ("  Real-time sensor simulation with PID stabilization          ");
   Put_Line ("  Platform: macOS Apple Silicon (M4 Pro)                      ");
   Put_Line ("                                                              ");
   Put_Line ("==============================================================");
   New_Line;

   --  System initialization
   Put_Line ("[INFO] Starting system...");
   Start_Time := Clock;

   --  1. Initialize telemetry system
   Put_Line ("[INFO] Initializing telemetry system...");
   Telemetry.Initialize;
   Telemetry.Log_Info ("System starting");

   --  2. Initialize sensors
   Put_Line ("[INFO] Initializing sensors...");
   Put_Line ("       - IMU Sensor");
   IMU_Sensor.Initialize (
      Noise_Level => Flight_Config.IMU_Noise_Level,
      Drift_Rate  => Flight_Config.IMU_Drift_Rate
   );

   Put_Line ("       - Barometer Sensor");
   Barometer_Sensor.Initialize (
      Initial_Altitude => 5000.0,
      Noise_Level      => Flight_Config.Baro_Noise_Level
   );

   Put_Line ("       - Airspeed Sensor");
   Airspeed_Sensor.Initialize (
      Initial_Airspeed => 150.0,
      Noise_Level      => Flight_Config.Airspeed_Noise_Level
   );

   --  3. Initialize controller
   Put_Line ("[INFO] Initializing PID controllers...");
   Flight_Controller.Initialize;

   --  Set initial PID values
   Shared_Data.Control_Data.Set_Pitch_PID (
      Flight_Config.Pitch_Kp_Default,
      Flight_Config.Pitch_Ki_Default,
      Flight_Config.Pitch_Kd_Default
   );
   Shared_Data.Control_Data.Set_Roll_PID (
      Flight_Config.Roll_Kp_Default,
      Flight_Config.Roll_Ki_Default,
      Flight_Config.Roll_Kd_Default
   );
   Shared_Data.Control_Data.Set_Yaw_PID (
      Flight_Config.Yaw_Kp_Default,
      Flight_Config.Yaw_Ki_Default,
      Flight_Config.Yaw_Kd_Default
   );

   --  4. Start tasks
   Put_Line ("[INFO] Starting real-time tasks...");
   Put_Line ("       - Sensor_Task (100 Hz)");
   Put_Line ("       - Control_Task (50 Hz)");
   Put_Line ("       - Command_Task (10 Hz)");
   Put_Line ("       - Logger_Task (10 Hz)");

   Flight_Tasks.Start_All_Tasks;

   --  5. Initialize GUI
   Put_Line ("[INFO] Initializing GUI...");
   Put_Line ("       - GTK3 + GTKAda");
   Put_Line ("       - 30 FPS update rate");

   GUI_Main.Initialize;

   --  Initialization complete
   declare
      Elapsed : constant Duration := To_Duration (Clock - Start_Time);
      Elapsed_Ms : constant Integer := Integer (Elapsed * 1000.0);
   begin
      New_Line;
      Put_Line ("[OK] System ready! (" & Integer'Image (Elapsed_Ms) & " ms)");
      New_Line;
      Put_Line ("Usage:");
      Put_Line ("  - Click START button to begin simulation");
      Put_Line ("  - Adjust PID parameters in real-time");
      Put_Line ("  - Monitor telemetry log");
      Put_Line ("  - Close window to exit");
      New_Line;
   end;

   --  6. Run GUI main loop
   Telemetry.Log_Info ("GUI started");
   GUI_Main.Run;

   --  7. Cleanup
   Put_Line ("");
   Put_Line ("[INFO] Shutting down system...");

   --  Stop tasks
   Put_Line ("[INFO] Stopping tasks...");
   Flight_Tasks.Stop_All_Tasks;

   --  Close GUI
   Put_Line ("[INFO] Closing GUI...");
   GUI_Main.Shutdown;

   --  Exit message
   Put_Line ("[OK] System shut down safely.");
   Put_Line ("Goodbye!");

exception
   when E : others =>
      Put_Line ("");
      Put_Line ("=========================================");
      Put_Line ("              ERROR                      ");
      Put_Line ("=========================================");
      Put_Line ("Exception: " &
         Ada.Exceptions.Exception_Name (E));
      Put_Line ("Message: " &
         Ada.Exceptions.Exception_Message (E));

      --  Attempt safe shutdown
      begin
         Shared_Data.Simulation_Control.Request_Shutdown;
         Flight_Tasks.Stop_All_Tasks;
         GUI_Main.Shutdown;
      exception
         when others => null;
      end;

end Flight_Control_Main;
