report 60509 MyReport
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultLayout = RDLC;
    RDLCLayout = '50109.demo.rdl';

    dataset
    {
        dataitem("Sales Invoice Line"; "Sales Invoice Line")
        {
            // DataItemLink = "Document No." = field("No.");
            // DataItemLinkReference = "Sales Invoice Header";
            DataItemTableView = where(Type = filter(<> ''));
            column(Document_No_; "Document No.") { }
            column(sih; sih."No.") { }
            // column(PO_S_No_; "PO S.No.") { }
            column(Description; Description) { }
            //column(Drawing_No____Rev__No_; "Drawing No. / Rev. No.") { }
            column(Item_Reference_No_; "Item Reference No.") { }
            column(No_; "No.") { }
            //  column(Grade; Grade) { }
            column(Quantity; Quantity) { }
            column(Unit_of_Measure_Code; "Unit of Measure Code") { }
            // trigger OnPreDataItem()
            // var
            //     myInt: Integer;
            // begin
            //     "Sales Invoice Line".MarkedOnly()
            // end;
            // column(NetCharge; NetCharge) { }
        }       // column(LineNetChargeAmt; LineNetChargeAmt) { }

    }



    var
        sih: Record "Sales Invoice Header";
        myInt: Integer;
}
