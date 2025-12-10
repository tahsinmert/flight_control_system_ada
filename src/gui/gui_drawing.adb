-------------------------------------------------------------------------------
--  Flight Control System - GUI Drawing Package Body
-------------------------------------------------------------------------------

with Ada.Numerics.Elementary_Functions;
with Math_Utils;

package body GUI_Drawing is

   use Glib;

   Pi : constant Float_64 := 3.14159265358979;

   ---------------------------------------------------------------------------
   procedure Set_Color (Cr : Cairo.Cairo_Context; Color : RGB_Color) is
   begin
      Cairo.Set_Source_Rgb (Cr,
         Gdouble (Color.R),
         Gdouble (Color.G),
         Gdouble (Color.B));
   end Set_Color;

   ---------------------------------------------------------------------------
   procedure Set_Color_Alpha (
      Cr    : Cairo.Cairo_Context;
      Color : RGB_Color;
      Alpha : Float_64
   ) is
   begin
      Cairo.Set_Source_Rgba (Cr,
         Gdouble (Color.R),
         Gdouble (Color.G),
         Gdouble (Color.B),
         Gdouble (Alpha));
   end Set_Color_Alpha;

   ---------------------------------------------------------------------------
   procedure Draw_Rectangle (
      Cr     : Cairo.Cairo_Context;
      X, Y   : Float_64;
      Width  : Float_64;
      Height : Float_64;
      Fill   : Boolean := True
   ) is
   begin
      Cairo.Rectangle (Cr,
         Gdouble (X), Gdouble (Y),
         Gdouble (Width), Gdouble (Height));
      if Fill then
         Cairo.Fill (Cr);
      else
         Cairo.Stroke (Cr);
      end if;
   end Draw_Rectangle;

   ---------------------------------------------------------------------------
   procedure Draw_Rounded_Rectangle (
      Cr     : Cairo.Cairo_Context;
      X, Y   : Float_64;
      Width  : Float_64;
      Height : Float_64;
      Radius : Float_64;
      Fill   : Boolean := True
   ) is
      R : constant Gdouble := Gdouble (Radius);
      W : constant Gdouble := Gdouble (Width);
      H : constant Gdouble := Gdouble (Height);
      Xd : constant Gdouble := Gdouble (X);
      Yd : constant Gdouble := Gdouble (Y);
   begin
      Cairo.New_Sub_Path (Cr);
      Cairo.Arc (Cr, Xd + W - R, Yd + R, R, -Pi/2.0, 0.0);
      Cairo.Arc (Cr, Xd + W - R, Yd + H - R, R, 0.0, Pi/2.0);
      Cairo.Arc (Cr, Xd + R, Yd + H - R, R, Pi/2.0, Pi);
      Cairo.Arc (Cr, Xd + R, Yd + R, R, Pi, 3.0*Pi/2.0);
      Cairo.Close_Path (Cr);

      if Fill then
         Cairo.Fill (Cr);
      else
         Cairo.Stroke (Cr);
      end if;
   end Draw_Rounded_Rectangle;

   ---------------------------------------------------------------------------
   procedure Draw_Circle (
      Cr     : Cairo.Cairo_Context;
      Cx, Cy : Float_64;
      Radius : Float_64;
      Fill   : Boolean := True
   ) is
   begin
      Cairo.Arc (Cr,
         Gdouble (Cx), Gdouble (Cy),
         Gdouble (Radius), 0.0, 2.0 * Pi);
      if Fill then
         Cairo.Fill (Cr);
      else
         Cairo.Stroke (Cr);
      end if;
   end Draw_Circle;

   ---------------------------------------------------------------------------
   procedure Draw_Line (
      Cr         : Cairo.Cairo_Context;
      X1, Y1     : Float_64;
      X2, Y2     : Float_64;
      Line_Width : Float_64 := 1.0
   ) is
   begin
      Cairo.Set_Line_Width (Cr, Gdouble (Line_Width));
      Cairo.Move_To (Cr, Gdouble (X1), Gdouble (Y1));
      Cairo.Line_To (Cr, Gdouble (X2), Gdouble (Y2));
      Cairo.Stroke (Cr);
   end Draw_Line;

   ---------------------------------------------------------------------------
   procedure Draw_Text (
      Cr       : Cairo.Cairo_Context;
      X, Y     : Float_64;
      Text     : String;
      Size     : Float_64 := 12.0;
      Centered : Boolean := False
   ) is
      Extents : aliased Cairo.Cairo_Text_Extents;
   begin
      Cairo.Select_Font_Face (Cr, "Sans",
         Cairo.Cairo_Font_Slant_Normal,
         Cairo.Cairo_Font_Weight_Normal);
      Cairo.Set_Font_Size (Cr, Gdouble (Size));

      if Centered then
         Cairo.Text_Extents (Cr, Text, Extents'Access);
         Cairo.Move_To (Cr,
            Gdouble (X) - Extents.Width / 2.0,
            Gdouble (Y) + Extents.Height / 2.0);
      else
         Cairo.Move_To (Cr, Gdouble (X), Gdouble (Y));
      end if;

      Cairo.Show_Text (Cr, Text);
   end Draw_Text;

   ---------------------------------------------------------------------------
   procedure Draw_Attitude_Indicator (
      Cr           : Cairo.Cairo_Context;
      Cx, Cy       : Float_64;
      Size         : Float_64;
      Pitch        : Float_64;
      Roll         : Float_64
   ) is
      use Ada.Numerics.Elementary_Functions;

      Radius : constant Float_64 := Size / 2.0;
      Pitch_Scale : constant Float_64 := 4.0;

      Roll_Rad : constant Float_64 := Roll * Pi / 180.0;
      Pitch_Offset : constant Float_64 := Pitch * Pitch_Scale;

      procedure Draw_Sky_Ground is
         Y_Horizon : Float_64;
      begin
         Cairo.Save (Cr);

         --  Clip to circle
         Cairo.Arc (Cr, Gdouble (Cx), Gdouble (Cy), Gdouble (Radius), 0.0, 2.0*Pi);
         Cairo.Clip (Cr);

         --  Apply roll rotation
         Cairo.Translate (Cr, Gdouble (Cx), Gdouble (Cy));
         Cairo.Rotate (Cr, Gdouble (-Roll_Rad));
         Cairo.Translate (Cr, Gdouble (-Cx), Gdouble (-Cy));

         Y_Horizon := Cy + Pitch_Offset;

         --  Draw sky
         Set_Color (Cr, Color_Sky_Upper);
         Draw_Rectangle (Cr, Cx - Radius - 50.0, Y_Horizon - 500.0,
            Size + 100.0, 500.0, True);

         --  Draw ground
         Set_Color (Cr, Color_Ground);
         Draw_Rectangle (Cr, Cx - Radius - 50.0, Y_Horizon,
            Size + 100.0, 500.0, True);

         --  Horizon line
         Set_Color (Cr, Color_White);
         Draw_Line (Cr, Cx - Radius - 50.0, Y_Horizon,
            Cx + Radius + 50.0, Y_Horizon, 2.0);

         --  Pitch ladder
         for I in -4 .. 4 loop
            if I /= 0 then
               declare
                  Ladder_Y : constant Float_64 :=
                     Y_Horizon - Float_64 (I * 10) * Pitch_Scale;
                  Line_Width : constant Float_64 :=
                     (if abs I mod 2 = 0 then 40.0 else 20.0);
               begin
                  Draw_Line (Cr, Cx - Line_Width, Ladder_Y,
                     Cx + Line_Width, Ladder_Y, 1.5);
               end;
            end if;
         end loop;

         Cairo.Restore (Cr);
      end Draw_Sky_Ground;

      procedure Draw_Aircraft_Symbol is
      begin
         Cairo.Save (Cr);

         --  Center dot
         Set_Color (Cr, Color_Yellow);
         Draw_Circle (Cr, Cx, Cy, 4.0, True);

         --  Wings
         Cairo.Set_Line_Width (Cr, 4.0);
         Draw_Line (Cr, Cx - 50.0, Cy, Cx - 20.0, Cy, 4.0);
         Draw_Line (Cr, Cx + 20.0, Cy, Cx + 50.0, Cy, 4.0);

         --  Wing tips down
         Draw_Line (Cr, Cx - 50.0, Cy, Cx - 50.0, Cy + 10.0, 4.0);
         Draw_Line (Cr, Cx + 50.0, Cy, Cx + 50.0, Cy + 10.0, 4.0);

         Cairo.Restore (Cr);
      end Draw_Aircraft_Symbol;

      procedure Draw_Roll_Indicator is
         Tick_Angles : constant array (1 .. 9) of Float_64 :=
            (-60.0, -45.0, -30.0, -20.0, -10.0, 10.0, 20.0, 30.0, 45.0);
      begin
         Cairo.Save (Cr);

         --  Roll scale arc
         Set_Color (Cr, Color_White);
         Cairo.Set_Line_Width (Cr, 2.0);
         Cairo.Arc (Cr, Gdouble (Cx), Gdouble (Cy),
            Gdouble (Radius - 10.0),
            Gdouble (-150.0 * Pi / 180.0),
            Gdouble (-30.0 * Pi / 180.0));
         Cairo.Stroke (Cr);

         --  Roll ticks
         for Angle of Tick_Angles loop
            declare
               Ang_Rad : constant Float_64 := (Angle - 90.0) * Pi / 180.0;
               X1 : constant Float_64 := Cx + (Radius - 10.0) * Cos (Float (Ang_Rad));
               Y1 : constant Float_64 := Cy + (Radius - 10.0) * Sin (Float (Ang_Rad));
               X2 : constant Float_64 := Cx + (Radius - 20.0) * Cos (Float (Ang_Rad));
               Y2 : constant Float_64 := Cy + (Radius - 20.0) * Sin (Float (Ang_Rad));
            begin
               Draw_Line (Cr, X1, Y1, X2, Y2, 2.0);
            end;
         end loop;

         --  Current roll pointer (triangle)
         declare
            Ang_Rad : constant Float_64 := (-Roll - 90.0) * Pi / 180.0;
            Px : constant Float_64 := Cx + (Radius - 10.0) * Cos (Float (Ang_Rad));
            Py : constant Float_64 := Cy + (Radius - 10.0) * Sin (Float (Ang_Rad));
         begin
            Set_Color (Cr, Color_Yellow);
            Cairo.Move_To (Cr, Gdouble (Px), Gdouble (Py));
            Cairo.Line_To (Cr, Gdouble (Px - 8.0), Gdouble (Py + 15.0));
            Cairo.Line_To (Cr, Gdouble (Px + 8.0), Gdouble (Py + 15.0));
            Cairo.Close_Path (Cr);
            Cairo.Fill (Cr);
         end;

         --  Zero marker (triangle at top)
         Set_Color (Cr, Color_White);
         Cairo.Move_To (Cr, Gdouble (Cx), Gdouble (Cy - Radius + 10.0));
         Cairo.Line_To (Cr, Gdouble (Cx - 8.0), Gdouble (Cy - Radius + 25.0));
         Cairo.Line_To (Cr, Gdouble (Cx + 8.0), Gdouble (Cy - Radius + 25.0));
         Cairo.Close_Path (Cr);
         Cairo.Fill (Cr);

         Cairo.Restore (Cr);
      end Draw_Roll_Indicator;

   begin
      Cairo.Save (Cr);

      --  Background circle
      Set_Color (Cr, Color_Dark_Gray);
      Draw_Circle (Cr, Cx, Cy, Radius + 5.0, True);

      --  Draw components
      Draw_Sky_Ground;
      Draw_Roll_Indicator;
      Draw_Aircraft_Symbol;

      --  Border
      Set_Color (Cr, Color_Border);
      Cairo.Set_Line_Width (Cr, 3.0);
      Draw_Circle (Cr, Cx, Cy, Radius, False);

      Cairo.Restore (Cr);
   end Draw_Attitude_Indicator;

   ---------------------------------------------------------------------------
   procedure Draw_Heading_Indicator (
      Cr           : Cairo.Cairo_Context;
      Cx, Cy       : Float_64;
      Size         : Float_64;
      Heading      : Float_64
   ) is
      use Ada.Numerics.Elementary_Functions;

      Radius : constant Float_64 := Size / 2.0;
   begin
      Cairo.Save (Cr);

      --  Background
      Set_Color (Cr, Color_Panel);
      Draw_Circle (Cr, Cx, Cy, Radius, True);

      --  Compass rose (rotated by heading)
      Cairo.Save (Cr);
      Cairo.Translate (Cr, Gdouble (Cx), Gdouble (Cy));
      Cairo.Rotate (Cr, Gdouble (-Heading * Pi / 180.0));

      --  Draw tick marks and labels
      for I in 0 .. 35 loop
         declare
            Angle : constant Float_64 := Float_64 (I * 10) * Pi / 180.0;
            Is_Cardinal : constant Boolean := I mod 9 = 0;
            Is_Major : constant Boolean := I mod 3 = 0;

            Inner_R : Float_64;
            X1, Y1, X2, Y2 : Float_64;
         begin
            if Is_Cardinal then
               Inner_R := Radius - 25.0;
            elsif Is_Major then
               Inner_R := Radius - 15.0;
            else
               Inner_R := Radius - 10.0;
            end if;

            X1 := (Radius - 5.0) * Sin (Float (Angle));
            Y1 := -(Radius - 5.0) * Cos (Float (Angle));
            X2 := Inner_R * Sin (Float (Angle));
            Y2 := -Inner_R * Cos (Float (Angle));

            Set_Color (Cr, Color_White);
            Draw_Line (Cr, X1, Y1, X2, Y2,
               (if Is_Cardinal then 2.0 else 1.0));

            --  Cardinal labels
            if Is_Cardinal then
               declare
                  Label : constant String :=
                     (case I is
                        when 0 => "N",
                        when 9 => "E",
                        when 18 => "S",
                        when 27 => "W",
                        when others => "");
                  Label_X : constant Float_64 := (Radius - 40.0) * Sin (Float (Angle));
                  Label_Y : constant Float_64 := -(Radius - 40.0) * Cos (Float (Angle));
               begin
                  if Label'Length > 0 then
                     Cairo.Save (Cr);
                     Cairo.Translate (Cr, Gdouble (Label_X), Gdouble (Label_Y));
                     Cairo.Rotate (Cr, Gdouble (Heading * Pi / 180.0));
                     Draw_Text (Cr, 0.0, 0.0, Label, 14.0, True);
                     Cairo.Restore (Cr);
                  end if;
               end;
            end if;
         end;
      end loop;

      Cairo.Restore (Cr);

      --  Fixed aircraft symbol at top
      Set_Color (Cr, Color_Yellow);
      Cairo.Move_To (Cr, Gdouble (Cx), Gdouble (Cy - Radius + 30.0));
      Cairo.Line_To (Cr, Gdouble (Cx - 10.0), Gdouble (Cy - Radius + 50.0));
      Cairo.Line_To (Cr, Gdouble (Cx + 10.0), Gdouble (Cy - Radius + 50.0));
      Cairo.Close_Path (Cr);
      Cairo.Fill (Cr);

      --  Heading value
      Set_Color (Cr, Color_White);
      declare
         Hdg_Int : constant Integer := Integer (Heading) mod 360;
         Hdg_Str : constant String := Integer'Image (Hdg_Int);
      begin
         Draw_Text (Cr, Cx, Cy + Radius + 20.0,
            "HDG:" & Hdg_Str & "deg", 12.0, True);
      end;

      --  Border
      Set_Color (Cr, Color_Border);
      Cairo.Set_Line_Width (Cr, 2.0);
      Draw_Circle (Cr, Cx, Cy, Radius, False);

      Cairo.Restore (Cr);
   end Draw_Heading_Indicator;

   ---------------------------------------------------------------------------
   procedure Draw_Altitude_Tape (
      Cr           : Cairo.Cairo_Context;
      X, Y         : Float_64;
      Width        : Float_64;
      Height       : Float_64;
      Altitude     : Float_64;
      VSI          : Float_64
   ) is
      Center_Y : constant Float_64 := Y + Height / 2.0;
      Scale : constant Float_64 := 0.3;

      Alt_Int : constant Integer := Integer (Altitude);
      Alt_Base : constant Integer := (Alt_Int / 100) * 100;
   begin
      Cairo.Save (Cr);

      --  Background
      Set_Color (Cr, Color_Panel);
      Draw_Rounded_Rectangle (Cr, X, Y, Width, Height, 5.0, True);

      --  Clip to tape area
      Cairo.Rectangle (Cr, Gdouble (X + 2.0), Gdouble (Y + 2.0),
         Gdouble (Width - 4.0), Gdouble (Height - 4.0));
      Cairo.Clip (Cr);

      --  Draw altitude scale
      for I in -10 .. 10 loop
         declare
            Alt_Mark : constant Integer := Alt_Base + I * 100;
            Mark_Y : constant Float_64 :=
               Center_Y - Float_64 (Alt_Mark - Alt_Int) * Scale;
            Is_Major : constant Boolean := Alt_Mark mod 500 = 0;
         begin
            if Mark_Y > Y and Mark_Y < Y + Height then
               Set_Color (Cr, Color_White);

               if Is_Major then
                  Draw_Line (Cr, X + Width - 20.0, Mark_Y,
                     X + Width - 5.0, Mark_Y, 1.5);

                  declare
                     Alt_Str : constant String :=
                        Integer'Image (Alt_Mark / 100);
                  begin
                     Draw_Text (Cr, X + 5.0, Mark_Y + 4.0, Alt_Str, 10.0);
                  end;
               else
                  Draw_Line (Cr, X + Width - 12.0, Mark_Y,
                     X + Width - 5.0, Mark_Y, 1.0);
               end if;
            end if;
         end;
      end loop;

      Cairo.Reset_Clip (Cr);

      --  Current altitude box
      Set_Color (Cr, Color_Black);
      Draw_Rounded_Rectangle (Cr, X + 5.0, Center_Y - 15.0,
         Width - 10.0, 30.0, 3.0, True);
      Set_Color (Cr, Color_White);
      Cairo.Set_Line_Width (Cr, 1.0);
      Draw_Rounded_Rectangle (Cr, X + 5.0, Center_Y - 15.0,
         Width - 10.0, 30.0, 3.0, False);

      --  Current altitude value
      declare
         Alt_Str : constant String := Integer'Image (Alt_Int);
      begin
         Set_Color (Cr, Color_Green);
         Draw_Text (Cr, X + Width / 2.0, Center_Y, Alt_Str, 14.0, True);
      end;

      --  VSI arrow
      declare
         Arrow_Y : Float_64 := Math_Utils.Clamp (VSI / 50.0, -Height / 3.0, Height / 3.0);
      begin
         Set_Color (Cr, (if VSI >= 0.0 then Color_Cyan else Color_Orange));
         if abs VSI > 50.0 then
            Draw_Line (Cr, X + Width + 5.0, Center_Y,
               X + Width + 5.0, Center_Y - Arrow_Y, 3.0);
         end if;
      end;

      --  Label
      Set_Color (Cr, Color_Light_Gray);
      Draw_Text (Cr, X + Width / 2.0, Y + Height + 15.0, "ALT ft", 10.0, True);

      --  Border
      Set_Color (Cr, Color_Border);
      Cairo.Set_Line_Width (Cr, 1.0);
      Draw_Rounded_Rectangle (Cr, X, Y, Width, Height, 5.0, False);

      Cairo.Restore (Cr);
   end Draw_Altitude_Tape;

   ---------------------------------------------------------------------------
   procedure Draw_Airspeed_Tape (
      Cr           : Cairo.Cairo_Context;
      X, Y         : Float_64;
      Width        : Float_64;
      Height       : Float_64;
      Airspeed     : Float_64
   ) is
      Center_Y : constant Float_64 := Y + Height / 2.0;
      Scale : constant Float_64 := 3.0;

      Spd_Int : constant Integer := Integer (Airspeed);
      Spd_Base : constant Integer := (Spd_Int / 10) * 10;
   begin
      Cairo.Save (Cr);

      --  Background
      Set_Color (Cr, Color_Panel);
      Draw_Rounded_Rectangle (Cr, X, Y, Width, Height, 5.0, True);

      --  Clip
      Cairo.Rectangle (Cr, Gdouble (X + 2.0), Gdouble (Y + 2.0),
         Gdouble (Width - 4.0), Gdouble (Height - 4.0));
      Cairo.Clip (Cr);

      --  Draw speed scale
      for I in -15 .. 15 loop
         declare
            Spd_Mark : constant Integer := Spd_Base + I * 10;
            Mark_Y : constant Float_64 :=
               Center_Y - Float_64 (Spd_Mark - Spd_Int) * Scale;
            Is_Major : constant Boolean := Spd_Mark mod 20 = 0;
         begin
            if Mark_Y > Y and Mark_Y < Y + Height and Spd_Mark >= 0 then
               Set_Color (Cr, Color_White);

               if Is_Major then
                  Draw_Line (Cr, X + 5.0, Mark_Y, X + 20.0, Mark_Y, 1.5);

                  declare
                     Spd_Str : constant String := Integer'Image (Spd_Mark);
                  begin
                     Draw_Text (Cr, X + Width - 25.0, Mark_Y + 4.0, Spd_Str, 10.0);
                  end;
               else
                  Draw_Line (Cr, X + 5.0, Mark_Y, X + 12.0, Mark_Y, 1.0);
               end if;
            end if;
         end;
      end loop;

      Cairo.Reset_Clip (Cr);

      --  Current speed box
      Set_Color (Cr, Color_Black);
      Draw_Rounded_Rectangle (Cr, X + 5.0, Center_Y - 15.0,
         Width - 10.0, 30.0, 3.0, True);
      Set_Color (Cr, Color_White);
      Draw_Rounded_Rectangle (Cr, X + 5.0, Center_Y - 15.0,
         Width - 10.0, 30.0, 3.0, False);

      --  Current speed value
      declare
         Spd_Str : constant String := Integer'Image (Spd_Int);
      begin
         Set_Color (Cr, Color_Green);
         Draw_Text (Cr, X + Width / 2.0, Center_Y, Spd_Str, 14.0, True);
      end;

      --  Label
      Set_Color (Cr, Color_Light_Gray);
      Draw_Text (Cr, X + Width / 2.0, Y + Height + 15.0, "IAS kts", 10.0, True);

      --  Border
      Set_Color (Cr, Color_Border);
      Draw_Rounded_Rectangle (Cr, X, Y, Width, Height, 5.0, False);

      Cairo.Restore (Cr);
   end Draw_Airspeed_Tape;

   ---------------------------------------------------------------------------
   procedure Draw_VSI (
      Cr           : Cairo.Cairo_Context;
      X, Y         : Float_64;
      Width        : Float_64;
      Height       : Float_64;
      VSI          : Float_64
   ) is
      Center_Y : constant Float_64 := Y + Height / 2.0;
      Max_VSI : constant Float_64 := 2000.0;
      Scale : constant Float_64 := (Height / 2.0 - 20.0) / Max_VSI;

      VSI_Clamped : constant Float_64 :=
         Math_Utils.Clamp (VSI, -Max_VSI, Max_VSI);
      Bar_Height : constant Float_64 := abs (VSI_Clamped) * Scale;
   begin
      Cairo.Save (Cr);

      --  Background
      Set_Color (Cr, Color_Panel);
      Draw_Rounded_Rectangle (Cr, X, Y, Width, Height, 5.0, True);

      --  Center line
      Set_Color (Cr, Color_Gray);
      Draw_Line (Cr, X + 5.0, Center_Y, X + Width - 5.0, Center_Y, 1.0);

      --  VSI bar
      if VSI >= 0.0 then
         Set_Color (Cr, Color_Cyan);
         Draw_Rectangle (Cr, X + 10.0, Center_Y - Bar_Height,
            Width - 20.0, Bar_Height, True);
      else
         Set_Color (Cr, Color_Orange);
         Draw_Rectangle (Cr, X + 10.0, Center_Y,
            Width - 20.0, Bar_Height, True);
      end if;

      --  Scale marks
      Set_Color (Cr, Color_White);
      for I in 1 .. 4 loop
         declare
            Val : constant Float_64 := Float_64 (I * 500);
            Mark_Y : constant Float_64 := Val * Scale;
         begin
            Draw_Line (Cr, X + 5.0, Center_Y - Mark_Y,
               X + 10.0, Center_Y - Mark_Y, 1.0);
            Draw_Line (Cr, X + 5.0, Center_Y + Mark_Y,
               X + 10.0, Center_Y + Mark_Y, 1.0);
         end;
      end loop;

      --  Value
      declare
         VSI_Int : constant Integer := Integer (VSI);
         VSI_Str : constant String := Integer'Image (VSI_Int);
      begin
         Set_Color (Cr, Color_White);
         Draw_Text (Cr, X + Width / 2.0, Y + Height - 15.0, VSI_Str, 10.0, True);
      end;

      --  Label
      Set_Color (Cr, Color_Light_Gray);
      Draw_Text (Cr, X + Width / 2.0, Y + Height + 15.0, "VSI", 10.0, True);

      --  Border
      Set_Color (Cr, Color_Border);
      Draw_Rounded_Rectangle (Cr, X, Y, Width, Height, 5.0, False);

      Cairo.Restore (Cr);
   end Draw_VSI;

   ---------------------------------------------------------------------------
   procedure Draw_Gauge (
      Cr           : Cairo.Cairo_Context;
      X, Y         : Float_64;
      Width        : Float_64;
      Height       : Float_64;
      Value        : Float_64;
      Label        : String;
      Color        : RGB_Color := Color_Accent
   ) is
      Bar_Height : constant Float_64 := (Height - 30.0) *
         Math_Utils.Clamp (Value, 0.0, 1.0);
   begin
      Cairo.Save (Cr);

      --  Background
      Set_Color (Cr, Color_Panel);
      Draw_Rounded_Rectangle (Cr, X, Y, Width, Height, 5.0, True);

      --  Empty bar background
      Set_Color (Cr, Color_Dark_Gray);
      Draw_Rounded_Rectangle (Cr, X + 10.0, Y + 10.0,
         Width - 20.0, Height - 30.0, 3.0, True);

      --  Filled bar
      if Bar_Height > 0.0 then
         Set_Color (Cr, Color);
         Draw_Rounded_Rectangle (Cr, X + 10.0,
            Y + Height - 20.0 - Bar_Height,
            Width - 20.0, Bar_Height, 3.0, True);
      end if;

      --  Percentage text
      declare
         Pct : constant Integer := Integer (Value * 100.0);
         Pct_Str : constant String := Integer'Image (Pct) & "%";
      begin
         Set_Color (Cr, Color_White);
         Draw_Text (Cr, X + Width / 2.0, Y + Height / 2.0, Pct_Str, 12.0, True);
      end;

      --  Label
      Set_Color (Cr, Color_Light_Gray);
      Draw_Text (Cr, X + Width / 2.0, Y + Height + 15.0, Label, 10.0, True);

      --  Border
      Set_Color (Cr, Color_Border);
      Draw_Rounded_Rectangle (Cr, X, Y, Width, Height, 5.0, False);

      Cairo.Restore (Cr);
   end Draw_Gauge;

   ---------------------------------------------------------------------------
   procedure Draw_Alarm_Indicator (
      Cr           : Cairo.Cairo_Context;
      X, Y         : Float_64;
      Width        : Float_64;
      Height       : Float_64;
      Alarm_Active : Boolean;
      Alarm_Text   : String
   ) is
   begin
      Cairo.Save (Cr);

      --  Background (flashing red if alarm)
      if Alarm_Active then
         Set_Color (Cr, Color_Danger);
      else
         Set_Color (Cr, Color_Panel);
      end if;
      Draw_Rounded_Rectangle (Cr, X, Y, Width, Height, 5.0, True);

      --  Text
      if Alarm_Active then
         Set_Color (Cr, Color_White);
         Draw_Text (Cr, X + Width / 2.0, Y + Height / 2.0,
            Alarm_Text, 14.0, True);
      else
         Set_Color (Cr, Color_Gray);
         Draw_Text (Cr, X + Width / 2.0, Y + Height / 2.0,
            "NO ALARM", 12.0, True);
      end if;

      --  Border
      Set_Color (Cr, (if Alarm_Active then Color_Red else Color_Border));
      Cairo.Set_Line_Width (Cr, (if Alarm_Active then 2.0 else 1.0));
      Draw_Rounded_Rectangle (Cr, X, Y, Width, Height, 5.0, False);

      Cairo.Restore (Cr);
   end Draw_Alarm_Indicator;

   ---------------------------------------------------------------------------
   procedure Draw_Status_Light (
      Cr           : Cairo.Cairo_Context;
      Cx, Cy       : Float_64;
      Radius       : Float_64;
      Is_Active    : Boolean;
      Active_Color : RGB_Color := Color_Green
   ) is
   begin
      Cairo.Save (Cr);

      --  Shadow
      Set_Color_Alpha (Cr, Color_Black, 0.5);
      Draw_Circle (Cr, Cx + 2.0, Cy + 2.0, Radius, True);

      --  Main circle
      if Is_Active then
         Set_Color (Cr, Active_Color);
      else
         Set_Color (Cr, Color_Dark_Gray);
      end if;
      Draw_Circle (Cr, Cx, Cy, Radius, True);

      --  Highlight
      Set_Color_Alpha (Cr, Color_White, 0.3);
      Draw_Circle (Cr, Cx - Radius * 0.3, Cy - Radius * 0.3,
         Radius * 0.3, True);

      --  Border
      Set_Color (Cr, Color_Border);
      Cairo.Set_Line_Width (Cr, 1.0);
      Draw_Circle (Cr, Cx, Cy, Radius, False);

      Cairo.Restore (Cr);
   end Draw_Status_Light;

end GUI_Drawing;
