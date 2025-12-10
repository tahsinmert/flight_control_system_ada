-------------------------------------------------------------------------------
--  Flight Control System - GUI Handlers Package Body
-------------------------------------------------------------------------------

with Glib;
with Gtk.Main;
with Gtk.Widget;
with Flight_Types; use Flight_Types;
with GUI_Types; use GUI_Types;
with GUI_Drawing;
with Shared_Data;
with Telemetry;

package body GUI_Handlers is

   --  Current telemetry data cache
   Current_Telemetry : Telemetry.Telemetry_Data;

   --  Alarm blink state
   Alarm_Blink_State : Boolean := False;
   Blink_Counter : Natural := 0;

   ---------------------------------------------------------------------------
   function On_Instrument_Draw
      (Self : access Glib.Object.GObject_Record'Class;
       Cr   : Cairo.Cairo_Context)
      return Boolean
   is
      use Glib;

      Widget : constant Gtk.Widget.Gtk_Widget :=
         Gtk.Widget.Gtk_Widget (Self);

      Width  : constant Gint := Widget.Get_Allocated_Width;
      Height : constant Gint := Widget.Get_Allocated_Height;

      Telem : constant Telemetry.Telemetry_Data :=
         Shared_Data.Telemetry_Data.Get;

      Attitude_Cx : constant Float_64 := Float_64 (Width) / 2.0;
      Attitude_Cy : constant Float_64 := 160.0;
      Attitude_Size : constant Float_64 := 250.0;

      Heading_Cx : constant Float_64 := Float_64 (Width) / 2.0;
      Heading_Cy : constant Float_64 := 400.0;
      Heading_Size : constant Float_64 := 140.0;

      Airspeed_X : constant Float_64 := 30.0;
      Airspeed_Y : constant Float_64 := 50.0;

      Altitude_X : constant Float_64 := Float_64 (Width) - 110.0;
      Altitude_Y : constant Float_64 := 50.0;

   begin
      Current_Telemetry := Telem;

      --  Background
      GUI_Drawing.Set_Color (Cr, Color_Background);
      GUI_Drawing.Draw_Rectangle
         (Cr, 0.0, 0.0, Float_64 (Width), Float_64 (Height), True);

      --  Attitude Indicator
      GUI_Drawing.Draw_Attitude_Indicator
         (Cr, Attitude_Cx, Attitude_Cy, Attitude_Size,
          Float_64 (Telem.Pitch), Float_64 (Telem.Roll));

      --  Heading Indicator
      GUI_Drawing.Draw_Heading_Indicator
         (Cr, Heading_Cx, Heading_Cy, Heading_Size,
          Float_64 (Telem.Yaw) + 180.0);

      --  Airspeed Tape
      GUI_Drawing.Draw_Airspeed_Tape
         (Cr, Airspeed_X, Airspeed_Y, 80.0, 280.0,
          Float_64 (Telem.Airspeed));

      --  Altitude Tape
      GUI_Drawing.Draw_Altitude_Tape
         (Cr, Altitude_X, Altitude_Y, 80.0, 280.0,
          Float_64 (Telem.Altitude), Telem.Vertical_Speed);

      --  PID Output Gauges
      declare
         Gauge_Y : constant Float_64 := Float_64 (Height) - 100.0;
         Gauge_W : constant Float_64 := 50.0;
         Gauge_H : constant Float_64 := 60.0;
         Gauge_Sp : constant Float_64 := 70.0;
         Base_X : constant Float_64 := 50.0;
      begin
         GUI_Drawing.Draw_Gauge
            (Cr, Base_X, Gauge_Y, Gauge_W, Gauge_H,
             (Float_64 (Telem.Elevator_Output) + 1.0) / 2.0,
             "ELEV", Color_Cyan);

         GUI_Drawing.Draw_Gauge
            (Cr, Base_X + Gauge_Sp, Gauge_Y, Gauge_W, Gauge_H,
             (Float_64 (Telem.Aileron_Output) + 1.0) / 2.0,
             "AIL", Color_Green);

         GUI_Drawing.Draw_Gauge
            (Cr, Base_X + 2.0 * Gauge_Sp, Gauge_Y, Gauge_W, Gauge_H,
             (Float_64 (Telem.Rudder_Output) + 1.0) / 2.0,
             "RUD", Color_Yellow);
      end;

      --  Sensor Status
      declare
         Light_Y : constant Float_64 := 20.0;
         Light_Sp : constant Float_64 := 40.0;
         Light_R : constant Float_64 := 8.0;
      begin
         GUI_Drawing.Draw_Status_Light
            (Cr, Float_64 (Width) - 120.0, Light_Y, Light_R,
             Telem.IMU_Health = Healthy,
             (if Telem.IMU_Health = Healthy then Color_Green
              elsif Telem.IMU_Health = Degraded then Color_Yellow
              else Color_Red));
         GUI_Drawing.Set_Color (Cr, Color_Light_Gray);
         GUI_Drawing.Draw_Text
            (Cr, Float_64 (Width) - 100.0, Light_Y + 4.0, "IMU", 10.0);

         GUI_Drawing.Draw_Status_Light
            (Cr, Float_64 (Width) - 120.0, Light_Y + Light_Sp, Light_R,
             Telem.Baro_Health = Healthy,
             (if Telem.Baro_Health = Healthy then Color_Green
              elsif Telem.Baro_Health = Degraded then Color_Yellow
              else Color_Red));
         GUI_Drawing.Set_Color (Cr, Color_Light_Gray);
         GUI_Drawing.Draw_Text
            (Cr, Float_64 (Width) - 100.0, Light_Y + Light_Sp + 4.0,
             "BARO", 10.0);

         GUI_Drawing.Draw_Status_Light
            (Cr, Float_64 (Width) - 60.0, Light_Y, Light_R,
             Telem.Sim_State = Running,
             (if Telem.Sim_State = Running then Color_Green
              elsif Telem.Sim_State = Paused then Color_Yellow
              else Color_Red));
         GUI_Drawing.Set_Color (Cr, Color_Light_Gray);
         GUI_Drawing.Draw_Text
            (Cr, Float_64 (Width) - 40.0, Light_Y + 4.0, "SIM", 10.0);
      end;

      return True;
   end On_Instrument_Draw;

   ---------------------------------------------------------------------------
   function On_Log_Draw
      (Self : access Glib.Object.GObject_Record'Class;
       Cr   : Cairo.Cairo_Context)
      return Boolean
   is
      use Glib;

      Widget : constant Gtk.Widget.Gtk_Widget :=
         Gtk.Widget.Gtk_Widget (Self);

      Width  : constant Gint := Widget.Get_Allocated_Width;
      Height : constant Gint := Widget.Get_Allocated_Height;

      Telem : constant Telemetry.Telemetry_Data := Current_Telemetry;

      Line_H : constant Float_64 := 16.0;
      Y_Off : Float_64 := 20.0;

      procedure Log_Line (Text : String; Color : RGB_Color := Color_White) is
      begin
         GUI_Drawing.Set_Color (Cr, Color);
         GUI_Drawing.Draw_Text (Cr, 10.0, Y_Off, Text, 11.0);
         Y_Off := Y_Off + Line_H;
      end Log_Line;

   begin
      GUI_Drawing.Set_Color (Cr, Color_Background);
      GUI_Drawing.Draw_Rectangle
         (Cr, 0.0, 0.0, Float_64 (Width), Float_64 (Height), True);

      GUI_Drawing.Set_Color (Cr, Color_Accent);
      GUI_Drawing.Draw_Text (Cr, 10.0, Y_Off, "=== TELEMETRY ===", 12.0);
      Y_Off := Y_Off + Line_H + 5.0;

      Log_Line ("Time: " & Integer'Image (Integer (Telem.Timestamp)) & " s",
         Color_Cyan);
      Y_Off := Y_Off + 5.0;

      declare
         State_Str : constant String :=
            (case Telem.Sim_State is
               when Running => "RUNNING",
               when Stopped => "STOPPED",
               when Paused => "PAUSED",
               when Emergency => "EMERGENCY");
         State_Color : constant RGB_Color :=
            (case Telem.Sim_State is
               when Running => Color_Green,
               when Stopped => Color_Red,
               when Paused => Color_Yellow,
               when Emergency => Color_Red);
      begin
         Log_Line ("State: " & State_Str, State_Color);
      end;

      Y_Off := Y_Off + 5.0;
      Log_Line ("--- Orientation ---", Color_Accent);
      Log_Line ("Pitch: " & Integer'Image (Integer (Telem.Pitch)) & " deg");
      Log_Line ("Roll:  " & Integer'Image (Integer (Telem.Roll)) & " deg");
      Log_Line ("Yaw:   " & Integer'Image (Integer (Telem.Yaw)) & " deg");

      Y_Off := Y_Off + 5.0;
      Log_Line ("--- Flight Data ---", Color_Accent);
      Log_Line ("IAS: " & Integer'Image (Integer (Telem.Airspeed)) & " kts");
      Log_Line ("Alt: " & Integer'Image (Integer (Telem.Altitude)) & " ft");
      Log_Line ("VSI: " & Integer'Image (Integer (Telem.Vertical_Speed)) &
         " fpm");

      Y_Off := Y_Off + 5.0;
      Log_Line ("--- Control ---", Color_Accent);
      declare
         function Pct (V : Control_Output_Type) return String is
            P : constant Integer := Integer (Float_64 (V) * 100.0);
         begin
            return Integer'Image (P) & "%";
         end Pct;
      begin
         Log_Line ("Elev: " & Pct (Telem.Elevator_Output));
         Log_Line ("Ail:  " & Pct (Telem.Aileron_Output));
         Log_Line ("Rud:  " & Pct (Telem.Rudder_Output));
      end;

      return True;
   end On_Log_Draw;

   ---------------------------------------------------------------------------
   procedure On_Start_Clicked
      (Button : access Gtk.Button.Gtk_Button_Record'Class)
   is
      pragma Unreferenced (Button);
   begin
      Shared_Data.Command_Queue.Push
         ((Command => Shared_Data.Cmd_Start, others => <>));
   end On_Start_Clicked;

   ---------------------------------------------------------------------------
   procedure On_Stop_Clicked
      (Button : access Gtk.Button.Gtk_Button_Record'Class)
   is
      pragma Unreferenced (Button);
   begin
      Shared_Data.Command_Queue.Push
         ((Command => Shared_Data.Cmd_Stop, others => <>));
   end On_Stop_Clicked;

   ---------------------------------------------------------------------------
   procedure On_Reset_Clicked
      (Button : access Gtk.Button.Gtk_Button_Record'Class)
   is
      pragma Unreferenced (Button);
   begin
      Shared_Data.Command_Queue.Push
         ((Command => Shared_Data.Cmd_Reset, others => <>));
   end On_Reset_Clicked;

   ---------------------------------------------------------------------------
   procedure On_Calibrate_Clicked
      (Button : access Gtk.Button.Gtk_Button_Record'Class)
   is
      pragma Unreferenced (Button);
   begin
      Shared_Data.Command_Queue.Push
         ((Command => Shared_Data.Cmd_Calibrate, others => <>));
   end On_Calibrate_Clicked;

   ---------------------------------------------------------------------------
   procedure On_Pitch_Kp_Changed
      (Spin : access Gtk.Spin_Button.Gtk_Spin_Button_Record'Class)
   is
      Value : constant Glib.Gdouble := Spin.Get_Value;
   begin
      Shared_Data.Control_Data.Set_Pitch_PID
         (PID_Gain_Type (Value),
          Shared_Data.Control_Data.Get_Pitch_Ki,
          Shared_Data.Control_Data.Get_Pitch_Kd);
   end On_Pitch_Kp_Changed;

   procedure On_Pitch_Ki_Changed
      (Spin : access Gtk.Spin_Button.Gtk_Spin_Button_Record'Class)
   is
      Value : constant Glib.Gdouble := Spin.Get_Value;
   begin
      Shared_Data.Control_Data.Set_Pitch_PID
         (Shared_Data.Control_Data.Get_Pitch_Kp,
          PID_Gain_Type (Value),
          Shared_Data.Control_Data.Get_Pitch_Kd);
   end On_Pitch_Ki_Changed;

   procedure On_Pitch_Kd_Changed
      (Spin : access Gtk.Spin_Button.Gtk_Spin_Button_Record'Class)
   is
      Value : constant Glib.Gdouble := Spin.Get_Value;
   begin
      Shared_Data.Control_Data.Set_Pitch_PID
         (Shared_Data.Control_Data.Get_Pitch_Kp,
          Shared_Data.Control_Data.Get_Pitch_Ki,
          PID_Gain_Type (Value));
   end On_Pitch_Kd_Changed;

   procedure On_Roll_Kp_Changed
      (Spin : access Gtk.Spin_Button.Gtk_Spin_Button_Record'Class)
   is
      Value : constant Glib.Gdouble := Spin.Get_Value;
   begin
      Shared_Data.Control_Data.Set_Roll_PID
         (PID_Gain_Type (Value),
          Shared_Data.Control_Data.Get_Roll_Ki,
          Shared_Data.Control_Data.Get_Roll_Kd);
   end On_Roll_Kp_Changed;

   procedure On_Roll_Ki_Changed
      (Spin : access Gtk.Spin_Button.Gtk_Spin_Button_Record'Class)
   is
      Value : constant Glib.Gdouble := Spin.Get_Value;
   begin
      Shared_Data.Control_Data.Set_Roll_PID
         (Shared_Data.Control_Data.Get_Roll_Kp,
          PID_Gain_Type (Value),
          Shared_Data.Control_Data.Get_Roll_Kd);
   end On_Roll_Ki_Changed;

   procedure On_Roll_Kd_Changed
      (Spin : access Gtk.Spin_Button.Gtk_Spin_Button_Record'Class)
   is
      Value : constant Glib.Gdouble := Spin.Get_Value;
   begin
      Shared_Data.Control_Data.Set_Roll_PID
         (Shared_Data.Control_Data.Get_Roll_Kp,
          Shared_Data.Control_Data.Get_Roll_Ki,
          PID_Gain_Type (Value));
   end On_Roll_Kd_Changed;

   procedure On_Yaw_Kp_Changed
      (Spin : access Gtk.Spin_Button.Gtk_Spin_Button_Record'Class)
   is
      Value : constant Glib.Gdouble := Spin.Get_Value;
   begin
      Shared_Data.Control_Data.Set_Yaw_PID
         (PID_Gain_Type (Value),
          Shared_Data.Control_Data.Get_Yaw_Ki,
          Shared_Data.Control_Data.Get_Yaw_Kd);
   end On_Yaw_Kp_Changed;

   procedure On_Yaw_Ki_Changed
      (Spin : access Gtk.Spin_Button.Gtk_Spin_Button_Record'Class)
   is
      Value : constant Glib.Gdouble := Spin.Get_Value;
   begin
      Shared_Data.Control_Data.Set_Yaw_PID
         (Shared_Data.Control_Data.Get_Yaw_Kp,
          PID_Gain_Type (Value),
          Shared_Data.Control_Data.Get_Yaw_Kd);
   end On_Yaw_Ki_Changed;

   procedure On_Yaw_Kd_Changed
      (Spin : access Gtk.Spin_Button.Gtk_Spin_Button_Record'Class)
   is
      Value : constant Glib.Gdouble := Spin.Get_Value;
   begin
      Shared_Data.Control_Data.Set_Yaw_PID
         (Shared_Data.Control_Data.Get_Yaw_Kp,
          Shared_Data.Control_Data.Get_Yaw_Ki,
          PID_Gain_Type (Value));
   end On_Yaw_Kd_Changed;

   ---------------------------------------------------------------------------
   function On_Timeout return Boolean is
   begin
      Blink_Counter := Blink_Counter + 1;
      if Blink_Counter >= 15 then
         Alarm_Blink_State := not Alarm_Blink_State;
         Blink_Counter := 0;
      end if;
      return True;
   end On_Timeout;

   ---------------------------------------------------------------------------
   function On_Window_Delete
      (Win : access Gtk.Window.Gtk_Window_Record'Class)
      return Boolean
   is
      pragma Unreferenced (Win);
   begin
      Shared_Data.Simulation_Control.Request_Shutdown;
      Gtk.Main.Main_Quit;
      return True;
   end On_Window_Delete;

end GUI_Handlers;
