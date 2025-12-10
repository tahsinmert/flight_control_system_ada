-------------------------------------------------------------------------------
--  Flight Control System - PID Controller Package Body
-------------------------------------------------------------------------------

with Math_Utils;

package body PID_Controller is

   ---------------------------------------------------------------------------
   function Create (
      Gains  : PID_Gains := (1.0, 0.1, 0.05);
      Limits : PID_Limits := (others => <>)
   ) return PID_Controller_Type is
      Controller : PID_Controller_Type;
   begin
      Controller.Gains := Gains;
      Controller.Limits := Limits;
      Controller.State := (others => 0.0);
      Controller.Is_Initialized := True;
      return Controller;
   end Create;

   ---------------------------------------------------------------------------
   procedure Reset (Controller : in Out PID_Controller_Type) is
   begin
      Controller.State := (others => 0.0);
   end Reset;

   ---------------------------------------------------------------------------
   function Compute (
      Controller     : in Out PID_Controller_Type;
      Setpoint       : Float_64;
      Process_Value  : Float_64;
      Delta_Time     : Float_64
   ) return Float_64 is
      use Math_Utils;

      P_Term, I_Term, D_Term : Float_64;
      Output : Float_64;
   begin
      --  Delta time cannot be zero or negative
      if Delta_Time <= 0.0 then
         return Controller.State.Output;
      end if;

      --  Update current state
      Controller.State.Setpoint := Setpoint;
      Controller.State.Process_Value := Process_Value;
      Controller.State.Previous_Error := Controller.State.Error;

      --  Calculate error
      Controller.State.Error := Setpoint - Process_Value;

      --  Proportional term
      P_Term := Float_64 (Controller.Gains.Kp) * Controller.State.Error;

      --  Integral term (with anti-windup)
      Controller.State.Integral := Controller.State.Integral +
         Controller.State.Error * Delta_Time;

      --  Anti-windup: clamp integral
      Controller.State.Integral := Math_Utils.Clamp (
         Controller.State.Integral,
         Controller.Limits.Integral_Min,
         Controller.Limits.Integral_Max
      );

      I_Term := Float_64 (Controller.Gains.Ki) * Controller.State.Integral;

      --  Derivative term (error derivative)
      if Delta_Time > 0.001 then
         Controller.State.Derivative :=
            (Controller.State.Error - Controller.State.Previous_Error) / Delta_Time;
      else
         Controller.State.Derivative := 0.0;
      end if;

      D_Term := Float_64 (Controller.Gains.Kd) * Controller.State.Derivative;

      --  Total output
      Output := P_Term + I_Term + D_Term;

      --  Rate limiting
      declare
         Delta_Output : Float_64;
         Max_Change : constant Float_64 := Controller.Limits.Rate_Limit * Delta_Time;
      begin
         Delta_Output := Output - Controller.State.Previous_Output;
         if Abs_Val (Delta_Output) > Max_Change then
            if Delta_Output > 0.0 then
               Output := Controller.State.Previous_Output + Max_Change;
            else
               Output := Controller.State.Previous_Output - Max_Change;
            end if;
         end if;
      end;

      --  Apply output limits
      Output := Math_Utils.Clamp (
         Output,
         Controller.Limits.Output_Min,
         Controller.Limits.Output_Max
      );

      --  Save output
      Controller.State.Previous_Output := Controller.State.Output;
      Controller.State.Output := Output;

      return Output;
   end Compute;

   ---------------------------------------------------------------------------
   function Get_Output (Controller : PID_Controller_Type) return Float_64 is
   begin
      return Controller.State.Output;
   end Get_Output;

   ---------------------------------------------------------------------------
   function Get_State (Controller : PID_Controller_Type) return PID_State is
   begin
      return Controller.State;
   end Get_State;

   ---------------------------------------------------------------------------
   procedure Set_Gains (
      Controller : in Out PID_Controller_Type;
      Gains      : PID_Gains
   ) is
   begin
      Controller.Gains := Gains;
   end Set_Gains;

   ---------------------------------------------------------------------------
   procedure Set_Kp (Controller : in Out PID_Controller_Type; Kp : PID_Gain_Type) is
   begin
      Controller.Gains.Kp := Kp;
   end Set_Kp;

   ---------------------------------------------------------------------------
   procedure Set_Ki (Controller : in Out PID_Controller_Type; Ki : PID_Gain_Type) is
   begin
      Controller.Gains.Ki := Ki;
   end Set_Ki;

   ---------------------------------------------------------------------------
   procedure Set_Kd (Controller : in Out PID_Controller_Type; Kd : PID_Gain_Type) is
   begin
      Controller.Gains.Kd := Kd;
   end Set_Kd;

   ---------------------------------------------------------------------------
   function Get_Gains (Controller : PID_Controller_Type) return PID_Gains is
   begin
      return Controller.Gains;
   end Get_Gains;

   ---------------------------------------------------------------------------
   function Get_Kp (Controller : PID_Controller_Type) return PID_Gain_Type is
   begin
      return Controller.Gains.Kp;
   end Get_Kp;

   ---------------------------------------------------------------------------
   function Get_Ki (Controller : PID_Controller_Type) return PID_Gain_Type is
   begin
      return Controller.Gains.Ki;
   end Get_Ki;

   ---------------------------------------------------------------------------
   function Get_Kd (Controller : PID_Controller_Type) return PID_Gain_Type is
   begin
      return Controller.Gains.Kd;
   end Get_Kd;

   ---------------------------------------------------------------------------
   procedure Set_Limits (
      Controller : in Out PID_Controller_Type;
      Limits     : PID_Limits
   ) is
   begin
      Controller.Limits := Limits;
   end Set_Limits;

   ---------------------------------------------------------------------------
   procedure Set_Output_Limits (
      Controller : in Out PID_Controller_Type;
      Min, Max   : Float_64
   ) is
   begin
      Controller.Limits.Output_Min := Min;
      Controller.Limits.Output_Max := Max;
   end Set_Output_Limits;

   ---------------------------------------------------------------------------
   procedure Reset_Integral (Controller : in Out PID_Controller_Type) is
   begin
      Controller.State.Integral := 0.0;
   end Reset_Integral;

end PID_Controller;
