-------------------------------------------------------------------------------
--  Flight Control System - Random Utilities Package Body
-------------------------------------------------------------------------------

with Ada.Numerics.Float_Random;
with Ada.Calendar;
with Ada.Numerics.Elementary_Functions;

package body Random_Utils is

   --  Global random generator
   Gen : Ada.Numerics.Float_Random.Generator;

   --  Pink noise state
   Pink_State : Float_64 := 0.0;

   --  Initialization flag
   Is_Initialized : Boolean := False;

   ---------------------------------------------------------------------------
   procedure Initialize_Random (Seed : Natural := 0) is
   begin
      Ada.Numerics.Float_Random.Reset (Gen, Seed);
      Is_Initialized := True;
   end Initialize_Random;

   ---------------------------------------------------------------------------
   procedure Initialize_Random_From_Clock is
      use Ada.Calendar;
      Now : constant Time := Clock;
      Seed_Value : Natural;
   begin
      Seed_Value := Natural (Seconds (Now)) mod (Natural'Last / 2);
      Ada.Numerics.Float_Random.Reset (Gen, Seed_Value);
      Is_Initialized := True;
   end Initialize_Random_From_Clock;

   ---------------------------------------------------------------------------
   function Random_Float return Float_64 is
   begin
      if not Is_Initialized then
         Initialize_Random_From_Clock;
      end if;
      return Float_64 (Ada.Numerics.Float_Random.Random (Gen));
   end Random_Float;

   ---------------------------------------------------------------------------
   function Random_Range (Min, Max : Float_64) return Float_64 is
   begin
      return Min + Random_Float * (Max - Min);
   end Random_Range;

   ---------------------------------------------------------------------------
   function Random_Integer (Min, Max : Integer) return Integer is
      Range_Size : constant Float_64 := Float_64 (Max - Min + 1);
      Random_Val : constant Float_64 := Random_Float * Range_Size;
   begin
      return Min + Integer (Float_64'Floor (Random_Val));
   end Random_Integer;

   ---------------------------------------------------------------------------
   function Gaussian_Noise (Mean, Std_Dev : Float_64) return Float_64 is
      use Ada.Numerics.Elementary_Functions;
      U1, U2 : Float_64;
      Z0 : Float_64;
   begin
      --  Box-Muller transform for Gaussian distribution
      loop
         U1 := Random_Float;
         exit when U1 > 0.0;
      end loop;

      U2 := Random_Float;

      Z0 := Float_64 (Ada.Numerics.Elementary_Functions.Sqrt (Float (-2.0 * Float_64 (Ada.Numerics.Elementary_Functions.Log (Float (U1)))))) *
            Float_64 (Ada.Numerics.Elementary_Functions.Cos (Float (2.0 * 3.14159265358979 * U2)));

      return Mean + Z0 * Std_Dev;
   end Gaussian_Noise;

   ---------------------------------------------------------------------------
   function White_Noise (Amplitude : Float_64) return Float_64 is
   begin
      return Random_Range (-Amplitude, Amplitude);
   end White_Noise;

   ---------------------------------------------------------------------------
   function Pink_Noise (Amplitude : Float_64) return Float_64 is
      White : constant Float_64 := White_Noise (Amplitude);
      Alpha : constant Float_64 := 0.9;
   begin
      --  Simple first-order IIR filter for pink noise approximation
      Pink_State := Alpha * Pink_State + (1.0 - Alpha) * White;
      return Pink_State;
   end Pink_Noise;

   ---------------------------------------------------------------------------
   function Add_Sensor_Noise (
      Value       : Float_64;
      Noise_Level : Float_64
   ) return Float_64 is
      Noise : constant Float_64 := Gaussian_Noise (0.0, Noise_Level);
   begin
      return Value + Noise;
   end Add_Sensor_Noise;

   ---------------------------------------------------------------------------
   function Simulate_Drift (
      Current_Drift : Float_64;
      Drift_Rate    : Float_64;
      Delta_Time    : Float_64
   ) return Float_64 is
      Drift_Change : constant Float_64 :=
         Gaussian_Noise (0.0, Drift_Rate * Delta_Time);
   begin
      return Current_Drift + Drift_Change;
   end Simulate_Drift;

   ---------------------------------------------------------------------------
   function Random_Boolean (Probability : Float_64 := 0.5) return Boolean is
   begin
      return Random_Float < Probability;
   end Random_Boolean;

end Random_Utils;
