-------------------------------------------------------------------------------
--  Flight Control System - GUI Drawing Package
--
--  Custom drawing functions with Cairo.
--  For instruments and indicators.
-------------------------------------------------------------------------------

with Flight_Types; use Flight_Types;
with GUI_Types; use GUI_Types;
with Cairo;
with Glib;

package GUI_Drawing is

   --=========================================================================
   --  Basic Drawing Functions
   --=========================================================================

   --  Set color
   procedure Set_Color (Cr : Cairo.Cairo_Context; Color : RGB_Color);
   procedure Set_Color_Alpha (
      Cr    : Cairo.Cairo_Context;
      Color : RGB_Color;
      Alpha : Float_64
   );

   --  Draw rectangle
   procedure Draw_Rectangle (
      Cr     : Cairo.Cairo_Context;
      X, Y   : Float_64;
      Width  : Float_64;
      Height : Float_64;
      Fill   : Boolean := True
   );

   --  Draw rounded rectangle
   procedure Draw_Rounded_Rectangle (
      Cr     : Cairo.Cairo_Context;
      X, Y   : Float_64;
      Width  : Float_64;
      Height : Float_64;
      Radius : Float_64;
      Fill   : Boolean := True
   );

   --  Draw circle
   procedure Draw_Circle (
      Cr     : Cairo.Cairo_Context;
      Cx, Cy : Float_64;
      Radius : Float_64;
      Fill   : Boolean := True
   );

   --  Draw line
   procedure Draw_Line (
      Cr         : Cairo.Cairo_Context;
      X1, Y1     : Float_64;
      X2, Y2     : Float_64;
      Line_Width : Float_64 := 1.0
   );

   --  Draw text
   procedure Draw_Text (
      Cr       : Cairo.Cairo_Context;
      X, Y     : Float_64;
      Text     : String;
      Size     : Float_64 := 12.0;
      Centered : Boolean := False
   );

   --=========================================================================
   --  Instrument Drawing Functions
   --=========================================================================

   --  Attitude Indicator (Artificial Horizon)
   procedure Draw_Attitude_Indicator (
      Cr           : Cairo.Cairo_Context;
      Cx, Cy       : Float_64;
      Size         : Float_64;
      Pitch        : Float_64;
      Roll         : Float_64
   );

   --  Heading Indicator (Compass)
   procedure Draw_Heading_Indicator (
      Cr           : Cairo.Cairo_Context;
      Cx, Cy       : Float_64;
      Size         : Float_64;
      Heading      : Float_64
   );

   --  Altitude Tape
   procedure Draw_Altitude_Tape (
      Cr           : Cairo.Cairo_Context;
      X, Y         : Float_64;
      Width        : Float_64;
      Height       : Float_64;
      Altitude     : Float_64;
      VSI          : Float_64
   );

   --  Airspeed Tape
   procedure Draw_Airspeed_Tape (
      Cr           : Cairo.Cairo_Context;
      X, Y         : Float_64;
      Width        : Float_64;
      Height       : Float_64;
      Airspeed     : Float_64
   );

   --  Vertical Speed Indicator
   procedure Draw_VSI (
      Cr           : Cairo.Cairo_Context;
      X, Y         : Float_64;
      Width        : Float_64;
      Height       : Float_64;
      VSI          : Float_64
   );

   --  Progress Bar / Gauge
   procedure Draw_Gauge (
      Cr           : Cairo.Cairo_Context;
      X, Y         : Float_64;
      Width        : Float_64;
      Height       : Float_64;
      Value        : Float_64;
      Label        : String;
      Color        : RGB_Color := Color_Accent
   );

   --  Alarm Indicator
   procedure Draw_Alarm_Indicator (
      Cr           : Cairo.Cairo_Context;
      X, Y         : Float_64;
      Width        : Float_64;
      Height       : Float_64;
      Alarm_Active : Boolean;
      Alarm_Text   : String
   );

   --  Status Light
   procedure Draw_Status_Light (
      Cr           : Cairo.Cairo_Context;
      Cx, Cy       : Float_64;
      Radius       : Float_64;
      Is_Active    : Boolean;
      Active_Color : RGB_Color := Color_Green
   );

end GUI_Drawing;
