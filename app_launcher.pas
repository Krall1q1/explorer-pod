unit app_launcher;

{$mode objfpc}{$H+}

interface

uses
  Windows, SysUtils;

function LaunchTargetApp(const ExePath: WideString): Boolean;

implementation

function LaunchTargetApp(const ExePath: WideString): Boolean;
var
  SI: TStartupInfoW;
  PI: TProcessInformation;
begin
  Result := False;
  if not FileExists(ExePath) then Exit;

  FillChar(SI, SizeOf(SI), 0);
  SI.cb := SizeOf(SI);
  FillChar(PI, SizeOf(PI), 0);

  if CreateProcessW(PWideChar(ExePath), nil, nil, nil, False, 0, nil, nil, SI, PI) then
  begin
    CloseHandle(PI.hThread);
    CloseHandle(PI.hProcess);
    Result := True;
  end;
end;

end.
