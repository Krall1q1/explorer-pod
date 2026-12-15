
unit ui_theme;

{$mode objfpc}{$H+}

interface

uses
  Windows;

const
  SCREEN_W = 480;
  SCREEN_H = 272;

  COL_BG_LIGHT    = $00F7F5F2;
  COL_CARD_WHITE  = $00FFFFFF;
  COL_CARD_BORDER = $00E5E0DA;
  COL_TEXT_DARK   = $0022201E;
  COL_TEXT_MUTED  = $008A857F;
  COL_ACCENT_BLUE = $00FF7A00;

procedure DrawRoundCard(
  DC: HDC;
  X, Y, W, H, Radius: Integer;
  FillCol, BorderCol: COLORREF
);

procedure DrawCenteredLabel(
  DC: HDC;
  const Text: WideString;
  X, Y, W, H, FontSize: Integer;
  Bold: Boolean;
  Col: COLORREF
);

implementation

procedure DrawRoundCard(
  DC: HDC;
  X, Y, W, H, Radius: Integer;
  FillCol, BorderCol: COLORREF
);
var
  Brush, OldBrush: HBRUSH;
  Pen, OldPen: HPEN;
begin
  Brush := CreateSolidBrush(FillCol);
  Pen := CreatePen(PS_SOLID, 1, BorderCol);

  OldBrush := SelectObject(DC, Brush);
  OldPen := SelectObject(DC, Pen);

  RoundRect(
    DC,
    X,
    Y,
    X + W,
    Y + H,
    Radius,
    Radius
  );

  SelectObject(DC, OldPen);
  SelectObject(DC, OldBrush);

  DeleteObject(Pen);
  DeleteObject(Brush);
end;

procedure DrawCenteredLabel(
  DC: HDC;
  const Text: WideString;
  X, Y, W, H, FontSize: Integer;
  Bold: Boolean;
  Col: COLORREF
);
var
  Font, OldFont: HFONT;
  R: TRect;
  Weight: Integer;
begin
  if Bold then
    Weight := FW_BOLD
  else
    Weight := FW_NORMAL;

  Font := CreateFont(
    -FontSize,
    0,
    0,
    0,
    Weight,
    0,
    0,
    0,
    DEFAULT_CHARSET,
    OUT_DEFAULT_PRECIS,
    CLIP_DEFAULT_PRECIS,
    DEFAULT_QUALITY,
    DEFAULT_PITCH or FF_SWISS,
    'Tahoma'
  );

  OldFont := SelectObject(DC, Font);

  SetBkMode(DC, TRANSPARENT);
  SetTextColor(DC, Col);

  R.Left := X;
  R.Top := Y;
  R.Right := X + W;
  R.Bottom := Y + H;

  DrawTextW(
    DC,
    PWideChar(Text),
    Length(Text),
    R,
    DT_CENTER or DT_VCENTER or DT_SINGLELINE
  );

  SelectObject(DC, OldFont);
  DeleteObject(Font);
end;

end.
