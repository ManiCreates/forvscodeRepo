report 60502 "Test1 Watermark Report"
{
    UsageCategory = ReportsAndAnalysis; //ReportsAndAnalysis;
    ApplicationArea = all;
    // EnableHyperlinks = true;
    DefaultLayout = RDLC;
    RDLCLayout = './TestWatermark02.rdl';
    dataset
    {
        dataitem(PurchaseHeader; "Purchase Header")
        {
            column(No_; "No.") { }
            column(Status; Status) { }
            column(CurrencySymbol; CurrencySymbol) { }

            // ================= HEADER COMMENTS =================
            dataitem(PurchaseCommentLine; "Purch. Comment Line")
            {
                DataItemLink = "Document Type" = FIELD("Document Type"), "No." = FIELD("No.");

                DataItemTableView = SORTING("Document Type", "No.", "Line No.") WHERE("Document Type" = CONST(Order));

                column(Comment_LineNo; "Line No.")
                {
                }

                column(Comment_Text; Comment)
                {
                }
            }
            // ================= PURCHASE LINES =================
            dataitem(PurchaseLine; "Purchase Line")
            {
                DataItemLink = "Document Type" = FIELD("Document Type"), "Document No." = FIELD("No.");

                column(LineNo; "Line No.") { }
                column(ItemNo; "No.") { }
                column(Description; Description) { }

                // ============ LINE COMMENTS =================
                dataitem(LineComment; "Purch. Comment Line")
                {
                    DataItemLink =
                    "Document Type" = FIELD("Document Type"),
                    "No." = FIELD("Document No."),
                    "Line No." = FIELD("Line No.");

                    DataItemTableView =
                    WHERE("Document Type" = CONST(Order));

                    column(LineCommentText; Comment) { }
                }
                trigger OnAfterGetRecord()
                var
                begin
                    Clear(CurrencySymbol);
                    if "Currency Code" <> '' then begin
                        if CurrencyRec.Get("Currency Code") then
                            CurrencySymbol := CurrencyRec.Symbol;
                    end

                end;
            }
        }
    }

    var
        CurrencyRec: Record Currency;
        GLSetup: Record "General Ledger Setup";
        CurrencySymbol: Text[10];

}


