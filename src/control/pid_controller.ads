-------------------------------------------------------------------------------
--  Flight Control System - PID Controller Package
--
--  General purpose PID (Proportional-Integral-Derivative) controller.
--  Used for pitch, roll and yaw stabilization.
-------------------------------------------------------------------------------

with Flight_Types; use Flight_Types;

package PID_Controller is

   --=========================================================================
   --  PID Parameter Types
   --=========================================================================

   --  PID gain parameters
   type PID_Gains is record
      Kp : PID_Gain_Type := 1.0;
      Ki : PID_Gain_Type := 0.1;
      Kd : PID_Gain_Type := 0.05;
   end record;

   --  PID limits
   type PID_Limits is record
      Output_Min     : Float_64 := -1.0;
      Output_Max     : Float_64 := 1.0;
      Integral_Min   : Float_64 := -10.0;
      Integral_Max   : Float_64 := 10.0;
      Rate_Limit     : Float_64 := 100.0;
   end record;

   --  PID state
   type PID_State is record
      Setpoint       : Float_64 := 0.0;
      Process_Value  : Float_64 := 0.0;
      Error          : Float_64 := 0.0;
      Previous_Error : Float_64 := 0.0;
      Integral       : Float_64 := 0.0;
      Derivative     : Float_64 := 0.0;
      Output         : Float_64 := 0.0;
      Previous_Output : Float_64 := 0.0;
   end record;

   --=========================================================================
   --  PID Controller Type
   --=========================================================================

   type PID_Controller_Type is private;

   --=========================================================================
   --  PID Controller Interface
   --=========================================================================

   --  Create new PID controller
   function Create (
      Gains  : PID_Gains := (1.0, 0.1, 0.05);
      Limits : PID_Limits := (others => <>)
   ) return PID_Controller_Type;

   --  Initialize/reset controller
   procedure Reset (Controller : in Out PID_Controller_Type);

   --  Compute PID and return output
   function Compute (
      Controller     : in Out PID_Controller_Type;
      Setpoint       : Float_64;
      Process_Value  : Float_64;
      Delta_Time     : Float_64
   ) return Float_64;

   --  Get output only (no computation)
   function Get_Output (Controller : PID_Controller_Type) return Float_64;

   --  Get current state
   function Get_State (Controller : PID_Controller_Type) return PID_State;

   --  Set gains
   procedure Set_Gains (
      Controller : in Out PID_Controller_Type;
      Gains      : PID_Gains
   );

   --  Set individual gains
   procedure Set_Kp (Controller : in Out PID_Controller_Type; Kp : PID_Gain_Type);
   procedure Set_Ki (Controller : in Out PID_Controller_Type; Ki : PID_Gain_Type);
   procedure Set_Kd (Controller : in Out PID_Controller_Type; Kd : PID_Gain_Type);

   --  Get current gains
   function Get_Gains (Controller : PID_Controller_Type) return PID_Gains;
   function Get_Kp (Controller : PID_Controller_Type) return PID_Gain_Type;
   function Get_Ki (Controller : PID_Controller_Type) return PID_Gain_Type;
   function Get_Kd (Controller : PID_Controller_Type) return PID_Gain_Type;

   --  Set limits
   procedure Set_Limits (
      Controller : in Out PID_Controller_Type;
      Limits     : PID_Limits
   );

   --  Set output limits
   procedure Set_Output_Limits (
      Controller : in Out PID_Controller_Type;
      Min, Max   : Float_64
   );

   --  Reset integral (anti-windup)
   procedure Reset_Integral (Controller : in Out PID_Controller_Type);

private

   type PID_Controller_Type is record
      Gains          : PID_Gains;
      Limits         : PID_Limits;
      State          : PID_State;
      Is_Initialized : Boolean := False;
   end record;

end PID_Controller;
