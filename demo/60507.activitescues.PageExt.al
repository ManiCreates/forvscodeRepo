pageextension 60507 MyExtension extends "O365 Activities"
{
    layout
    {
        // Add changes to page layout here
        addafter(Payments)
        {
            cuegroup(Purchase)
            {

                field(releasedpurchaseinvoice; Rec.releasedpurchaseinvoice)
                {
                    ApplicationArea = all;
                    DrillDownPageId = "Purchase Order List";
                    trigger OnDrillDown()
                    var
                        RecPurchaseHeader: Record "Purchase Header";
                        RecPurchaseorder: Page "Purchase Order List";
                    begin
                        RecPurchaseHeader.Reset();
                        RecPurchaseHeader.SetRange("Document Type", RecPurchaseHeader."Document Type"::"Order");
                        RecPurchaseorder.SetTableView(RecPurchaseHeader);
                        RecPurchaseorder.Run();
                    end;
                }
            }
        }
    }
    // trigger OnAfterGetRecord()
    // begin
    //     Rec.CalcFields(releasedpurchaseinvoice);
    // end;

    var
        myInt: Integer;

}