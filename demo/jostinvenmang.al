report 60520 "ECN Variant Bin Stock"
{
    Caption = 'ECN Variant Bin Stock';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultLayout = RDLC;
    RDLCLayout = 'ECNVariantBinStock.rdl';

    dataset
    {
        dataitem("Bin Content"; "Bin Content")
        {
            DataItemTableView = sorting("Location Code", "Item No.", "Variant Code", "Bin Code");
            RequestFilterFields = "Location Code", "Item No.", "Variant Code", "Bin Code";

            column(ItemNo; "Item No.") { Caption = 'Item No.'; }
            column(ItemDescription; ItemDescription) { Caption = 'Item Description'; }
            column(RevisionCode; "Variant Code") { Caption = 'Revision (Variant)'; }
            column(LocationCode; "Location Code") { Caption = 'Location'; }
            column(BinCode; "Bin Code") { Caption = 'Bin'; }
            column(QtyBase; "Quantity (Base)") { Caption = 'Quantity (Base)'; DecimalPlaces = 0 : 5; }

            trigger OnPreDataItem()
            begin
                if not ShowZeroQtyBins then
                    SetFilter("Quantity (Base)", '<>%1', 0);
            end;

            trigger OnAfterGetRecord()
            var
                ItemRec: Record Item;
            begin
                CalcFields("Quantity (Base)");
                if (not ShowZeroQtyBins) and ("Quantity (Base)" = 0) then
                    CurrReport.Skip;

                Clear(ItemDescription);
                if ItemRec.Get("Item No.") then
                    ItemDescription := ItemRec.Description;
            end;
        }
    }

    requestpage
    {
        Caption = 'ECN Variant Bin Stock';
        layout
        {
            area(Content)
            {
                group(Options)
                {
                    Caption = 'Options';
                    field(ShowZeroQtyBins; ShowZeroQtyBins)
                    {
                        ApplicationArea = All;
                        Caption = 'Show Zero-Qty Bins';
                        ToolTip = 'If enabled, includes bins with zero quantity. When off, only bins with available stock are shown.';
                    }
                }
            }
        }
    }

    labels
    {
        ReportTitleLbl = 'Item/Revision vs. Bin Stock Matrix';
    }

    var
        ShowZeroQtyBins: Boolean;
        ItemDescription: Text[100];
}
