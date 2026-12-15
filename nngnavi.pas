program nngnavi;

{$mode objfpc}{$H+}

uses
  Windows, SysUtils, ui_theme, app_launcher;

type
  TMenuTile = record
    Title: WideString;
    Subtitle: WideString;
    TargetExe: WideString;
    X, Y, W, H: Integer;
  end;

var
  Tiles: array[0..3] of TMenuTile;
  ActiveIndex: Integer = -1;

procedure InitTiles;
var
  BaseDir: WideString;
begin
  BaseDir := ExtractFilePath(ParamStr(0));

  Tiles[0].Title := 'Navigasyon';
  Tiles[0].Subtitle := 'iGO Primo Baslat';
  Tiles[0].TargetExe := BaseDir + 'Primo\Primo.exe';
  Tiles[0].X := 20; Tiles[0].Y := 64; Tiles[0].W := 212; Tiles[0].H := 86;

  Tiles[1].Title := 'Muzik';
  Tiles[1].Subtitle := 'Ses Oynatici';
  Tiles[1].TargetExe := '\ResidentFlash\App\Music.exe';
  Tiles[1].X := 248; Tiles[1].Y := 64; Tiles[1].W := 212; Tiles[1].H := 86;

  Tiles[2].Title := 'Video & Resim';
  Tiles[2].Subtitle := 'Medya Galerisi';
  Tiles[2].TargetExe := '\ResidentFlash\App\Video.exe';
  Tiles[2].X := 20; Tiles[2].Y := 164; Tiles[2].W := 212; Tiles[2].H := 86;

  Tiles[3].Title := 'Windows CE';
  Tiles[3].Subtitle := 'Masaustune Cik';
  Tiles[3].TargetExe := '\Windows\explorer.exe';
  Tiles[3].X := 248; Tiles[3].Y := 164; Tiles[3].W := 212; Tiles[3].H := 86;
end;

procedure PaintUI(Wnd: HWND);
var
  PS: PAINTSTRUCT;
  DC: HDC;
  R: TRect;
  BG: HBRUSH;
  I: Integer;
  FillCol: COLORREF;
begin
  DC := BeginPaint(Wnd, PS);
  GetClientRect(Wnd, R);

  BG := CreateSolidBrush(COL_BG_LIGHT);
  FillRect(DC, R, BG);
  DeleteObject(BG);

  // Üst HomePod durum başlığı
  DrawCenteredLabel(DC, 'Navitech QX-B512', 20, 14, 440, 24, 17, True, COL_TEXT_DARK);
  DrawCenteredLabel(DC, 'HomePod Light Launcher', 20, 36, 440, 18, 11, False, COL_TEXT_MUTED);

  // 4 ana kart
  for I := 0 to 3 do
  begin
    if I = ActiveIndex then
      FillCol := $00ECE7E1
    else
      FillCol := COL_CARD_WHITE;

    DrawRoundCard(DC, Tiles[I].X, Tiles[I].Y, Tiles[I].W, Tiles[I].H, 16, FillCol, COL_CARD_BORDER);
    DrawCenteredLabel(DC, Tiles[I].Title, Tiles[I].X, Tiles[I].Y + 18, Tiles[I].W, 24, 15, True, COL_TEXT_DARK);
    DrawCenteredLabel(DC, Tiles[I].Subtitle, Tiles[I].X, Tiles[I].Y + 46, Tiles[I].W, 20, 11, False, COL_TEXT_MUTED);
  end;

  EndPaint(Wnd, PS);
end;

function HitTestTile(PX, PY: Integer): Integer;
var
  I: Integer;
begin
  Result := -1;
  for I := 0 to 3 do
  begin
    if (PX >= Tiles[I].X) and (PX <= Tiles[I].X + Tiles[I].W) and
       (PY >= Tiles[I].Y) and (PY <= Tiles[I].Y + Tiles[I].H) then
    begin
      Result := I;
      Exit;
    end;
  end;
end;

function WindowProc(Wnd: HWND; Msg: UINT; WParam: WPARAM; LParam: LPARAM): LRESULT; stdcall;
var
  PX, PY, Idx: Integer;
begin
  case Msg of
    WM_PAINT:
      begin
        PaintUI(Wnd);
        Result := 0;
      end;
    WM_LBUTTONDOWN:
      begin
        PX := SmallInt(LoWord(LParam));
        PY := SmallInt(HiWord(LParam));
        ActiveIndex := HitTestTile(PX, PY);
        InvalidateRect(Wnd, nil, False);
        Result := 0;
      end;
    WM_LBUTTONUP:
      begin
        PX := SmallInt(LoWord(LParam));
        PY := SmallInt(HiWord(LParam));
        Idx := HitTestTile(PX, PY);
        ActiveIndex := -1;
        InvalidateRect(Wnd, nil, False);
        if Idx >= 0 then
          LaunchTargetApp(Tiles[Idx].TargetExe);
        Result := 0;
      end;
    WM_DESTROY:
      begin
        PostQuitMessage(0);
        Result := 0;
      end;
  else
    Result := DefWindowProcW(Wnd, Msg, WParam, LParam);
  end;
end;

var
  WC: TWndClassW;
  Wnd: HWND;
  Msg: TMsg;
begin
  InitTiles;

  FillChar(WC, SizeOf(WC), 0);
  WC.lpfnWndProc := @WindowProc;
  WC.hInstance := HInstance;
  WC.lpszClassName := 'HomePodWinCEClass';
  RegisterClassW(WC);

  Wnd := CreateWindowExW(0, 'HomePodWinCEClass', 'HomePod Launcher',
    WS_POPUP or WS_VISIBLE, 0, 0, SCREEN_W, SCREEN_H, 0, 0, HInstance, nil);

  ShowWindow(Wnd, SW_SHOW);
  UpdateWindow(Wnd);

  while GetMessageW(Msg, 0, 0, 0) do
  begin
    TranslateMessage(Msg);
    DispatchMessageW(Msg);
  end;
end.
