// codeunit 60510 SalesPostCreditCheck
// {
//     [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-Post", 'OnBeforePostSalesDoc', '', false, false)]
//     procedure CheckCustomerCreditBeforePost(var SalesHeader: Record "Sales Header"; var IsHandled: Boolean)
//     var
//         CustomerRec: Record Customer;
//         SalesLineRec: Record "Sales Line";
//         TotalOrderAmount: Decimal;
//     begin
//         if CustomerRec.Get(SalesHeader."Sell-to Customer No.") then begin
//             TotalOrderAmount := 0;
//             SalesLineRec.SetRange("Document No.", SalesHeader."No.");
//             if SalesLineRec.FindSet() then
//                 repeat
//                     TotalOrderAmount += SalesLineRec."Line Amount";
//                 until SalesLineRec.Next() = 0;
//         end;

//         if CustomerRec."Balance" + TotalOrderAmount > CustomerRec."Credit Limit (LCY)" then
//             Error('Cannot post. Customer %1 exceeds credit limit! Current Balance: %2, Credit Limit: %3', CustomerRec."No.", CustomerRec."Balance Due (LCY)", CustomerRec."Credit Limit (LCY)");
//     end;
// }
