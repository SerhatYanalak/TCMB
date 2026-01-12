unit Unit2;

interface

uses
  System.SysUtils,
  System.Types,
  System.UITypes,
  System.Classes,
  System.Variants,
  FMX.Types,
  FMX.Controls,
  FMX.Forms,
  FMX.Graphics,
  FMX.Dialogs,
  FMX.Controls.Presentation,
  FMX.StdCtrls,
  Xml.XMLDoc,
  Xml.XMLIntf,
  FMX.Memo.Types,
  FMX.ScrollBox,
  FMX.Memo,
  System.Net.URLClient,
  System.Net.HttpClient,
  System.Net.HttpClientComponent,
  FMX.ListBox,
  FMX.DateTimeCtrls,
  System.TypInfo;

type
  TForm2 = class(TForm)
    Memo1: TMemo;
    Button2: TButton;
    ComboBox2: TComboBox;
    Label1: TLabel;
    Label2: TLabel;
    DateEdit1: TDateEdit;
    procedure Button2Click(Sender: TObject);
    procedure FormCreate(Sender: TObject);
  private

  public

  end;

var
  Form2: TForm2;

implementation

{$R *.fmx}
uses
  TCMB;

procedure FillCurrencyCombobox(ACombo: TComboBox);
var
  C: TCurrency;
begin
  ACombo.BeginUpdate;
  try
    ACombo.Clear;

    for C := Low(TCurrency) to High(TCurrency) do
      ACombo.Items.Add(GetEnumName(TypeInfo(TCurrency), Ord(C)));

    ACombo.ItemIndex := 0;
  finally
    ACombo.EndUpdate;
  end;
end;

procedure TForm2.Button2Click(Sender: TObject);
begin
  TTCMB.Get(DateEdit1.Date);
  Memo1.Lines.Add('KODU : ' + TTCMB.GetCurrency(TCurrency(ComboBox2.ItemIndex), TAttribute.Code));
  Memo1.Lines.Add('AD 1 : ' + TTCMB.GetCurrency(TCurrency(ComboBox2.ItemIndex), TAttribute.NameTR));
  Memo1.Lines.Add('AD 2 : ' + TTCMB.GetCurrency(TCurrency(ComboBox2.ItemIndex), TAttribute.NameEN));
  Memo1.Lines.Add('BÝRÝM : ' + TTCMB.GetCurrency(TCurrency(ComboBox2.ItemIndex), TAttribute.UnitValue));
  Memo1.Lines.Add('DÖVÝZ ALIÞ : ' + TTCMB.GetCurrency(TCurrency(ComboBox2.ItemIndex), TAttribute.ForexBuy));
  Memo1.Lines.Add('DÖVÝZ SATIÞ : ' + TTCMB.GetCurrency(TCurrency(ComboBox2.ItemIndex), TAttribute.ForexSell));
  Memo1.Lines.Add('EFEKTÝF ALIÞ : ' + TTCMB.GetCurrency(TCurrency(ComboBox2.ItemIndex), TAttribute.BanknoteBuy));
  Memo1.Lines.Add('EFEKTÝF SATIÞ : ' + TTCMB.GetCurrency(TCurrency(ComboBox2.ItemIndex), TAttribute.BanknoteSell));
  Memo1.Lines.Add('-------------------------');
end;

procedure TForm2.FormCreate(Sender: TObject);
begin
  FillCurrencyCombobox(ComboBox2);
end;

end.
