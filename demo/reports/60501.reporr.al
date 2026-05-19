report 60501 "Test Watermark Report"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;

    DefaultLayout = RDLC;
    RDLCLayout = 'demo\reports\layouts\report01.rdl';
    dataset
    {
        dataitem(PurchaseHeader; "Purchase Header")
        {

            column(No_; "No.") { }
            column(Status; Status) { }
            column(FromDate; FromDate) { }
            column(ToDate; ToDate) { }

            dataitem("Purchase Line"; "Purchase Line")
            {
                DataItemLink = "Document No." = field("No.");
                //  DataItemLinkReference = PurchaseHeader;
                column(LineNo_; "No.") { }
                column(Line_No_; "Line No.") { }
            }
            // trigger OnPreDataItem()
            // begin
            //     SetRange("Posting Date", FromDate, ToDate);
            // end;

        }
    }

    requestpage
    {
        SaveValues = true;
        layout
        {
            area(content)
            {
                ;/* group("Date Filter")
                {
                    field(FromDate; FromDate)
                    {
                        ApplicationArea = All;
                    }
                    field(ToDate; ToDate)
                    {
                        ApplicationArea = All;
                    }
             }*/
            }
        }
    }
    var
        FromDate: Date;
        ToDate: Date;
}
