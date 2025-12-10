-------------------------------------------------------------------------------
--  Flight Control System - Random Utilities Package
--
--  This package contains helper functions for sensor noise and random
--  data generation.
-------------------------------------------------------------------------------

with Flight_Types; use Flight_Types;

package Random_Utils is

   --=========================================================================
   --  Random Generator Initialization
   --=========================================================================

   --  Initialize random generator with seed
   procedure Initialize_Random (Seed : Natural := 0);

   --  Initialize random generator from system clock
   procedure Initialize_Random_From_Clock;

   --=========================================================================
   --  Basic Random Number Functions
   --=========================================================================

   --  Generate random number between 0.0 and 1.0
   function Random_Float return Float_64;

   --  Generate random number in specified range
   function Random_Range (Min, Max : Float_64) return Float_64;

   --  Generate random integer in specified range
   function Random_Integer (Min, Max : Integer) return Integer;

   --=========================================================================
   --  Noise Generation
   --=========================================================================

   --  Generate Gaussian (normal) distributed noise
   --  Mean: average value, Std_Dev: standard deviation
   function Gaussian_Noise (Mean, Std_Dev : Float_64) return Float_64;

   --  Generate white noise with specified amplitude
   function White_Noise (Amplitude : Float_64) return Float_64;

   --  Generate pink noise (low frequency)
   function Pink_Noise (Amplitude : Float_64) return Float_64;

   --=========================================================================
   --  Sensor Simulation Functions
   --=========================================================================

   --  Add sensor measurement noise
   function Add_Sensor_Noise (
      Value       : Float_64;
      Noise_Level : Float_64
   ) return Float_64;

   --  Simulate drift
   function Simulate_Drift (
      Current_Drift : Float_64;
      Drift_Rate    : Float_64;
      Delta_Time    : Float_64
   ) return Float_64;

   --  Random boolean with specified probability of true
   function Random_Boolean (Probability : Float_64 := 0.5) return Boolean;

end Random_Utils;
