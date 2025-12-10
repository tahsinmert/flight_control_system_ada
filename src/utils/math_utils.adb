-------------------------------------------------------------------------------
--  Flight Control System - Math Utilities Package Body
-------------------------------------------------------------------------------

with Ada.Numerics.Elementary_Functions;

package body Math_Utils is

   package EF renames Ada.Numerics.Elementary_Functions;

   ---------------------------------------------------------------------------
   --  Trigonometric Functions (Degree-Based)
   ---------------------------------------------------------------------------

   function Sin_Deg (Angle : Float_64) return Float_64 is
   begin
      return Float_64 (EF.Sin (Float (Degrees_To_Radians (Angle))));
   end Sin_Deg;

   function Cos_Deg (Angle : Float_64) return Float_64 is
   begin
      return Float_64 (EF.Cos (Float (Degrees_To_Radians (Angle))));
   end Cos_Deg;

   function Tan_Deg (Angle : Float_64) return Float_64 is
   begin
      return Float_64 (EF.Tan (Float (Degrees_To_Radians (Angle))));
   end Tan_Deg;

   function Asin_Deg (Value : Float_64) return Float_64 is
      Clamped : constant Float_64 := Clamp (Value, -1.0, 1.0);
   begin
      return Radians_To_Degrees (Float_64 (EF.Arcsin (Float (Clamped))));
   end Asin_Deg;

   function Acos_Deg (Value : Float_64) return Float_64 is
      Clamped : constant Float_64 := Clamp (Value, -1.0, 1.0);
   begin
      return Radians_To_Degrees (Float_64 (EF.Arccos (Float (Clamped))));
   end Acos_Deg;

   function Atan2_Deg (Y, X : Float_64) return Float_64 is
   begin
      return Radians_To_Degrees (Float_64 (EF.Arctan (Float (Y), Float (X))));
   end Atan2_Deg;

   ---------------------------------------------------------------------------
   --  Conversion Functions
   ---------------------------------------------------------------------------

   function Degrees_To_Radians (Degrees : Float_64) return Float_64 is
   begin
      return Degrees * Pi / 180.0;
   end Degrees_To_Radians;

   function Radians_To_Degrees (Radians : Float_64) return Float_64 is
   begin
      return Radians * 180.0 / Pi;
   end Radians_To_Degrees;

   function Feet_To_Meters (Feet : Float_64) return Float_64 is
   begin
      return Feet * 0.3048;
   end Feet_To_Meters;

   function Meters_To_Feet (Meters : Float_64) return Float_64 is
   begin
      return Meters * 3.28084;
   end Meters_To_Feet;

   function Knots_To_Mps (Knots : Float_64) return Float_64 is
   begin
      return Knots * 0.514444;
   end Knots_To_Mps;

   function Mps_To_Knots (Mps : Float_64) return Float_64 is
   begin
      return Mps * 1.94384;
   end Mps_To_Knots;

   ---------------------------------------------------------------------------
   --  Helper Math Functions
   ---------------------------------------------------------------------------

   function Sqrt (Value : Float_64) return Float_64 is
   begin
      if Value < 0.0 then
         return 0.0;
      end if;
      return Float_64 (EF.Sqrt (Float (Value)));
   end Sqrt;

   function Abs_Val (Value : Float_64) return Float_64 is
   begin
      if Value < 0.0 then
         return -Value;
      else
         return Value;
      end if;
   end Abs_Val;

   function Sign (Value : Float_64) return Float_64 is
   begin
      if Value > 0.0 then
         return 1.0;
      elsif Value < 0.0 then
         return -1.0;
      else
         return 0.0;
      end if;
   end Sign;

   function Min (A, B : Float_64) return Float_64 is
   begin
      if A < B then
         return A;
      else
         return B;
      end if;
   end Min;

   function Max (A, B : Float_64) return Float_64 is
   begin
      if A > B then
         return A;
      else
         return B;
      end if;
   end Max;

   function Clamp (Value, Min_Val, Max_Val : Float_64) return Float_64 is
   begin
      return Max (Min_Val, Min (Max_Val, Value));
   end Clamp;

   ---------------------------------------------------------------------------
   --  Vector Operations
   ---------------------------------------------------------------------------

   function Vector_Magnitude (V : Vector_3D) return Float_64 is
   begin
      return Sqrt (V (X_Axis) ** 2 + V (Y_Axis) ** 2 + V (Z_Axis) ** 2);
   end Vector_Magnitude;

   function Vector_Normalize (V : Vector_3D) return Vector_3D is
      Mag : constant Float_64 := Vector_Magnitude (V);
   begin
      if Mag < 0.000001 then
         return (0.0, 0.0, 0.0);
      end if;
      return (V (X_Axis) / Mag, V (Y_Axis) / Mag, V (Z_Axis) / Mag);
   end Vector_Normalize;

   function Vector_Dot (A, B : Vector_3D) return Float_64 is
   begin
      return A (X_Axis) * B (X_Axis) +
             A (Y_Axis) * B (Y_Axis) +
             A (Z_Axis) * B (Z_Axis);
   end Vector_Dot;

   function Vector_Cross (A, B : Vector_3D) return Vector_3D is
   begin
      return (
         X_Axis => A (Y_Axis) * B (Z_Axis) - A (Z_Axis) * B (Y_Axis),
         Y_Axis => A (Z_Axis) * B (X_Axis) - A (X_Axis) * B (Z_Axis),
         Z_Axis => A (X_Axis) * B (Y_Axis) - A (Y_Axis) * B (X_Axis)
      );
   end Vector_Cross;

   ---------------------------------------------------------------------------
   --  Filter Functions
   ---------------------------------------------------------------------------

   function Low_Pass_Filter (
      Current_Value   : Float_64;
      Previous_Output : Float_64;
      Alpha           : Float_64
   ) return Float_64 is
      Clamped_Alpha : constant Float_64 := Clamp (Alpha, 0.0, 1.0);
   begin
      return Clamped_Alpha * Previous_Output + (1.0 - Clamped_Alpha) * Current_Value;
   end Low_Pass_Filter;

   function Rate_Limit (
      Current_Value   : Float_64;
      Previous_Value  : Float_64;
      Max_Rate        : Float_64;
      Delta_Time      : Float_64
   ) return Float_64 is
      Value_Delta : constant Float_64 := Current_Value - Previous_Value;
      Max_Change : constant Float_64 := Max_Rate * Delta_Time;
   begin
      if Abs_Val (Value_Delta) <= Max_Change then
         return Current_Value;
      elsif Value_Delta > 0.0 then
         return Previous_Value + Max_Change;
      else
         return Previous_Value - Max_Change;
      end if;
   end Rate_Limit;

end Math_Utils;
