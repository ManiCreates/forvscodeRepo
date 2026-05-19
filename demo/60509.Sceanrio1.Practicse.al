pageextension 60509 SalesOrderExt extends "Sales Order"
{
    layout
    {
        // No layout changes needed for this logic
    }

    trigger OnAfterGetRecord()
    var
        CustomerRec: Record Customer;

    begin
        // CustomerRec.Reset();
        // CustomerRec.SetFilter("No.",rec."Sell-to Customer No.");
        // Get the selected customer record
        if CustomerRec.Get(rec."Sell-to Customer No.") then begin
            // Check credit limit
            if CustomerRec."Balance" + RecSalesLine."Line Amount" > CustomerRec."Credit Limit (LCY)" then
                Error('Customer credit limit exceeded! Current Balance: %1, Credit Limit: %2',
                      CustomerRec."Balance", CustomerRec."Credit Limit (LCY)");
        end;
    end;

    var
        RecSalesLine: Record "Sales Line";
}
