-------------------------------------------------------------------------------
--  Flight Control System - Sensor Base Package
--
--  Base interface and common types for all sensors.
--  Each sensor is derived from this base class.
-------------------------------------------------------------------------------

with Flight_Types; use Flight_Types;
with Ada.Real_Time; use Ada.Real_Time;

package Sensor_Base is

   --=========================================================================
   --  Sensor Base Types
   --=========================================================================

   --  Sensor ID type
   type Sensor_ID_Type is (
      Sensor_IMU,
      Sensor_Barometer,
      Sensor_Airspeed,
      Sensor_GPS,
      Sensor_Magnetometer
   );

   --  Sensor state
   type Sensor_State is record
      ID            : Sensor_ID_Type;
      Health        : Sensor_Health := Healthy;
      Status        : System_Status := Status_OK;
      Last_Update   : Time := Clock;
      Update_Count  : Natural := 0;
      Error_Count   : Natural := 0;
      Is_Calibrated : Boolean := False;
   end record;

   --  Sensor statistics
   type Sensor_Statistics is record
      Total_Readings    : Natural := 0;
      Valid_Readings    : Natural := 0;
      Invalid_Readings  : Natural := 0;
      Average_Latency   : Float_64 := 0.0;
      Max_Latency       : Float_64 := 0.0;
   end record;

   --=========================================================================
   --  Sensor Calibration Types
   --=========================================================================

   --  Bias (offset) values
   type Bias_Vector is array (Axis_Index) of Float_64;

   --  Scale factors
   type Scale_Vector is array (Axis_Index) of Float_64;

   --  Calibration data
   type Calibration_Data is record
      Bias  : Bias_Vector := (others => 0.0);
      Scale : Scale_Vector := (others => 1.0);
      Is_Valid : Boolean := False;
   end record;

   --=========================================================================
   --  Helper Functions
   --=========================================================================

   --  Check sensor health status
   function Check_Sensor_Health (
      State : Sensor_State;
      Max_Update_Age : Time_Span := Ada.Real_Time.Milliseconds (100)
   ) return Sensor_Health;

   --  Update sensor state
   procedure Update_Sensor_State (
      State : in out Sensor_State;
      Is_Valid : Boolean
   );

   --  Apply calibration
   function Apply_Calibration (
      Raw_Value   : Float_64;
      Axis        : Axis_Index;
      Calibration : Calibration_Data
   ) return Float_64;

end Sensor_Base;
