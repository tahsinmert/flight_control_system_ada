-------------------------------------------------------------------------------
--  Flight Control System - Core Types Package Body
--
--  Implementation of helper functions for basic types.
-------------------------------------------------------------------------------

package body Flight_Types is

   ---------------------------------------------------------------------------
   --  Clamp: Constrains value to specified range
   ---------------------------------------------------------------------------
   function Clamp (Value, Min_Val, Max_Val : Float_64) return Float_64 is
   begin
      if Value < Min_Val then
         return Min_Val;
      elsif Value > Max_Val then
         return Max_Val;
      else
         return Value;
      end if;
   end Clamp;

   ---------------------------------------------------------------------------
   --  Normalize_Angle: Normalizes angle to -180..180 range
   ---------------------------------------------------------------------------
   function Normalize_Angle (Angle : Float_64) return Angle_Type is
      Result : Float_64 := Angle;
   begin
      while Result > 180.0 loop
         Result := Result - 360.0;
      end loop;

      while Result < -180.0 loop
         Result := Result + 360.0;
      end loop;

      if Result > 180.0 then
         Result := 180.0;
      elsif Result < -180.0 then
         Result := -180.0;
      end if;

      return Angle_Type (Result);
   end Normalize_Angle;

   ---------------------------------------------------------------------------
   --  Lerp: Linear interpolation between two values
   ---------------------------------------------------------------------------
   function Lerp (A, B, T : Float_64) return Float_64 is
      Clamped_T : constant Float_64 := Clamp (T, 0.0, 1.0);
   begin
      return A + (B - A) * Clamped_T;
   end Lerp;

end Flight_Types;
