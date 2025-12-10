-------------------------------------------------------------------------------
--  Flight Control System - Core Types Package
--
--  This package defines the fundamental types used throughout the flight
--  control system. All sensor data, control parameters, and system states
--  use these types.
--
--  Author: Flight Control System Team
--  Date: 2024
--  Platform: macOS (Apple Silicon M4 Pro)
-------------------------------------------------------------------------------

package Flight_Types is

   --=========================================================================
   --  Basic Numeric Types
   --=========================================================================

   --  High precision floating point type (64-bit)
   type Float_64 is digits 15;

   --  Standard floating point type (32-bit)
   type Float_32 is digits 6;

   --  Angle type: -180.0 .. +180.0 degrees
   type Angle_Type is new Float_64 range -180.0 .. 180.0;

   --  Positive angle type: 0.0 .. 360.0 degrees
   type Positive_Angle_Type is new Float_64 range 0.0 .. 360.0;

   --  Speed type: 0.0 .. 1000.0 knots
   type Speed_Type is new Float_64 range 0.0 .. 1000.0;

   --  Altitude type: -1000.0 .. 50000.0 feet
   type Altitude_Type is new Float_64 range -1000.0 .. 50_000.0;

   --  Temperature type: -100.0 .. 100.0 Celsius
   type Temperature_Type is new Float_64 range -100.0 .. 100.0;

   --  Pressure type: 0.0 .. 2000.0 hPa
   type Pressure_Type is new Float_64 range 0.0 .. 2000.0;

   --  Acceleration type: -20.0 .. 20.0 g
   type Acceleration_Type is new Float_64 range -20.0 .. 20.0;

   --  Angular rate type: -500.0 .. 500.0 degrees/second
   type Angular_Rate_Type is new Float_64 range -500.0 .. 500.0;

   --  Percent type: 0.0 .. 100.0
   type Percent_Type is new Float_64 range 0.0 .. 100.0;

   --  Control output: -1.0 .. 1.0 normalized range
   type Control_Output_Type is new Float_64 range -1.0 .. 1.0;

   --  PID gain type: 0.0 .. 100.0
   type PID_Gain_Type is new Float_64 range 0.0 .. 100.0;

   --=========================================================================
   --  3D Vector Types
   --=========================================================================

   --  3D vector component index type
   type Axis_Index is (X_Axis, Y_Axis, Z_Axis);

   --  General 3D vector type
   type Vector_3D is array (Axis_Index) of Float_64;

   --  Acceleration vector (in g)
   type Acceleration_Vector is array (Axis_Index) of Acceleration_Type;

   --  Angular rate vector (in degrees/second)
   type Angular_Rate_Vector is array (Axis_Index) of Angular_Rate_Type;

   --=========================================================================
   --  Orientation Types (Euler Angles)
   --=========================================================================

   --  Pitch (nose up/down): -90.0 .. +90.0 degrees
   subtype Pitch_Type is Angle_Type range -90.0 .. 90.0;

   --  Roll (wing tilt): -180.0 .. +180.0 degrees
   subtype Roll_Type is Angle_Type;

   --  Yaw (heading): -180.0 .. +180.0 degrees
   subtype Yaw_Type is Angle_Type;

   --  Full orientation structure
   type Orientation_Type is record
      Pitch : Pitch_Type := 0.0;
      Roll  : Roll_Type  := 0.0;
      Yaw   : Yaw_Type   := 0.0;
   end record;

   --=========================================================================
   --  System Status Types
   --=========================================================================

   --  General system status
   type System_Status is (
      Status_OK,
      Status_Warning,
      Status_Error,
      Status_Critical,
      Status_Offline
   );

   --  Sensor health status
   type Sensor_Health is (
      Healthy,
      Degraded,
      Faulty,
      Disconnected
   );

   --  Alarm types
   type Alarm_Type is (
      No_Alarm,
      Low_Altitude,
      High_Speed,
      Stall_Warning,
      Sensor_Failure,
      Control_Failure,
      System_Overload
   );

   --  Simulation state
   type Simulation_State is (
      Stopped,
      Running,
      Paused,
      Emergency
   );

   --=========================================================================
   --  Time Types
   --=========================================================================

   --  Time in milliseconds
   type Milliseconds is new Natural;

   --  Timestamp (seconds since epoch)
   type Timestamp_Type is new Float_64;

   --=========================================================================
   --  Constants
   --=========================================================================

   --  Physical constants
   Gravity_Constant     : constant Float_64 := 9.80665;
   Sea_Level_Pressure   : constant Pressure_Type := 1013.25;
   Standard_Temperature : constant Temperature_Type := 15.0;

   --  Conversion constants
   Feet_To_Meters       : constant Float_64 := 0.3048;
   Meters_To_Feet       : constant Float_64 := 3.28084;
   Knots_To_Ms          : constant Float_64 := 0.514444;
   Ms_To_Knots          : constant Float_64 := 1.94384;
   Deg_To_Rad           : constant Float_64 := 0.0174533;
   Rad_To_Deg           : constant Float_64 := 57.2958;

   --  Default PID gains
   Default_Kp           : constant PID_Gain_Type := 1.0;
   Default_Ki           : constant PID_Gain_Type := 0.1;
   Default_Kd           : constant PID_Gain_Type := 0.05;

   --  Task frequencies (Hz)
   Sensor_Update_Rate   : constant := 100;
   Control_Update_Rate  : constant := 50;
   Telemetry_Rate       : constant := 10;
   GUI_Update_Rate      : constant := 30;

   --=========================================================================
   --  Helper Functions
   --=========================================================================

   --  Clamp value to specified range
   function Clamp (Value, Min_Val, Max_Val : Float_64) return Float_64;

   --  Normalize angle to -180..180 range
   function Normalize_Angle (Angle : Float_64) return Angle_Type;

   --  Linear interpolation between two values
   function Lerp (A, B, T : Float_64) return Float_64;

end Flight_Types;
