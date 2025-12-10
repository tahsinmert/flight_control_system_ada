-------------------------------------------------------------------------------
--  Flight Control System - Flight Controller Package Body
-------------------------------------------------------------------------------

with Flight_Config;

package body Flight_Controller is

   --  PID controllers
   Pitch_PID : PID_Controller_Type;
   Roll_PID  : PID_Controller_Type;
   Yaw_PID   : PID_Controller_Type;

   --  Current state
   Current_Mode    : Control_Mode := Mode_Stabilize;
   Current_Outputs : Control_Outputs := (others => <>);
   Current_States  : Controller_States;

   --  Initialization state
   Is_Initialized : Boolean := False;

   ---------------------------------------------------------------------------
   procedure Initialize is
      Pitch_Gains : constant PID_Gains := (
         Kp => Flight_Config.Pitch_Kp_Default,
         Ki => Flight_Config.Pitch_Ki_Default,
         Kd => Flight_Config.Pitch_Kd_Default
      );

      Roll_Gains : constant PID_Gains := (
         Kp => Flight_Config.Roll_Kp_Default,
         Ki => Flight_Config.Roll_Ki_Default,
         Kd => Flight_Config.Roll_Kd_Default
      );

      Yaw_Gains : constant PID_Gains := (
         Kp => Flight_Config.Yaw_Kp_Default,
         Ki => Flight_Config.Yaw_Ki_Default,
         Kd => Flight_Config.Yaw_Kd_Default
      );

      Default_Limits : constant PID_Limits := (
         Output_Min   => -Flight_Config.PID_Output_Limit,
         Output_Max   => Flight_Config.PID_Output_Limit,
         Integral_Min => -Flight_Config.PID_Integral_Limit,
         Integral_Max => Flight_Config.PID_Integral_Limit,
         Rate_Limit   => 10.0
      );
   begin
      Pitch_PID := Create (Pitch_Gains, Default_Limits);
      Roll_PID := Create (Roll_Gains, Default_Limits);
      Yaw_PID := Create (Yaw_Gains, Default_Limits);

      Current_Mode := Mode_Stabilize;
      Current_Outputs := (others => <>);

      Is_Initialized := True;
   end Initialize;

   ---------------------------------------------------------------------------
   procedure Reset is
   begin
      PID_Controller.Reset (Pitch_PID);
      PID_Controller.Reset (Roll_PID);
      PID_Controller.Reset (Yaw_PID);

      Current_Outputs := (others => <>);
   end Reset;

   ---------------------------------------------------------------------------
   procedure Update (
      Orientation   : Orientation_Type;
      Setpoint      : Attitude_Setpoint;
      Delta_Time    : Float_64
   ) is
      Pitch_Output : Float_64;
      Roll_Output  : Float_64;
      Yaw_Output   : Float_64;

      --  Yaw error calculation with wrap-around correction
      function Wrap_Angle_Error (Target, Current : Float_64) return Float_64 is
         Error : Float_64 := Target - Current;
      begin
         while Error > 180.0 loop
            Error := Error - 360.0;
         end loop;
         while Error < -180.0 loop
            Error := Error + 360.0;
         end loop;
         return Error;
      end Wrap_Angle_Error;

   begin
      if not Is_Initialized then
         Initialize;
      end if;

      --  Process based on control mode
      case Current_Mode is
         when Mode_Manual =>
            --  Manual mode: PID not active
            Current_Outputs.Elevator := 0.0;
            Current_Outputs.Aileron := 0.0;
            Current_Outputs.Rudder := 0.0;

         when Mode_Stabilize | Mode_Attitude_Hold =>
            --  Pitch PID
            Pitch_Output := Compute (
               Controller    => Pitch_PID,
               Setpoint      => Setpoint.Pitch_Deg,
               Process_Value => Float_64 (Orientation.Pitch),
               Delta_Time    => Delta_Time
            );

            --  Roll PID
            Roll_Output := Compute (
               Controller    => Roll_PID,
               Setpoint      => Setpoint.Roll_Deg,
               Process_Value => Float_64 (Orientation.Roll),
               Delta_Time    => Delta_Time
            );

            --  Yaw PID (with wrap-around calculation)
            declare
               Yaw_Error : constant Float_64 :=
                  Wrap_Angle_Error (Setpoint.Yaw_Deg, Float_64 (Orientation.Yaw));
               Current_Yaw : constant Float_64 := 0.0;
            begin
               Yaw_Output := Compute (
                  Controller    => Yaw_PID,
                  Setpoint      => Yaw_Error,
                  Process_Value => Current_Yaw,
                  Delta_Time    => Delta_Time
               );
            end;

            --  Clamp and assign outputs
            declare
               function Clamp_Output (V : Float_64) return Control_Output_Type is
               begin
                  if V > 1.0 then
                     return 1.0;
                  elsif V < -1.0 then
                     return -1.0;
                  else
                     return Control_Output_Type (V);
                  end if;
               end Clamp_Output;
            begin
               Current_Outputs.Elevator := Clamp_Output (Pitch_Output);
               Current_Outputs.Aileron := Clamp_Output (Roll_Output);
               Current_Outputs.Rudder := Clamp_Output (Yaw_Output);
            end;

         when Mode_Altitude_Hold | Mode_Heading_Hold =>
            --  For now, work like stabilize
            Pitch_Output := Compute (
               Controller    => Pitch_PID,
               Setpoint      => Setpoint.Pitch_Deg,
               Process_Value => Float_64 (Orientation.Pitch),
               Delta_Time    => Delta_Time
            );

            Roll_Output := Compute (
               Controller    => Roll_PID,
               Setpoint      => Setpoint.Roll_Deg,
               Process_Value => Float_64 (Orientation.Roll),
               Delta_Time    => Delta_Time
            );

            Yaw_Output := Compute (
               Controller    => Yaw_PID,
               Setpoint      => Setpoint.Yaw_Deg,
               Process_Value => Float_64 (Orientation.Yaw),
               Delta_Time    => Delta_Time
            );

            --  Clamp
            if Pitch_Output > 1.0 then
               Current_Outputs.Elevator := 1.0;
            elsif Pitch_Output < -1.0 then
               Current_Outputs.Elevator := -1.0;
            else
               Current_Outputs.Elevator := Control_Output_Type (Pitch_Output);
            end if;

            if Roll_Output > 1.0 then
               Current_Outputs.Aileron := 1.0;
            elsif Roll_Output < -1.0 then
               Current_Outputs.Aileron := -1.0;
            else
               Current_Outputs.Aileron := Control_Output_Type (Roll_Output);
            end if;

            if Yaw_Output > 1.0 then
               Current_Outputs.Rudder := 1.0;
            elsif Yaw_Output < -1.0 then
               Current_Outputs.Rudder := -1.0;
            else
               Current_Outputs.Rudder := Control_Output_Type (Yaw_Output);
            end if;
      end case;

      --  Save PID states
      Current_States.Pitch_State := Get_State (Pitch_PID);
      Current_States.Roll_State := Get_State (Roll_PID);
      Current_States.Yaw_State := Get_State (Yaw_PID);
   end Update;

   ---------------------------------------------------------------------------
   function Get_Outputs return Control_Outputs is
   begin
      return Current_Outputs;
   end Get_Outputs;

   ---------------------------------------------------------------------------
   function Get_States return Controller_States is
   begin
      return Current_States;
   end Get_States;

   ---------------------------------------------------------------------------
   procedure Set_Mode (Mode : Control_Mode) is
   begin
      Current_Mode := Mode;

      --  Reset integrals on mode change
      Reset_Integrals;
   end Set_Mode;

   ---------------------------------------------------------------------------
   function Get_Mode return Control_Mode is
   begin
      return Current_Mode;
   end Get_Mode;

   ---------------------------------------------------------------------------
   --  Pitch PID
   ---------------------------------------------------------------------------

   procedure Set_Pitch_Gains (Kp, Ki, Kd : PID_Gain_Type) is
   begin
      Set_Kp (Pitch_PID, Kp);
      Set_Ki (Pitch_PID, Ki);
      Set_Kd (Pitch_PID, Kd);
   end Set_Pitch_Gains;

   function Get_Pitch_Kp return PID_Gain_Type is
   begin
      return Get_Kp (Pitch_PID);
   end Get_Pitch_Kp;

   function Get_Pitch_Ki return PID_Gain_Type is
   begin
      return Get_Ki (Pitch_PID);
   end Get_Pitch_Ki;

   function Get_Pitch_Kd return PID_Gain_Type is
   begin
      return Get_Kd (Pitch_PID);
   end Get_Pitch_Kd;

   ---------------------------------------------------------------------------
   --  Roll PID
   ---------------------------------------------------------------------------

   procedure Set_Roll_Gains (Kp, Ki, Kd : PID_Gain_Type) is
   begin
      Set_Kp (Roll_PID, Kp);
      Set_Ki (Roll_PID, Ki);
      Set_Kd (Roll_PID, Kd);
   end Set_Roll_Gains;

   function Get_Roll_Kp return PID_Gain_Type is
   begin
      return Get_Kp (Roll_PID);
   end Get_Roll_Kp;

   function Get_Roll_Ki return PID_Gain_Type is
   begin
      return Get_Ki (Roll_PID);
   end Get_Roll_Ki;

   function Get_Roll_Kd return PID_Gain_Type is
   begin
      return Get_Kd (Roll_PID);
   end Get_Roll_Kd;

   ---------------------------------------------------------------------------
   --  Yaw PID
   ---------------------------------------------------------------------------

   procedure Set_Yaw_Gains (Kp, Ki, Kd : PID_Gain_Type) is
   begin
      Set_Kp (Yaw_PID, Kp);
      Set_Ki (Yaw_PID, Ki);
      Set_Kd (Yaw_PID, Kd);
   end Set_Yaw_Gains;

   function Get_Yaw_Kp return PID_Gain_Type is
   begin
      return Get_Kp (Yaw_PID);
   end Get_Yaw_Kp;

   function Get_Yaw_Ki return PID_Gain_Type is
   begin
      return Get_Ki (Yaw_PID);
   end Get_Yaw_Ki;

   function Get_Yaw_Kd return PID_Gain_Type is
   begin
      return Get_Kd (Yaw_PID);
   end Get_Yaw_Kd;

   ---------------------------------------------------------------------------
   procedure Reset_Integrals is
   begin
      Reset_Integral (Pitch_PID);
      Reset_Integral (Roll_PID);
      Reset_Integral (Yaw_PID);
   end Reset_Integrals;

end Flight_Controller;
