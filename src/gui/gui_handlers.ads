-------------------------------------------------------------------------------
--  Flight Control System - GUI Handlers Package
--
--  GTK event handlers with proper callback signatures.
-------------------------------------------------------------------------------

with Glib.Object;
with Gtk.Button;
with Gtk.Spin_Button;
with Gtk.Window;
with Cairo;

package GUI_Handlers is

   --=========================================================================
   --  Drawing Area Callbacks
   --  Signature: Cb_GObject_Cairo_Context_Boolean
   --=========================================================================

   function On_Instrument_Draw
      (Self : access Glib.Object.GObject_Record'Class;
       Cr   : Cairo.Cairo_Context)
      return Boolean;

   function On_Log_Draw
      (Self : access Glib.Object.GObject_Record'Class;
       Cr   : Cairo.Cairo_Context)
      return Boolean;

   --=========================================================================
   --  Button Callbacks
   --=========================================================================

   procedure On_Start_Clicked
      (Button : access Gtk.Button.Gtk_Button_Record'Class);

   procedure On_Stop_Clicked
      (Button : access Gtk.Button.Gtk_Button_Record'Class);

   procedure On_Reset_Clicked
      (Button : access Gtk.Button.Gtk_Button_Record'Class);

   procedure On_Calibrate_Clicked
      (Button : access Gtk.Button.Gtk_Button_Record'Class);

   --=========================================================================
   --  Spin Button Callbacks (PID Adjustment)
   --=========================================================================

   procedure On_Pitch_Kp_Changed
      (Spin : access Gtk.Spin_Button.Gtk_Spin_Button_Record'Class);

   procedure On_Pitch_Ki_Changed
      (Spin : access Gtk.Spin_Button.Gtk_Spin_Button_Record'Class);

   procedure On_Pitch_Kd_Changed
      (Spin : access Gtk.Spin_Button.Gtk_Spin_Button_Record'Class);

   procedure On_Roll_Kp_Changed
      (Spin : access Gtk.Spin_Button.Gtk_Spin_Button_Record'Class);

   procedure On_Roll_Ki_Changed
      (Spin : access Gtk.Spin_Button.Gtk_Spin_Button_Record'Class);

   procedure On_Roll_Kd_Changed
      (Spin : access Gtk.Spin_Button.Gtk_Spin_Button_Record'Class);

   procedure On_Yaw_Kp_Changed
      (Spin : access Gtk.Spin_Button.Gtk_Spin_Button_Record'Class);

   procedure On_Yaw_Ki_Changed
      (Spin : access Gtk.Spin_Button.Gtk_Spin_Button_Record'Class);

   procedure On_Yaw_Kd_Changed
      (Spin : access Gtk.Spin_Button.Gtk_Spin_Button_Record'Class);

   --=========================================================================
   --  Timer Callback
   --=========================================================================

   function On_Timeout return Boolean;

   --=========================================================================
   --  Window Callbacks
   --=========================================================================

   function On_Window_Delete
      (Win : access Gtk.Window.Gtk_Window_Record'Class)
      return Boolean;

end GUI_Handlers;
