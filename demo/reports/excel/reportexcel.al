report 60546 "AT Bank NEFT Exports"
{
    Caption = 'AT Bank NEFT Export';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    ProcessingOnly = true;

    dataset
    {
        dataitem(BankAccountLedgerEntry; "Bank Account Ledger Entry")
        {
            RequestFilterFields = "Document No.";

            trigger OnPreDataItem()
            begin
                CompanyInfo.Get();
                TempExcelBuffer.DeleteAll();
                RowNo := 1;
            end;

            trigger OnAfterGetRecord()
            begin
                // ============================================================
                // ROW 1 — BLE HEADER LINE
                // ============================================================
                AddCell(RowNo, 1, BankAccountLedgerEntry."Bank Account No.", false);
                AddCell(RowNo, 2, 'Cheque', false);
                AddCell(RowNo, 3, Format(BankAccountLedgerEntry."Posting Date", 0, '<Day,2><Month,2><Year4>'), false);
                AddCell(RowNo, 4, BankAccountLedgerEntry."Document No.", false);
                AddCell(RowNo, 5, Format(Abs(BankAccountLedgerEntry.Amount), 0, '<Integer>'), false);
                AddCell(RowNo, 6, CompanyInfo.Name, false);
                AddCell(RowNo, 7, 'Vendor Payments', false);
                AddCell(RowNo, 8, '1', false);
                RowNo += 1;

                // ============================================================
                // ROW 2 — DETAIL COLUMN HEADER LINE
                // ============================================================
                AddCell(RowNo, 1, 'IFSC CODE', true);
                AddCell(RowNo, 2, 'BENEFICIARY AC NO', true);
                AddCell(RowNo, 3, '10', true);
                AddCell(RowNo, 4, 'AMOUNT', true);
                AddCell(RowNo, 5, 'BENEFICIARY NAME', true);
                AddCell(RowNo, 6, 'ADDRESS', true);
                AddCell(RowNo, 7, '2', true);
                RowNo += 1;

                // ============================================================
                // ROW 3+ — VENDOR LEDGER ENTRIES LOOP
                // ============================================================
                VendorLedgerEntry.Reset();
                VendorLedgerEntry.SetRange("Document No.", BankAccountLedgerEntry."Document No.");
                if VendorLedgerEntry.FindSet() then
                    repeat
                        ClearDetailFields();

                        BeneficiaryName := VendorLedgerEntry."Vendor Name";
                        VendorLedgerEntry.CalcFields("Amount (LCY)");
                        LineAmount := VendorLedgerEntry."Amount (LCY)";

                        if Vendor.Get(VendorLedgerEntry."Vendor No.") then
                            if VendorBankAccount.Get(Vendor."No.", Vendor."Preferred Bank Account Code") then begin
                                IFSCCode := VendorBankAccount."Swift Code";
                                BeneficiaryACNo := VendorBankAccount."Bank Account No.";
                                Address := VendorBankAccount.City;
                            end;

                        AddCell(RowNo, 1, IFSCCode, false);
                        AddCell(RowNo, 2, BeneficiaryACNo, false);
                        AddCell(RowNo, 3, '10', false);
                        AddCell(RowNo, 4, Format(Abs(LineAmount), 0, '<Integer>'), false);
                        AddCell(RowNo, 5, BeneficiaryName, false);
                        AddCell(RowNo, 6, Address, false);
                        AddCell(RowNo, 7, '2', false);
                        RowNo += 1;

                    until VendorLedgerEntry.Next() = 0;

                // ============================================================
                // ROW N+ — DETAILED EMPLOYEE LEDGER ENTRIES LOOP
                // ============================================================
                DetailedEmplLedgerEntry.Reset();
                DetailedEmplLedgerEntry.SetRange("Document No.", BankAccountLedgerEntry."Document No.");
                DetailedEmplLedgerEntry.SetRange("Entry Type", DetailedEmplLedgerEntry."Entry Type"::"Initial Entry");
                if DetailedEmplLedgerEntry.FindSet() then
                    repeat
                        ClearDetailFields();

                        LineAmount := DetailedEmplLedgerEntry."Amount (LCY)";

                        if Employee.Get(DetailedEmplLedgerEntry."Employee No.") then begin
                            IFSCCode := Employee."SWIFT Code";
                            BeneficiaryACNo := Employee."Bank Account No.";
                            BeneficiaryName := Employee."First Name" + ' ' + Employee."Last Name";
                            Address := '';
                        end;

                        AddCell(RowNo, 1, IFSCCode, false);
                        AddCell(RowNo, 2, BeneficiaryACNo, false);
                        AddCell(RowNo, 3, '10', false);
                        AddCell(RowNo, 4, Format(Abs(LineAmount), 0, '<Integer>'), false);
                        AddCell(RowNo, 5, BeneficiaryName, false);
                        AddCell(RowNo, 6, '', false);
                        AddCell(RowNo, 7, '2', false);
                        RowNo += 1;

                    until DetailedEmplLedgerEntry.Next() = 0;
            end;

            trigger OnPostDataItem()
            begin
                CreateExcel();
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Filters)
                {
                    Caption = 'Filters';
                }
            }
        }
    }

    var
        TempExcelBuffer: Record "Excel Buffer" temporary;
        CompanyInfo: Record "Company Information";
        VendorLedgerEntry: Record "Vendor Ledger Entry";
        Vendor: Record Vendor;
        VendorBankAccount: Record "Vendor Bank Account";
        DetailedEmplLedgerEntry: Record "Detailed Employee Ledger Entry";
        Employee: Record Employee;

        RowNo: Integer;
        IFSCCode: Text[20];
        BeneficiaryACNo: Text[30];
        Address: Text[30];
        BeneficiaryName: Text[100];
        LineAmount: Decimal;

    // ============================================================
    // ADD CELL
    // ============================================================
    local procedure AddCell(RowNum: Integer; ColNum: Integer; CellValue: Text; IsBold: Boolean)
    begin
        TempExcelBuffer.Init();
        TempExcelBuffer.Validate("Row No.", RowNum);
        TempExcelBuffer.Validate("Column No.", ColNum);
        TempExcelBuffer."Cell Value as Text" := CopyStr(CellValue, 1, MaxStrLen(TempExcelBuffer."Cell Value as Text"));
        TempExcelBuffer.Bold := IsBold;
        TempExcelBuffer.Insert();
    end;

    // ============================================================
    // CLEAR DETAIL FIELDS
    // ============================================================
    local procedure ClearDetailFields()
    begin
        IFSCCode := '';
        BeneficiaryACNo := '';
        Address := '';
        BeneficiaryName := '';
        LineAmount := 0;
    end;

    // ============================================================
    // CREATE EXCEL
    // ============================================================
    local procedure CreateExcel()
    var
        FileName: Text;
    begin
        FileName := 'NEFT_' +
                    BankAccountLedgerEntry."Document No." + '_' +
                    Format(Today(), 0, '<Day,2><Month,2><Year4>');

        TempExcelBuffer.CreateNewBook(FileName);
        TempExcelBuffer.WriteSheet('NEFT Export', CompanyInfo.Name, UserId());
        TempExcelBuffer.CloseBook();
        TempExcelBuffer.OpenExcel();
    end;
}
// ```

// ---

// ## Excel Output Layout
// ```
// Row 1 → 034109000103197  Cheque  10032026  007108  4991446  Atna Technologies  Vendor Payments  1
// Row 2 → IFSC CODE  BENEFICIARY AC NO  10  AMOUNT  BENEFICIARY NAME  ADDRESS  2   ← Bold
// Row 3 → CUB053165  52146435135  10  50000  KUMAR TRADERS  Coimbatore  2
// Row 4 → CUN013545  4522138464  10  20000  SIVA ENTERPRISES  Salem  2
// Row 5 → ICIC0001234  9876543210  10  15000  Sabarish Kumar    2
// Row 6 → HDFC0005678  1234567890  10  12000  Ravi Employee     2