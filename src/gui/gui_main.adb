-------------------------------------------------------------------------------
--  Flight Control System - GUI Main Package Body
--  GTKAda GUI with proper callback handling
-------------------------------------------------------------------------------

with Gtk.Main;
with Gtk.Window;
with Gtk.Box;
with Gtk.Button;
with Gtk.Label;
with Gtk.Frame;
with Gtk.Spin_Button;
with Gtk.Adjustment;
with Gtk.Drawing_Area;
with Glib;
with Glib.Main;

with Gtk.Handlers;
pragma Elaborate_All (Gtk.Handlers);

with GUI_Types;
with GUI_Handlers;
with Flight_Config;
with Shared_Data;

package body GUI_Main is

   use type Glib.Gint;
   use type Glib.Main.G_Source_Id;

   --  Main window
   Main_Window : Gtk.Window.Gtk_Window;

   --  Drawing areas
   Instrument_Area : Gtk.Drawing_Area.Gtk_Drawing_Area;
   Log_Area : Gtk.Drawing_Area.Gtk_Drawing_Area;

   --  Timer ID
   Timer_ID : Glib.Main.G_Source_Id := 0;

   --  PID Spin Buttons
   Pitch_Kp_Spin, Pitch_Ki_Spin, Pitch_Kd_Spin :
      Gtk.Spin_Button.Gtk_Spin_Button;
   Roll_Kp_Spin, Roll_Ki_Spin, Roll_Kd_Spin :
      Gtk.Spin_Button.Gtk_Spin_Button;
   Yaw_Kp_Spin, Yaw_Ki_Spin, Yaw_Kd_Spin :
      Gtk.Spin_Button.Gtk_Spin_Button;

   --  Callback packages
   package Window_Cb is new Gtk.Handlers.Return_Callback
      (Gtk.Window.Gtk_Window_Record, Boolean);

   package Button_Cb is new Gtk.Handlers.Callback
      (Gtk.Button.Gtk_Button_Record);

   package Spin_Cb is new Gtk.Handlers.Callback
      (Gtk.Spin_Button.Gtk_Spin_Button_Record);

   --  Timeout callback wrapper
   function Timeout_Callback return Boolean is
   begin
      if GUI_Handlers.On_Timeout then
         Instrument_Area.Queue_Draw;
         Log_Area.Queue_Draw;
      end if;
      return True;
   end Timeout_Callback;

   ---------------------------------------------------------------------------
   procedure Initialize is
      Main_HBox : Gtk.Box.Gtk_Box;
      Left_VBox : Gtk.Box.Gtk_Box;
      Right_VBox : Gtk.Box.Gtk_Box;
      Button_HBox : Gtk.Box.Gtk_Box;
      PID_Frame : Gtk.Frame.Gtk_Frame;
      PID_VBox : Gtk.Box.Gtk_Box;

      Start_Btn, Stop_Btn : Gtk.Button.Gtk_Button;
      Reset_Btn, Calibrate_Btn : Gtk.Button.Gtk_Button;

      procedure Create_PID_Row (
         Parent : Gtk.Box.Gtk_Box;
         Label_Text : String;
         Kp_Spin, Ki_Spin, Kd_Spin :
            out Gtk.Spin_Button.Gtk_Spin_Button;
         Default_Kp, Default_Ki, Default_Kd : Glib.Gdouble)
      is
         Row_HBox : Gtk.Box.Gtk_Box;
         Label_Widget : Gtk.Label.Gtk_Label;
         Kp_Adj, Ki_Adj, Kd_Adj : Gtk.Adjustment.Gtk_Adjustment;
      begin
         Gtk.Box.Gtk_New_Hbox (Row_HBox, False, 5);

         Gtk.Label.Gtk_New (Label_Widget, Label_Text);
         Label_Widget.Set_Width_Chars (6);
         Row_HBox.Pack_Start (Label_Widget, False, False);

         Gtk.Adjustment.Gtk_New (Kp_Adj, Default_Kp, 0.0, 10.0, 0.1, 1.0);
         Gtk.Spin_Button.Gtk_New (Kp_Spin, Kp_Adj, 0.1, 2);
         Kp_Spin.Set_Width_Chars (6);
         Row_HBox.Pack_Start (Kp_Spin, False, False);

         Gtk.Adjustment.Gtk_New (Ki_Adj, Default_Ki, 0.0, 5.0, 0.05, 0.5);
         Gtk.Spin_Button.Gtk_New (Ki_Spin, Ki_Adj, 0.05, 2);
         Ki_Spin.Set_Width_Chars (6);
         Row_HBox.Pack_Start (Ki_Spin, False, False);

         Gtk.Adjustment.Gtk_New (Kd_Adj, Default_Kd, 0.0, 2.0, 0.01, 0.1);
         Gtk.Spin_Button.Gtk_New (Kd_Spin, Kd_Adj, 0.01, 3);
         Kd_Spin.Set_Width_Chars (6);
         Row_HBox.Pack_Start (Kd_Spin, False, False);

         Parent.Pack_Start (Row_HBox, False, False);
      end Create_PID_Row;

   begin
      Gtk.Main.Init;

      Gtk.Window.Gtk_New (Main_Window);
      Main_Window.Set_Title ("Flight Control System");
      Main_Window.Set_Default_Size
         (Glib.Gint (GUI_Types.Window_Width),
          Glib.Gint (GUI_Types.Window_Height));
      Main_Window.Set_Resizable (True);

      Window_Cb.Connect
         (Main_Window, "delete_event",
          Window_Cb.To_Marshaller (GUI_Handlers.On_Window_Delete'Access));

      Gtk.Box.Gtk_New_Hbox (Main_HBox, False, 10);
      Main_HBox.Set_Margin_Start (10);
      Main_HBox.Set_Margin_End (10);
      Main_HBox.Set_Margin_Top (10);
      Main_HBox.Set_Margin_Bottom (10);
      Main_Window.Add (Main_HBox);

      --  Left Panel
      Gtk.Box.Gtk_New_Vbox (Left_VBox, False, 10);
      Main_HBox.Pack_Start (Left_VBox, True, True);

      Gtk.Drawing_Area.Gtk_New (Instrument_Area);
      Instrument_Area.Set_Size_Request (700, 550);
      --  Connect draw signal
      Instrument_Area.On_Draw (GUI_Handlers.On_Instrument_Draw'Access);
      Left_VBox.Pack_Start (Instrument_Area, True, True);

      Gtk.Box.Gtk_New_Hbox (Button_HBox, True, 10);

      Gtk.Button.Gtk_New (Start_Btn, "START");
      Button_Cb.Connect
         (Start_Btn, "clicked",
          Button_Cb.To_Marshaller (GUI_Handlers.On_Start_Clicked'Access));
      Button_HBox.Pack_Start (Start_Btn, True, True);

      Gtk.Button.Gtk_New (Stop_Btn, "STOP");
      Button_Cb.Connect
         (Stop_Btn, "clicked",
          Button_Cb.To_Marshaller (GUI_Handlers.On_Stop_Clicked'Access));
      Button_HBox.Pack_Start (Stop_Btn, True, True);

      Gtk.Button.Gtk_New (Reset_Btn, "RESET");
      Button_Cb.Connect
         (Reset_Btn, "clicked",
          Button_Cb.To_Marshaller (GUI_Handlers.On_Reset_Clicked'Access));
      Button_HBox.Pack_Start (Reset_Btn, True, True);

      Gtk.Button.Gtk_New (Calibrate_Btn, "CALIBRATE");
      Button_Cb.Connect
         (Calibrate_Btn, "clicked",
          Button_Cb.To_Marshaller (GUI_Handlers.On_Calibrate_Clicked'Access));
      Button_HBox.Pack_Start (Calibrate_Btn, True, True);

      Left_VBox.Pack_Start (Button_HBox, False, False);

      --  Right Panel
      Gtk.Box.Gtk_New_Vbox (Right_VBox, False, 10);
      Right_VBox.Set_Size_Request (400, -1);
      Main_HBox.Pack_Start (Right_VBox, False, True);

      --  Log area
      declare
         Log_Frame : Gtk.Frame.Gtk_Frame;
      begin
         Gtk.Frame.Gtk_New (Log_Frame, "Telemetry Log");
         Gtk.Drawing_Area.Gtk_New (Log_Area);
         Log_Area.Set_Size_Request (380, 400);
         Log_Area.On_Draw (GUI_Handlers.On_Log_Draw'Access);
         Log_Frame.Add (Log_Area);
         Right_VBox.Pack_Start (Log_Frame, True, True);
      end;

      --  PID Settings
      Gtk.Frame.Gtk_New (PID_Frame, "PID Parameters");
      Gtk.Box.Gtk_New_Vbox (PID_VBox, False, 5);
      PID_VBox.Set_Margin_Start (5);
      PID_VBox.Set_Margin_End (5);
      PID_VBox.Set_Margin_Top (5);
      PID_VBox.Set_Margin_Bottom (5);

      --  Header
      declare
         Header_HBox : Gtk.Box.Gtk_Box;
         Empty_L, Kp_L, Ki_L, Kd_L : Gtk.Label.Gtk_Label;
      begin
         Gtk.Box.Gtk_New_Hbox (Header_HBox, False, 5);
         Gtk.Label.Gtk_New (Empty_L, "");
         Empty_L.Set_Width_Chars (6);
         Header_HBox.Pack_Start (Empty_L, False, False);
         Gtk.Label.Gtk_New (Kp_L, "  Kp  ");
         Header_HBox.Pack_Start (Kp_L, False, False);
         Gtk.Label.Gtk_New (Ki_L, "  Ki  ");
         Header_HBox.Pack_Start (Ki_L, False, False);
         Gtk.Label.Gtk_New (Kd_L, "  Kd  ");
         Header_HBox.Pack_Start (Kd_L, False, False);
         PID_VBox.Pack_Start (Header_HBox, False, False);
      end;

      Create_PID_Row (PID_VBox, "Pitch:",
         Pitch_Kp_Spin, Pitch_Ki_Spin, Pitch_Kd_Spin,
         Glib.Gdouble (Flight_Config.Pitch_Kp_Default),
         Glib.Gdouble (Flight_Config.Pitch_Ki_Default),
         Glib.Gdouble (Flight_Config.Pitch_Kd_Default));

      Create_PID_Row (PID_VBox, "Roll:",
         Roll_Kp_Spin, Roll_Ki_Spin, Roll_Kd_Spin,
         Glib.Gdouble (Flight_Config.Roll_Kp_Default),
         Glib.Gdouble (Flight_Config.Roll_Ki_Default),
         Glib.Gdouble (Flight_Config.Roll_Kd_Default));

      Create_PID_Row (PID_VBox, "Yaw:",
         Yaw_Kp_Spin, Yaw_Ki_Spin, Yaw_Kd_Spin,
         Glib.Gdouble (Flight_Config.Yaw_Kp_Default),
         Glib.Gdouble (Flight_Config.Yaw_Ki_Default),
         Glib.Gdouble (Flight_Config.Yaw_Kd_Default));

      --  PID callbacks
      Spin_Cb.Connect (Pitch_Kp_Spin, "value-changed",
         Spin_Cb.To_Marshaller (GUI_Handlers.On_Pitch_Kp_Changed'Access));
      Spin_Cb.Connect (Pitch_Ki_Spin, "value-changed",
         Spin_Cb.To_Marshaller (GUI_Handlers.On_Pitch_Ki_Changed'Access));
      Spin_Cb.Connect (Pitch_Kd_Spin, "value-changed",
         Spin_Cb.To_Marshaller (GUI_Handlers.On_Pitch_Kd_Changed'Access));

      Spin_Cb.Connect (Roll_Kp_Spin, "value-changed",
         Spin_Cb.To_Marshaller (GUI_Handlers.On_Roll_Kp_Changed'Access));
      Spin_Cb.Connect (Roll_Ki_Spin, "value-changed",
         Spin_Cb.To_Marshaller (GUI_Handlers.On_Roll_Ki_Changed'Access));
      Spin_Cb.Connect (Roll_Kd_Spin, "value-changed",
         Spin_Cb.To_Marshaller (GUI_Handlers.On_Roll_Kd_Changed'Access));

      Spin_Cb.Connect (Yaw_Kp_Spin, "value-changed",
         Spin_Cb.To_Marshaller (GUI_Handlers.On_Yaw_Kp_Changed'Access));
      Spin_Cb.Connect (Yaw_Ki_Spin, "value-changed",
         Spin_Cb.To_Marshaller (GUI_Handlers.On_Yaw_Ki_Changed'Access));
      Spin_Cb.Connect (Yaw_Kd_Spin, "value-changed",
         Spin_Cb.To_Marshaller (GUI_Handlers.On_Yaw_Kd_Changed'Access));

      --  Initial PID values
      Shared_Data.Control_Data.Set_Pitch_PID
         (Flight_Config.Pitch_Kp_Default,
          Flight_Config.Pitch_Ki_Default,
          Flight_Config.Pitch_Kd_Default);
      Shared_Data.Control_Data.Set_Roll_PID
         (Flight_Config.Roll_Kp_Default,
          Flight_Config.Roll_Ki_Default,
          Flight_Config.Roll_Kd_Default);
      Shared_Data.Control_Data.Set_Yaw_PID
         (Flight_Config.Yaw_Kp_Default,
          Flight_Config.Yaw_Ki_Default,
          Flight_Config.Yaw_Kd_Default);

      PID_Frame.Add (PID_VBox);
      Right_VBox.Pack_Start (PID_Frame, False, False);

      --  Timer (~30 FPS)
      Timer_ID := Glib.Main.Timeout_Add
         (Glib.Guint (GUI_Types.GUI_Update_Interval),
          Timeout_Callback'Access);

      Main_Window.Show_All;
   end Initialize;

   ---------------------------------------------------------------------------
   procedure Run is
   begin
      Gtk.Main.Main;
   end Run;

   ---------------------------------------------------------------------------
   procedure Shutdown is
   begin
      if Timer_ID /= 0 then
         Glib.Main.Remove (Timer_ID);
         Timer_ID := 0;
      end if;
   end Shutdown;

end GUI_Main;
