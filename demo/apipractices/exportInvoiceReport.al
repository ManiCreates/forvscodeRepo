report 60512 "Export Invoice RDLC"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultLayout = RDLC;
    RDLCLayout = 'demo\reports\layouts\50107.ExportInvoice.rdl';

    dataset
    {
        dataitem(InvHdr; "Sales Invoice Header")
        {
            RequestFilterFields = "No.";

            column(CompanyName; CompanyInfo.Name) { }
            column(CompanyAddr1; CompanyInfo.Address) { }
            column(CompanyAddr2; CompanyInfo."Address 2") { }
            column(CompanyCity; CompanyInfo.City) { }
            column(CompanyPostCode; CompanyInfo."Post Code") { }
            column(CompanyCountry; CompanyInfo."Country/Region Code") { }
            // column(CompanyGST; CompanyInfo."GST Registration No.") { }
            column(Companypic; CompanyInfo.Picture) { }
            // column(CompanyPan; CompanyInfo."P.A.N. No.") { }
            column(CompanyCin; CompanyInfo."Registration No.") { }
            column(InvoiceNo; "No.") { }
            column(PostingDate; "Posting Date") { }
            column(ExternalDocNo; "External Document No.") { }
            column(BuyersOrderNo; "Order No.") { }
            column(PaymentTerms; "Payment Terms Code") { }
            column(CurrencyCode; "Currency Code") { }
            column(Document_Date; "Document Date") { }

            column(BillToName; "Bill-to Name") { }
            column(BillToAddress; "Bill-to Address") { }
            column(BillToAddress2; "Bill-to Address 2") { }
            column(BillToCity; "Bill-to City") { }
            column(BillToPostCode; "Bill-to Post Code") { }
            column(BillToState; "Bill-to County") { }
            column(BillToCountry; "Bill-to Country/Region Code") { }
            // column(BillToGST; "Customer GST Reg. No.") { }

            column(ShipToName; "Ship-to Name") { }
            column(ShipToAddr; "Ship-to Address") { }
            column(ShipToAddr2; "Ship-to Address 2") { }
            column(ShipToCity; "Ship-to City") { }
            column(ShipToPostCode; "Ship-to Post Code") { }
            column(ShipToCountry; "Ship-to Country/Region Code") { }
            //parameters
            // column(AT_Pre_Carriage_By; "AT_Pre Carriage By") { }
            // column(AT_Bank_InvHdr; AT_Bank) { }
            // column(AT_PortofDischarge_InvHdr; "AT_Port of Discharge") { }
            // column(AT_PlaceofReceipt_InvHdr; "AT_Place of Receipt") { }
            // column(AT_OtherComments_InvHdr; "AT_Other Comments") { }
            // column(AT_MarksNo_InvHdr; "AT_Marks & No.") { }
            // column(AT_FinalDestination_InvHdr; "AT_Final Destination") { }
            // column(AT_CustomInvoiceNo_InvHdr; "AT_Custom Invoice No.") { }
            // column(AT_CustomInvoiceDate_InvHdr; "AT_Custom Invoice Date") { }
            // column(AT_CurrencyExchangeRate_InvHdr; "AT_Currency Exchange Rate") { }
            // column(AT_ContainerNo_InvHdr; "AT_Container No.") { }
            // column(AT_ConsigneeShortAddress_InvHdr; "AT_Consignee Short Address") { }
            // column(AT_PortofLoading_InvHdr; "AT_Port of Loading") { }
            // column(AT_Remarks_InvHdr; AT_Remarks) { }
            // column(AT_VesselFlightNo_InvHdr; "AT_Vessel/Flight No.") { }
            column(heatNo; LotNo) { }

            column(TotalAmount; TotalAmt) { }
            column(AmountInWords; AmountInWordsTxt) { }
            column(CompanyCountryName; CompanyCountryName) { }
            column(ShipToCountryName; ShipToCountryName) { }
            column(BillToCountryName; BillToCountryName) { }
            column(totalQtn; totalQtn) { }
            column(TotalAmt; TotalAmt) { }


            dataitem(InvLine; "Sales Invoice Line")
            {
                DataItemLink = "Document No." = field("No.");
                DataItemLinkReference = InvHdr;

                column(LineNo; "Line No.") { }
                column(ItemNo; "No.") { }
                column(Description; Description) { }
                column(Quantity; Quantity) { }
                column(UOM; "Unit of Measure") { }
                column(UnitPrice; "Unit Price") { }
                column(LineAmount; "Line Amount") { }
                // column(Grade; Grade) { }
                // column(HSNCode; "HSN/SAC Code") { }

                trigger OnAfterGetRecord()

                var
                    ILE: Record "Item Ledger Entry";
                begin
                    totalQtn += Quantity;
                    TotalAmt += "Line Amount";

                    LotNo := '';
                    //  ILE.SetRange("Document No.", "Document No.");
                    ILE.SetRange("Document Line No.", "Line No.");
                    ILE.SetRange("Item No.", "No.");

                    if ILE.FindFirst() then
                        LotNo := ILE."Lot No."
                end;


            }

            trigger OnPreDataItem()
            begin
                CompanyInfo.Get();
                Clear(CompanyCountryName);
                if (CompanyInfo."Country/Region Code" <> '') and CountryRegion.Get(CompanyInfo."Country/Region Code") then
                    CompanyCountryName := CountryRegion.Name;

                //AmtInWrdsCU.InitTextVariable();
            end;

            trigger OnAfterGetRecord()
            begin
                // CalcTotals();
                Clear(BillToCountryName);
                if ("Bill-to Country/Region Code" <> '') and CountryRegion.Get("Bill-to Country/Region Code") then
                    BillToCountryName := CountryRegion.Name;

                Clear(ShipToCountryName);
                if ("Ship-to Country/Region Code" <> '') and CountryRegion.Get("Ship-to Country/Region Code") then
                    ShipToCountryName := CountryRegion.Name;

                // Clear(NoText);
                // AmtInWrdsCU.FormatNoText(NoText, TotalAmt, "Currency Code");
                // AmountInWordsTxt := DelChr(NoText[1] + ' ' + NoText[2], '<>');
            end;
        }
    }

    var
        CompanyInfo: Record "Company Information";
        totalQtn: Decimal;
        TotalAmt: Decimal;
        AmountInWordsTxt: Text[250];

        CountryRegion: Record "Country/Region";

        BillToCountryName: Text[100];
        ShipToCountryName: Text[100];
        CompanyCountryName: Text[100];

        // AmtInWrdsCU: Codeunit 50102;
        NoText: array[2] of Text[80];
        LotNo: text[200];



}