{ JLC_CPL.pas : convertit le Pick and Place Altium en CPL JLCPCB avec les offsets de rotation.
  1) Lancer Job1.OutJob (genere Pick Place for <PCB>.csv)
  2) File > Run Script > Browse > JLC_CPL.PrjScr > MakeJlcCpl
  3) Envoyer CPL_JLC.csv a JLCPCB (dossier Project Outputs\Pick Place)
  Le dossier est celui du projet PCB actif (focused project). }

function JlcStripQuotes(S : String) : String;
var k : Integer; C, R : String;
begin
    R := '';
    for k := 1 to Length(S) do
    begin
        C := Copy(S, k, 1);
        if C <> '"' then R := R + C;
    end;
    Result := R;
end;

procedure JlcSplit(S : String; L : TStringList);
var p : Integer;
begin
    L.Clear;
    p := Pos(',', S);
    while p > 0 do
    begin
        L.Add(Copy(S, 1, p - 1));
        S := Copy(S, p + 1, Length(S));
        p := Pos(',', S);
    end;
    L.Add(S);
end;

{ Offsets de rotation JLC en degres (sens anti-horaire). 270 = un quart de tour vers la droite. }
function JlcOffset(D : String) : Integer;
begin
    Result := 0;
    if (D = 'U3') or (D = 'U4') or (D = 'U5') then Result := 270
    else if (D = 'Q1') or (D = 'U2') or (D = 'J5') then Result := 180
    else if Copy(D, 1, 1) = 'R' then Result := 90;
end;

procedure MakeJlcCpl;
var
    Src, Dst, Cols, Found : TStringList;
    i, Rot : Integer;
    Line, Lay, Dir, RotS, SrcFile, Prj : String;
begin
    if GetWorkspace.DM_FocusedProject = nil then
    begin
        ShowMessage('Aucun projet actif');
        Exit;
    end;
    Prj := GetWorkspace.DM_FocusedProject.DM_ProjectFullPath;
    Dir := ExtractFilePath(Prj) + 'Project Outputs for ' + ChangeFileExt(ExtractFileName(Prj), '') + '\Pick Place\';
    Found := TStringList.Create;
    FindFiles(Dir, 'Pick Place for *.csv', faAnyFile, False, Found);
    if Found.Count = 0 then
    begin
        ShowMessage('Aucun fichier Pick Place for *.csv dans ' + Dir + ' - lance d abord Job1.OutJob');
        Found.Free;
        Exit;
    end;
    SrcFile := Found[0];
    Found.Free;
    Src := TStringList.Create; Dst := TStringList.Create; Cols := TStringList.Create;
    Src.LoadFromFile(SrcFile);
    Dst.Add('Designator,Mid X,Mid Y,Layer,Rotation');
    for i := 0 to Src.Count - 1 do
    begin
        Line := Src[i];
        if (Copy(Line, 1, 1) = '"') and (Pos('Designator', Line) = 0) then
        begin
            JlcSplit(JlcStripQuotes(Line), Cols);
            if Cols.Count >= 5 then
            begin
                RotS := Cols[4];
                if Pos('.', RotS) > 0 then RotS := Copy(RotS, 1, Pos('.', RotS) - 1);
                Rot := (StrToIntDef(RotS, 0) + JlcOffset(Cols[0])) mod 360;
                if Cols[3] = 'BottomLayer' then Lay := 'Bottom' else Lay := 'Top';
                Dst.Add(Cols[0] + ',' + Cols[1] + 'mm,' + Cols[2] + 'mm,' + Lay + ',' + IntToStr(Rot));
            end;
        end;
    end;
    Dst.SaveToFile(Dir + 'CPL_JLC.csv');
    ShowMessage('CPL_JLC.csv cree (' + IntToStr(Dst.Count - 1) + ' composants) dans ' + Dir);
    Src.Free; Dst.Free; Cols.Free;
end;
