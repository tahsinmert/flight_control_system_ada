-------------------------------------------------------------------------------
--  Flight Control System - GUI Types Package
--
--  Common types and constants for GUI components.
-------------------------------------------------------------------------------

with Flight_Types; use Flight_Types;

package GUI_Types is

   --=========================================================================
   --  Color Definitions
   --=========================================================================

   type RGB_Color is record
      R : Float_64 range 0.0 .. 1.0 := 0.0;
      G : Float_64 range 0.0 .. 1.0 := 0.0;
      B : Float_64 range 0.0 .. 1.0 := 0.0;
   end record;

   --  Standard colors
   Color_Black      : constant RGB_Color := (0.0, 0.0, 0.0);
   Color_White      : constant RGB_Color := (1.0, 1.0, 1.0);
   Color_Red        : constant RGB_Color := (0.9, 0.2, 0.2);
   Color_Green      : constant RGB_Color := (0.2, 0.8, 0.2);
   Color_Blue       : constant RGB_Color := (0.2, 0.4, 0.9);
   Color_Yellow     : constant RGB_Color := (0.9, 0.9, 0.2);
   Color_Orange     : constant RGB_Color := (0.9, 0.5, 0.1);
   Color_Cyan       : constant RGB_Color := (0.2, 0.8, 0.8);
   Color_Magenta    : constant RGB_Color := (0.8, 0.2, 0.8);
   Color_Gray       : constant RGB_Color := (0.5, 0.5, 0.5);
   Color_Dark_Gray  : constant RGB_Color := (0.2, 0.2, 0.2);
   Color_Light_Gray : constant RGB_Color := (0.8, 0.8, 0.8);

   --  Custom UI colors
   Color_Background   : constant RGB_Color := (0.12, 0.12, 0.15);
   Color_Panel        : constant RGB_Color := (0.18, 0.18, 0.22);
   Color_Border       : constant RGB_Color := (0.3, 0.3, 0.35);
   Color_Accent       : constant RGB_Color := (0.2, 0.6, 0.9);
   Color_Warning      : constant RGB_Color := (0.9, 0.7, 0.1);
   Color_Danger       : constant RGB_Color := (0.9, 0.2, 0.2);
   Color_Success      : constant RGB_Color := (0.2, 0.8, 0.4);
   Color_Sky_Upper    : constant RGB_Color := (0.3, 0.5, 0.9);
   Color_Sky_Lower    : constant RGB_Color := (0.6, 0.7, 0.9);
   Color_Ground       : constant RGB_Color := (0.4, 0.3, 0.2);

   --=========================================================================
   --  GUI Dimensions
   --=========================================================================

   --  Main window
   Window_Width  : constant := 1200;
   Window_Height : constant := 800;

   --  Instrument dimensions
   Attitude_Size : constant := 250;
   Gauge_Width   : constant := 80;
   Gauge_Height  : constant := 300;

   --=========================================================================
   --  Update Rates
   --=========================================================================

   GUI_Update_Interval : constant := 33;

end GUI_Types;
