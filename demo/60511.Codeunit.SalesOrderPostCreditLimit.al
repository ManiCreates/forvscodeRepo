codeunit 60510 SalesPostCreditCheck
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-Post", 'OnBeforeReleaseSalesDoc', '', false, false)]
    procedure CheckCustomerCreditBeforePost(var SalesHeader: Record "Sales Header")
    var
        CustomerRec: Record Customer;
        SalesLineRec: Record "Sales Line";
        TotalOrderAmount: Decimal;
    begin
        if not CustomerRec.Get(SalesHeader."Sell-to Customer No.") then
            exit;

        TotalOrderAmount := 0;
        SalesLineRec.SetRange("Document No.", SalesHeader."No.");

        if SalesLineRec.FindSet() then
            repeat
                TotalOrderAmount += SalesLineRec."Line Amount";
            until SalesLineRec.Next() = 0;


        if TotalOrderAmount > CustomerRec."Credit Limit (LCY)" then begin
            Error(
                'Posting blocked! Customer %1 has exceeded the credit limit.\Customer Balance: %2 \Credit Limit: %3 \Order Amount: %4',
                CustomerRec."No.",
                CustomerRec."Balance (LCY)",
                CustomerRec."Credit Limit (LCY)",
                TotalOrderAmount
            );
        end;
    end;
}
