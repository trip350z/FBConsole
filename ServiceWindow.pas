unit ServiceWindow;
{$mode objfpc}{$H+}{$codepage utf8}
interface
uses Classes,SysUtils,Forms,Controls,StdCtrls,ExtCtrls,FirebirdServices;
type
  TProgressForm = class(TForm)
  published
    CloseButton: TButton;
    Memo: TMemo;
    procedure CheckClose(Sender:TObject;var CanClose:Boolean);
  private
    FUIReady:Boolean;

  public
    Done:Boolean;

    Worker:TThread;
    procedure Finished(Sender:TObject);

  end;

procedure ShowService(AOwner:TComponent;const Title,ServiceName,UserName,Password,Role,DatabasePath:string;
  BackupFiles:TStrings;const Options:TServiceOptions;Operation:TServiceOperation);
implementation

{$R *.lfm}
uses AppTheme;
type
  TServiceWorker=class(TThread)
  private
    FLine:string;
    procedure Deliver;
    procedure Collect(const Line:string);
  protected
    procedure Execute;override;
  public
    ServiceName,UserName,Password,Role,DatabasePath,ErrorMessage:string;
    BackupFiles:TStringList;
    Options:TServiceOptions;
    Operation:TServiceOperation;
    Lines:TMemo;
  end;

procedure TServiceWorker.Deliver;
begin Lines.Lines.Add(FLine);end;
procedure TServiceWorker.Collect(const Line:string);
begin FLine:=Line;Synchronize(@Deliver);end;
procedure TServiceWorker.Execute;
begin
  try RunService(ServiceName,UserName,Password,Role,DatabasePath,BackupFiles,Options,Operation,@Collect);
  except on E:Exception do ErrorMessage:=E.Message;end;
  Password:='';
end;
procedure TProgressForm.Finished(Sender:TObject);
begin
  Done:=True;CloseButton.Enabled:=True;
  if TServiceWorker(Worker).ErrorMessage='' then Memo.Lines.Add('完了しました。')
  else Memo.Lines.Add(UTF8Encode('失敗: ')+TServiceWorker(Worker).ErrorMessage);
end;
procedure TProgressForm.CheckClose(Sender:TObject;var CanClose:Boolean);
begin
  if not FUIReady then Exit; CanClose:=Done;end;
procedure ShowService(AOwner:TComponent;const Title,ServiceName,UserName,Password,Role,DatabasePath:string;
  BackupFiles:TStrings;const Options:TServiceOptions;Operation:TServiceOperation);
var D:TProgressForm;Memo:TMemo;Worker:TServiceWorker;
begin
  D:=TProgressForm.Create(AOwner);Worker:=TServiceWorker.Create(True);Worker.BackupFiles:=TStringList.Create;
  try
    D.Caption:=Title;D.FUIReady:=True;Memo:=D.Memo;
    Memo.Lines.Add('サーバーで実行中です。完了までお待ちください。');
    Worker.ServiceName:=ServiceName;Worker.UserName:=UserName;Worker.Password:=Password;Worker.Role:=Role;
    Worker.DatabasePath:=DatabasePath;Worker.BackupFiles.Assign(BackupFiles);Worker.Options:=Options;Worker.Operation:=Operation;
    Worker.Lines:=Memo;Worker.OnTerminate:=@D.Finished;D.Worker:=Worker;
    ApplyModernTheme(D);
    Worker.Start;D.ShowModal;Worker.WaitFor;
  finally Worker.BackupFiles.Free;Worker.Free;D.Free;end;
end;
end.
