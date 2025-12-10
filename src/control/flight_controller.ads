-------------------------------------------------------------------------------
--  Flight Control System - Flight Controller Package
--
--  Main flight control system module.
--  Manages separate PID controllers for pitch, roll and yaw.
-------------------------------------------------------------------------------

with Flight_Types; use Flight_Types;
with PID_Controller; use PID_Controller;

package Flight_Controller is

   --=========================================================================
   --  Control Modes
   --=========================================================================

   type Control_Mode is (
      Mode_Manual,
      Mode_Stabilize,
      Mode_Attitude_Hold,
      Mode_Altitude_Hold,
      Mode_Heading_Hold
   );

   --=========================================================================
   --  Control Commands
   --=========================================================================

   --  Pilot inputs (normalized: -1.0 .. 1.0)
   type Control_Inputs is record
      Pitch_Command : Control_Output_Type := 0.0;
      Roll_Command  : Control_Output_Type := 0.0;
      Yaw_Command   : Control_Output_Type := 0.0;
      Throttle      : Percent_Type := 0.0;
   end record;

   --  Target attitude
   type Attitude_Setpoint is record
      Pitch_Deg     : Float_64 := 0.0;
      Roll_Deg      : Float_64 := 0.0;
      Yaw_Deg       : Float_64 := 0.0;
      Altitude_Ft   : Float_64 := 0.0;
   end record;

   --=========================================================================
   --  Control Outputs
   --=========================================================================

   --  Servo commands (normalized: -1.0 .. 1.0)
   type Control_Outputs is record
      Elevator : Control_Output_Type := 0.0;
      Aileron  : Control_Output_Type := 0.0;
      Rudder   : Control_Output_Type := 0.0;
      Throttle : Percent_Type := 0.0;
   end record;

   --  PID states
   type Controller_States is record
      Pitch_State : PID_State;
      Roll_State  : PID_State;
      Yaw_State   : PID_State;
   end record;

   --=========================================================================
   --  Public Interface
   --=========================================================================

   --  Initialize controller
   procedure Initialize;

   --  Reset controller
   procedure Reset;

   --  Main control loop
   procedure Update (
      Orientation   : Orientation_Type;
      Setpoint      : Attitude_Setpoint;
      Delta_Time    : Float_64
   );

   --  Get control outputs
   function Get_Outputs return Control_Outputs;

   --  Get controller states
   function Get_States return Controller_States;

   --  Set control mode
   procedure Set_Mode (Mode : Control_Mode);
   function Get_Mode return Control_Mode;

   --=========================================================================
   --  PID Parameter Settings
   --=========================================================================

   --  Set pitch PID gains
   procedure Set_Pitch_Gains (Kp, Ki, Kd : PID_Gain_Type);
   function Get_Pitch_Kp return PID_Gain_Type;
   function Get_Pitch_Ki return PID_Gain_Type;
   function Get_Pitch_Kd return PID_Gain_Type;

   --  Set roll PID gains
   procedure Set_Roll_Gains (Kp, Ki, Kd : PID_Gain_Type);
   function Get_Roll_Kp return PID_Gain_Type;
   function Get_Roll_Ki return PID_Gain_Type;
   function Get_Roll_Kd return PID_Gain_Type;

   --  Set yaw PID gains
   procedure Set_Yaw_Gains (Kp, Ki, Kd : PID_Gain_Type);
   function Get_Yaw_Kp return PID_Gain_Type;
   function Get_Yaw_Ki return PID_Gain_Type;
   function Get_Yaw_Kd return PID_Gain_Type;

   --  Reset all integrals
   procedure Reset_Integrals;

end Flight_Controller;
