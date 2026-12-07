unit Unit1;

{$mode objfpc}{$H+}

interface


uses
    Classes, SysUtils, FileUtil, Windows, Forms, Controls, StdCtrls,
    LCLIntf, Graphics, Menus, Dialogs, ExtCtrls, Buttons, IniFiles;

type
  TFileLabelType = (fltFolder, fltExecutable, fltOther, fltText, fltUser);

  TCustomFileLabel = class(TStaticText)
  public
    FileType: TFileLabelType;
  end;

  { TForm1 }

  TForm1 = class(TForm)
    MenuItem1: TMenuItem;
    SaveButton: TButton;
    CloseButton: TButton;
    Separator2: TMenuItem;
    TrayPopupExitItem: TMenuItem;
    Separator1: TMenuItem;
    TrayPopupRestoreItem: TMenuItem;
    MenuItemDelete: TMenuItem;
    MenuItemRename: TMenuItem;
    MenuItemEditPath: TMenuItem;
    Panel1: TPanel;
    PopupMenu1: TPopupMenu;
    FormPopupMenu: TPopupMenu;
    MenuItemAddTextLabel: TMenuItem;
    MenuItemAddUserLabel: TMenuItem;
    TrayPopupMenu: TPopupMenu;
    TrayIcon: TTrayIcon;
    procedure BitBtn1Click(Sender: TObject);
    procedure Button1Click(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);


    procedure FormDropFiles(Sender: TObject; const FileNames: array of String);
    procedure FormWindowStateChange(Sender: TObject);
    procedure MenuItem1Click(Sender: TObject);
    procedure Panel1Click(Sender: TObject);
    procedure SaveButtonClick(Sender: TObject);
    procedure TrayPopupExitItemClick(Sender: TObject);
    procedure MenuItemDeleteClick(Sender: TObject);
    procedure MenuItemRenameClick(Sender: TObject);
    procedure MenuItemEditPathClick(Sender: TObject);
    procedure MenuItemAddTextLabelClick(Sender: TObject);
    procedure MenuItemAddUserLabelClick(Sender: TObject);
    procedure LabelClick(Sender: TObject);
    procedure FormMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure PopupMenu1Popup(Sender: TObject);
    procedure SpeedButton1Click(Sender: TObject);
    procedure TrayIconClick(Sender: TObject);
    procedure TrayPopupRestoreItemClick(Sender: TObject);

  private

    DraggingLabel: TCustomFileLabel;
    LabelDragged: Boolean;
    OffsetX, OffsetY: Integer;
    ClickedX, ClickedY: Integer;
    procedure MinimizeToTray;
    procedure RestoreFromTray;
    procedure SaveLabelsToFile;
    procedure LoadLabelsFromFile;
    procedure SaveFormSettings;
    procedure LoadFormSettings;
    procedure LabelMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure LabelMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure LabelMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    function CreateFileLabel(const FilePath, LabelCaption: String; X, Y: Integer; LabelType: TFileLabelType): TCustomFileLabel;
  public
    LabelsCount: Integer;
  end;

var
  Form1: TForm1;
  const SaveFileName = 'labels.dat';
        FormSettingsFile = 'form.ini';

implementation

{$R *.lfm}

function TForm1.CreateFileLabel(const FilePath, LabelCaption: String; X, Y: Integer; LabelType: TFileLabelType): TCustomFileLabel;
var
  NewLabel: TCustomFileLabel;
begin
  NewLabel := TCustomFileLabel.Create(Self);
  NewLabel.Parent := Self;
  NewLabel.Caption := LabelCaption;
  NewLabel.Left := X;
  NewLabel.Top := Y;
  NewLabel.Cursor := crHandPoint;
  NewLabel.Hint := FilePath;
  NewLabel.ShowHint := True;
  NewLabel.OnClick := @LabelClick;
  NewLabel.OnMouseDown := @LabelMouseDown;
  NewLabel.OnMouseMove := @LabelMouseMove;
  NewLabel.OnMouseUp := @LabelMouseUp;
  NewLabel.PopupMenu := PopupMenu1;
  NewLabel.FileType := LabelType;
  NewLabel.Font.Name:='Liberation Mono';
  NewLabel.Font.Size := 10;
  NewLabel.AutoSize:=True;






  case LabelType of
    fltFolder: begin
      NewLabel.Font.Size := 12;
      //NewLabel.BorderSpacing.InnerBorder:=1;
      NewLabel.BorderStyle:=sbsSingle;
      //NewLabel.Flat:=False;
    end;
    fltExecutable: begin
      //NewLabel.Flat:=False;
      NewLabel.Font.Style := [fsBold];
      NewLabel.BorderStyle:=sbsSunken;
    end;
    fltOther: begin
      NewLabel.Font.Color := clBlue;
      NewLabel.Font.Style := [fsUnderline];
    end;
    fltText: begin
      NewLabel.Font.Color := clBlack;
      NewLabel.Font.Style := [];
      NewLabel.Cursor := crDefault;
      NewLabel.ShowHint := False;

    end;
    fltUser: begin
      NewLabel.Font.Color := clGreen;
      NewLabel.Font.Style := [fsItalic];
      NewLabel.BorderStyle:=sbsSunken;
    end;
  end;

  Result := NewLabel;
