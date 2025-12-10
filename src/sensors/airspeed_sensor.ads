-------------------------------------------------------------------------------
--  Flight Control System - Airspeed Sensor Package
--
--  Airspeed sensor simulation.
--  Simulates pitot-static system.
-------------------------------------------------------------------------------

with Flight_Types; use Flight_Types;
with Sensor_Base; use Sensor_Base;

package Airspeed_Sensor is

   --=========================================================================
   --  Airspeed Data Types
   --=========================================================================

   --  Airspeed data
   type Airspeed_Data is record
      IAS           : Speed_Type := 0.0;
      TAS           : Speed_Type := 0.0;
      Mach          : Float_64 := 0.0;
      Dynamic_Press : Pressure_Type := 0.0;
      State         : Sensor_State := (
         ID            => Sensor_Airspeed,
         Health        => Healthy,
         Status        => Status_OK,
         others        => <>
      );
      Timestamp     : Timestamp_Type := 0.0;
   end record;

   --=========================================================================
   --  Public Interface
   --=========================================================================

   --  Initialize sensor
   procedure Initialize (
      Initial_Airspeed : Speed_Type := 0.0;
      Noise_Level      : Float_64 := 0.2
   );

   --  Reset sensor
   procedure Reset;

   --  Update data
   procedure Update (
      Delta_Time   : Float_64;
      Altitude     : Altitude_Type := 0.0;
      Temperature  : Temperature_Type := 15.0
   );

   --  Get current data
   function Get_Data return Airspeed_Data;

   --  Get IAS (knots)
   function Get_IAS return Speed_Type;

   --  Get TAS (knots)
   function Get_TAS return Speed_Type;

   --  Get Mach number
   function Get_Mach return Float_64;

   --  Get sensor state
   function Get_State return Sensor_State;

   --  Get sensor health
   function Get_Health return Sensor_Health;

   --=========================================================================
   --  Simulation Controls
   --=========================================================================

   --  Set target airspeed
   procedure Set_Target_Airspeed (Target : Speed_Type);

   --  Set acceleration (knots/second)
   procedure Set_Acceleration (Accel : Float_64);

   --  Set noise level
   procedure Set_Noise_Level (Level : Float_64);

   --  Calibrate
   procedure Calibrate;

private

   --  Simulation state
   type Airspeed_Simulation_State is record
      Current_Speed   : Float_64 := 0.0;
      Target_Speed    : Float_64 := 0.0;
      Acceleration    : Float_64 := 0.0;
      Noise_Level     : Float_64 := 0.2;
      Total_Time      : Float_64 := 0.0;
      Is_Initialized  : Boolean := False;
   end record;

end Airspeed_Sensor;
