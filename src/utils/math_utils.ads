-------------------------------------------------------------------------------
--  Flight Control System - Math Utilities Package
--
--  Helper functions for mathematical calculations.
-------------------------------------------------------------------------------

with Flight_Types; use Flight_Types;

package Math_Utils is

   --=========================================================================
   --  Mathematical Constants
   --=========================================================================

   Pi : constant Float_64 := 3.14159265358979323846;
   Two_Pi : constant Float_64 := 2.0 * Pi;
   Half_Pi : constant Float_64 := Pi / 2.0;

   E : constant Float_64 := 2.71828182845904523536;

   --=========================================================================
   --  Trigonometric Functions (Degree-Based)
   --=========================================================================

   function Sin_Deg (Angle : Float_64) return Float_64;
   function Cos_Deg (Angle : Float_64) return Float_64;
   function Tan_Deg (Angle : Float_64) return Float_64;

   function Asin_Deg (Value : Float_64) return Float_64;
   function Acos_Deg (Value : Float_64) return Float_64;
   function Atan2_Deg (Y, X : Float_64) return Float_64;

   --=========================================================================
   --  Conversion Functions
   --=========================================================================

   function Degrees_To_Radians (Degrees : Float_64) return Float_64;
   function Radians_To_Degrees (Radians : Float_64) return Float_64;

   function Feet_To_Meters (Feet : Float_64) return Float_64;
   function Meters_To_Feet (Meters : Float_64) return Float_64;

   function Knots_To_Mps (Knots : Float_64) return Float_64;
   function Mps_To_Knots (Mps : Float_64) return Float_64;

   --=========================================================================
   --  Helper Math Functions
   --=========================================================================

   function Sqrt (Value : Float_64) return Float_64;
   function Abs_Val (Value : Float_64) return Float_64;
   function Sign (Value : Float_64) return Float_64;

   function Min (A, B : Float_64) return Float_64;
   function Max (A, B : Float_64) return Float_64;

   function Clamp (Value, Min_Val, Max_Val : Float_64) return Float_64;

   --=========================================================================
   --  Vector Operations
   --=========================================================================

   function Vector_Magnitude (V : Vector_3D) return Float_64;
   function Vector_Normalize (V : Vector_3D) return Vector_3D;
   function Vector_Dot (A, B : Vector_3D) return Float_64;
   function Vector_Cross (A, B : Vector_3D) return Vector_3D;

   --=========================================================================
   --  Filter Functions
   --=========================================================================

   --  Low-pass filter (exponential moving average)
   function Low_Pass_Filter (
      Current_Value   : Float_64;
      Previous_Output : Float_64;
      Alpha           : Float_64
   ) return Float_64;

   --  Rate limiter
   function Rate_Limit (
      Current_Value   : Float_64;
      Previous_Value  : Float_64;
      Max_Rate        : Float_64;
      Delta_Time      : Float_64
   ) return Float_64;

end Math_Utils;
