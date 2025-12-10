-------------------------------------------------------------------------------
--  Flight Control System - Barometer Sensor Package
--
--  Barometric pressure and altitude sensor simulation.
--  Calculates altitude from pressure measurement.
-------------------------------------------------------------------------------

with Flight_Types; use Flight_Types;
with Sensor_Base; use Sensor_Base;

package Barometer_Sensor is

   --=========================================================================
   --  Barometer Data Types
   --=========================================================================

   --  Barometer data
   type Barometer_Data is record
      Pressure      : Pressure_Type := 1013.25;
      Temperature   : Temperature_Type := 15.0;
      Altitude      : Altitude_Type := 0.0;
      Altitude_Rate : Float_64 := 0.0;
      QNH           : Pressure_Type := 1013.25;
      State         : Sensor_State := (
         ID            => Sensor_Barometer,
         Health        => Healthy,
         Status        => Status_OK,
         others        => <>
      );
      Timestamp     : Timestamp_Type := 0.0;
   end record;

   --=========================================================================
   --  Public Interface
   --=========================================================================

   --  Initialize barometer
   procedure Initialize (
      Initial_Altitude : Altitude_Type := 0.0;
      Noise_Level      : Float_64 := 0.5
   );

   --  Reset barometer
   procedure Reset;

   --  Update barometer data
   procedure Update (Delta_Time : Float_64);

   --  Get current data
   function Get_Data return Barometer_Data;

   --  Get current altitude (feet)
   function Get_Altitude return Altitude_Type;

   --  Get current pressure (hPa)
   function Get_Pressure return Pressure_Type;

   --  Get vertical speed (feet/min)
   function Get_Vertical_Speed return Float_64;

   --  Get sensor state
   function Get_State return Sensor_State;

   --  Get sensor health
   function Get_Health return Sensor_Health;

   --=========================================================================
   --  Simulation Controls
   --=========================================================================

   --  Set target altitude
   procedure Set_Target_Altitude (Target : Altitude_Type);

   --  Set climb/descent rate (feet/min)
   procedure Set_Climb_Rate (Rate : Float_64);

   --  Set QNH (reference pressure)
   procedure Set_QNH (Pressure : Pressure_Type);

   --  Set noise level
   procedure Set_Noise_Level (Level : Float_64);

   --  Calibrate
   procedure Calibrate (Reference_Altitude : Altitude_Type := 0.0);

private

   --  Simulation state
   type Barometer_Simulation_State is record
      Current_Altitude  : Float_64 := 0.0;
      Target_Altitude   : Float_64 := 0.0;
      Climb_Rate        : Float_64 := 0.0;
      Previous_Altitude : Float_64 := 0.0;
      QNH               : Float_64 := 1013.25;
      Noise_Level       : Float_64 := 0.5;
      Total_Time        : Float_64 := 0.0;
      Is_Initialized    : Boolean := False;
   end record;

end Barometer_Sensor;
