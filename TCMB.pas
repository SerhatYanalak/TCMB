unit TCMB;

interface

uses
  System.SysUtils,
  Xml.XMLDoc,
  Xml.XMLIntf,
  System.Net.URLClient,
  System.Net.HttpClient,
  System.Net.HttpClientComponent,
  System.TypInfo;

type
  TAttributes = record
    Code: string;
    NameTR: string;
    NameEN: string;
    UnitValue: Integer;
    ForexBuy: Double;
    ForexSell: Double;
    BanknoteBuy: Double;
    BanknoteSell: Double;
  end;

type
  TAttribute = (Code, NameTR, NameEN, UnitValue, ForexBuy, ForexSell, BanknoteBuy, BanknoteSell);

type
  TCurrency =
      (USD, AUD, DKK, EUR, GBP, CHF, SEK, CAD, KWD, NOK, SAR, JPY, RON, RUB, CNY, PKR, QAR, KRW, AZN, AED, KZT, XDR);

type
  TTCMB = class
    class procedure Get(FromDate: TDate);

    class function GetCurrency(Currency: TCurrency; Attribute: TAttribute): string;
  private
    class procedure XML(const AXML: string; var List: TArray<TAttributes>);

    class function StrToFloatSafe(const S: string): Double;
    class function GetSource(AURL: string): string;

    class var
      Attributes: TArray<TAttributes>;
  public

  end;

implementation

class procedure TTCMB.Get(FromDate: TDate);
begin
  XML(
      GetSource(
          'https://www.tcmb.gov.tr/kurlar/'
              + FormatDateTime('YYYYMM', FromDate)
              + '/'
              + FormatDateTime('DDMMYYYY', FromDate)
              + '.xml'
      ),
      Attributes
  );
end;

class function TTCMB.GetCurrency(Currency: TCurrency; Attribute: TAttribute): string;
var
  R: TAttributes;
begin
  for R in Attributes do
    if SameText(R.Code, GetEnumName(TypeInfo(TCurrency), Ord(Currency))) then
      case Attribute of
        Code: Exit(R.Code);
        NameTR: Exit(R.NameTR);
        NameEN: Exit(R.NameEN);
        UnitValue: Exit(R.UnitValue.ToString);
        ForexBuy: Exit(FormatFloat('0.0000', R.ForexBuy));
        ForexSell: Exit(FormatFloat('0.0000', R.ForexSell));
        BanknoteBuy: Exit(FormatFloat('0.0000', R.BanknoteBuy));
        BanknoteSell: Exit(FormatFloat('0.0000', R.BanknoteSell));
      end;

  Result := '';

end;

class function TTCMB.GetSource(AURL: string): string;
var
  Http: THTTPClient;
  Resp: IHTTPResponse;
begin
  Result := '';

  Http := THTTPClient.Create;
  try
    Http.ConnectionTimeout := 10000;
    Http.ResponseTimeout := 10000;

    try
      Resp := Http.Get(AURL);
    except
      Exit;
    end;

    if Resp = nil then
      Exit;

    if (Resp.StatusCode < 200) or (Resp.StatusCode >= 300) then
      Exit;

    Result := Resp.ContentAsString(TEncoding.UTF8).Trim;

    if Result = '' then
      Exit;

    if (Length(Result) > 0) and (Ord(Result[1]) = $FEFF) then
      Delete(Result, 1, 1);

    if not Result.StartsWith('<?xml') then
      Result := '';

  finally
    Http.Free;
  end;
end;

class function TTCMB.StrToFloatSafe(const S: string): Double;
var
  FS: TFormatSettings;
begin
  FS := TFormatSettings.Invariant;
  Result := StrToFloatDef(S, 0, FS);
end;

class procedure TTCMB.XML(const AXML: string; var List: TArray<TAttributes>);
var
  Doc: IXMLDocument;
  Root, CurNode: IXMLNode;
  I: Integer;
  Item: TAttributes;
begin
  if AXML = '' then
    exit;
  Doc := TXMLDocument.Create(nil);
  Doc.LoadFromXML(AXML);
  Doc.Active := True;

  Root := Doc.DocumentElement;

  SetLength(List, Root.ChildNodes.Count);

  for I := 0 to Root.ChildNodes.Count - 1 do begin
    CurNode := Root.ChildNodes[I];

    Item.Code := CurNode.Attributes['CurrencyCode'];
    Item.UnitValue := CurNode.ChildNodes['Unit'].NodeValue;
    Item.NameTR := CurNode.ChildNodes['Isim'].Text;
    Item.NameEN := CurNode.ChildNodes['CurrencyName'].Text;
    Item.ForexBuy := StrToFloatSafe(CurNode.ChildNodes['ForexBuying'].Text);
    Item.ForexSell := StrToFloatSafe(CurNode.ChildNodes['ForexSelling'].Text);
    Item.BanknoteBuy := StrToFloatSafe(CurNode.ChildNodes['BanknoteBuying'].Text);
    Item.BanknoteSell := StrToFloatSafe(CurNode.ChildNodes['BanknoteSelling'].Text);

    List[I] := Item;
  end;
end;

end.
