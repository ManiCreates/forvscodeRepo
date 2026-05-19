// pageextension 60501 "Bank Acc. Ledger Entries Ext" extends "Bank Account Ledger Entries"
// {
//     actions
//     {
//         addafter("&Navigate")
//         {
//             action("NEFT Export")
//             {
//                 ApplicationArea = All;
//                 Caption = 'NEFT Export';
//                 Image = ExportElectronicDocument;
//                 ToolTip = 'Export NEFT payment file for selected entry';

//                 trigger OnAction()
//                 var
//                     BankAccLedgerEntry: Record "Bank Account Ledger Entry";
//                 begin
//                     // Get selected record
//                     CurrPage.SetSelectionFilter(BankAccLedgerEntry);
//                     if BankAccLedgerEntry.FindFirst() then
//                         // Run report with selected Document No. filter
//                         Report.RunModal(Report::"Bank NEFT Export", true, false, BankAccLedgerEntry)
//                     else
//                         Error('Please select a Bank Ledger Entry first.');
//                 end;
//             }
//         }
//     }
// }