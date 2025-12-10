-------------------------------------------------------------------------------
--  Flight Control System - Sensor Base Package Body
-------------------------------------------------------------------------------

package body Sensor_Base is

   ---------------------------------------------------------------------------
   function Check_Sensor_Health (
      State : Sensor_State;
      Max_Update_Age : Time_Span := Ada.Real_Time.Milliseconds (100)
   ) return Sensor_Health is
      Age : constant Time_Span := Clock - State.Last_Update;
   begin
      --  Check sensor connection
      if Age > Max_Update_Age * 10 then
         return Disconnected;
      end if;

      --  Check for excessive errors
      if State.Error_Count > 100 then
         return Faulty;
      elsif State.Error_Count > 10 then
         return Degraded;
      end if;

      --  Check for update delay
      if Age > Max_Update_Age * 2 then
         return Degraded;
      end if;

      return Healthy;
   end Check_Sensor_Health;

   ---------------------------------------------------------------------------
   procedure Update_Sensor_State (
      State : in out Sensor_State;
      Is_Valid : Boolean
   ) is
   begin
      State.Last_Update := Clock;
      State.Update_Count := State.Update_Count + 1;

      if not Is_Valid then
         State.Error_Count := State.Error_Count + 1;
      end if;

      --  Update health status
      State.Health := Check_Sensor_Health (State);

      --  Update system status
      case State.Health is
         when Healthy =>
            State.Status := Status_OK;
         when Degraded =>
            State.Status := Status_Warning;
         when Faulty | Disconnected =>
            State.Status := Status_Error;
      end case;
   end Update_Sensor_State;

   ---------------------------------------------------------------------------
   function Apply_Calibration (
      Raw_Value   : Float_64;
      Axis        : Axis_Index;
      Calibration : Calibration_Data
   ) return Float_64 is
   begin
      if not Calibration.Is_Valid then
         return Raw_Value;
      end if;

      return (Raw_Value - Calibration.Bias (Axis)) * Calibration.Scale (Axis);
   end Apply_Calibration;

end Sensor_Base;