end;

procedure TForm1.MenuItemDeleteClick(Sender: TObject);
begin
  if (PopupMenu1.PopupComponent is TCustomFileLabel) then
    PopupMenu1.PopupComponent.Free;
end;

procedure TForm1.MenuItemRenameClick(Sender: TObject);
var
  NewCaption: String;
begin
  if (PopupMenu1.PopupComponent is TCustomFileLabel) then
  begin
    NewCaption := InputBox('Переименование', 'Введите новое имя:', TCustomFileLabel(PopupMenu1.PopupComponent).Caption);
    if NewCaption <> '' then
      TCustomFileLabel(PopupMenu1.PopupComponent).Caption := NewCaption;
  end;
end;

procedure TForm1.MenuItemEditPathClick(Sender: TObject);
var
  NewPath: String;
begin
  if (PopupMenu1.PopupComponent is TCustomFileLabel) then
  begin
    NewPath := InputBox('Редактирование пути', 'Введите новый путь:', TCustomFileLabel(PopupMenu1.PopupComponent).Hint);
    TCustomFileLabel(PopupMenu1.PopupComponent).Hint := NewPath;
  end;
end;

procedure TForm1.MenuItemAddTextLabelClick(Sender: TObject);
begin
  CreateFileLabel('', 'Новая текстовая метка', ClickedX, ClickedY, fltText);
end;

procedure TForm1.MenuItemAddUserLabelClick(Sender: TObject);
var
  LabelCaption, LabelPath: String;
begin
  LabelCaption := InputBox('Добавление метки', 'Введите заголовок:', '');
  LabelPath := InputBox('Добавление метки', 'Введите путь:', '');
  if LabelCaption <> '' then
    CreateFileLabel(LabelPath, LabelCaption, ClickedX, ClickedY, fltUser);
end;

procedure TForm1.FormMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  ClickedX := X;
  ClickedY := Y;
  if Button = mbRight then
  begin

    FormPopupMenu.PopUp;
  end;
end;

procedure TForm1.PopupMenu1Popup(Sender: TObject);
begin
  if (PopupMenu1.PopupComponent is TCustomFileLabel) then begin
    if TCustomFileLabel(PopupMenu1.PopupComponent).FileType=fltText then
      MenuItemEditPath.Enabled:=False
    else
      MenuItemEditPath.Enabled:=True;
  end;
end;

procedure TForm1.SpeedButton1Click(Sender: TObject);
begin

end;

procedure TForm1.TrayIconClick(Sender: TObject);
begin
  RestoreFromTray;
end;

procedure TForm1.TrayPopupRestoreItemClick(Sender: TObject);
begin
   RestoreFromTray;
end;





procedure TForm1.SaveFormSettings;
var
  Ini: TIniFile;
begin
  Ini := TIniFile.Create(FormSettingsFile);
  try
    Ini.WriteInteger('Form', 'Left', Left);
    Ini.WriteInteger('Form', 'Top', Top);
    Ini.WriteInteger('Form', 'Width', Width);
    Ini.WriteInteger('Form', 'Height', Height);
  finally
    Ini.Free;
  end;
end;

procedure TForm1.LoadFormSettings;
var
  Ini: TIniFile;
begin
  Ini := TIniFile.Create(FormSettingsFile);
  try
    Left := Ini.ReadInteger('Form', 'Left', Left);
    Top := Ini.ReadInteger('Form', 'Top', Top);
    Width := Ini.ReadInteger('Form', 'Width', Width);
    Height := Ini.ReadInteger('Form', 'Height', Height);
  finally
    Ini.Free;
  end;
end;

procedure TForm1.FormDropFiles(Sender: TObject; const FileNames: array of String);
const
    ExecutableExtensions = '.exe;.bat;.cmd;.com;.msi;.vbs;.ps1'; // Список расширений
var
    FilePath, Ext: string;
    FileType: TFileLabelType;
    Point: TPoint;
begin
    if Length(FileNames) = 0 then Exit;

    FilePath := FileNames[0];
    Ext := LowerCase(ExtractFileExt(FilePath)); // Получаем расширение в нижнем регистре

    // Определяем тип файла
    if DirectoryExists(FilePath) then
      FileType := fltFolder
    else if Pos(Ext + ';', ExecutableExtensions + ';') > 0 then
      FileType := fltExecutable
    else
      FileType := fltOther; // Обычные файлы (документы, изображения и т.д.)
      // Получаем текущую позицию курсора и преобразуем в координаты формы
    GetCursorPos(Point);
    Point := ScreenToClient(Point);
    ClickedX := Point.X;
    ClickedY := Point.Y;

    // Создаем метку
    CreateFileLabel(FilePath, ExtractFileName(FilePath), ClickedX, ClickedY, FileType);
end;

procedure TForm1.FormWindowStateChange(Sender: TObject);
begin
    if WindowState = wsMinimized then
    MinimizeToTray;
end;

procedure TForm1.MenuItem1Click(Sender: TObject);
begin
  ShowMessage('Your Computer - панель для быстрого доступа к избранным папкам и приложениям. Перенесите объекты на панель или создайте ярлыки вручную. ' +
  'Удаление и редактирование ярлыков через контекстное меню. При закрытии сворачивается в трей, чтобы принудительно закрыть, нажмите '+
  '"Выйти из приложения" на панели или в контекстном меню.');
end;

procedure TForm1.Panel1Click(Sender: TObject);
begin

end;

procedure TForm1.SaveButtonClick(Sender: TObject);
begin
  SaveLabelsToFile;
  SaveFormSettings;
  ShowMessage('Ok');
  ActiveControl :=nil;
end;

procedure TForm1.TrayPopupExitItemClick(Sender: TObject);
begin
    Application.Terminate;
end;



procedure TForm1.LabelClick(Sender: TObject);
begin
  if (Sender is TCustomFileLabel) and (not LabelDragged) then
    if (TCustomFileLabel(Sender).FileType<>fltText) then
     OpenDocument(TCustomFileLabel(Sender).Hint);
end;

procedure TForm1.FormCreate(Sender: TObject);
begin
  LoadLabelsFromFile;
  OnDropFiles := @FormDropFiles;
  LabelsCount:=0;
  OnMouseDown := @FormMouseDown;
  LoadFormSettings;
end;

procedure TForm1.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
  SaveLabelsToFile;
  SaveFormSettings;
  CanClose := False;
  MinimizeToTray;
end;

procedure TForm1.BitBtn1Click(Sender: TObject);
begin

  Application.Terminate;
end;

procedure TForm1.Button1Click(Sender: TObject);
begin
  ShowMessage('Привет! Это всплывающее окно.');
end;

procedure TForm1.FormDestroy(Sender: TObject);
begin

end;





procedure TForm1.SaveLabelsToFile;
var
  LabelFile: TextFile;
  i: Integer;
begin
  AssignFile(LabelFile, SaveFileName);
  Rewrite(LabelFile);
  for i := 0 to ControlCount - 1 do
  begin
    if Controls[i] is TCustomFileLabel then
      Writeln(LabelFile, TCustomFileLabel(Controls[i]).Hint, '|', TCustomFileLabel(Controls[i]).Caption, '|', TCustomFileLabel(Controls[i]).Left, '|', TCustomFileLabel(Controls[i]).Top, '|', Integer(TCustomFileLabel(Controls[i]).FileType));
  end;
  CloseFile(LabelFile);
end;

procedure TForm1.LoadLabelsFromFile;
var
  LabelFile: TextFile;
  Line, FilePath, LabelCaption: String;
  X, Y, FileTypeInt: Integer;
begin
  if not FileExists(SaveFileName) then Exit;
  AssignFile(LabelFile, SaveFileName);
  Reset(LabelFile);
  while not EOF(LabelFile) do
  begin
    Readln(LabelFile, Line);
    FilePath := Copy(Line, 1, Pos('|', Line) - 1);
    Delete(Line, 1, Pos('|', Line));
    LabelCaption := Copy(Line, 1, Pos('|', Line) - 1);
    Delete(Line, 1, Pos('|', Line));
    X := StrToInt(Copy(Line, 1, Pos('|', Line) - 1));
    Delete(Line, 1, Pos('|', Line));
    Y := StrToInt(Copy(Line, 1, Pos('|', Line) - 1));
    Delete(Line, 1, Pos('|', Line));
    FileTypeInt := StrToInt(Line);
    CreateFileLabel(FilePath, LabelCaption, X, Y, TFileLabelType(FileTypeInt) );
  end;
  CloseFile(LabelFile);
end;

procedure TForm1.LabelMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Sender is TCustomFileLabel then
  begin
    DraggingLabel := TCustomFileLabel(Sender);
    OffsetX := X;
    OffsetY := Y;
    LabelDragged := False;
  end;
end;

procedure TForm1.LabelMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  if (DraggingLabel <> nil) and (ssLeft in Shift) then
  begin
    DraggingLabel.Left := DraggingLabel.Left + X - OffsetX;
    DraggingLabel.Top := DraggingLabel.Top + Y - OffsetY;
    LabelDragged := True;
  end;
end;

procedure TForm1.LabelMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  DraggingLabel := nil;
end;

procedure TForm1.MinimizeToTray;
begin
  Hide;
  TrayIcon.Visible := True;
end;

procedure TForm1.RestoreFromTray;
begin
  Show;
  WindowState := wsNormal;
  TrayIcon.Visible := False;
  BringToFront;
end;



end.

