report 60549 "AT Bank NEFT Export"
{
    Caption = 'AT Bank NEFT Export';
    ProcessingOnly = true;
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;

    dataset
    {
        dataitem(BankAccountLedgerEntry; "Bank Account Ledger Entry")
        {
            RequestFilterFields = "Document No.";

            trigger OnPreDataItem()
            begin
                ExcelBuffer.DeleteAll();
                RowNo := 1;
                CompanyInfo.Get();
                InitColumnHeaders();
            end;

            trigger OnAfterGetRecord()
            begin
                // ============================================================
                // STEP 1 — WRITE HEADER ROW
                // ============================================================
                RowNo += 1;
                WriteHeaderRow(BankAccountLedgerEntry);

                // ============================================================
                // STEP 2 — VENDOR LEDGER ENTRIES LOOP
                // ============================================================
                VendorLedgerEntry.Reset();
                VendorLedgerEntry.SetRange("Document No.", BankAccountLedgerEntry."Document No.");
                if VendorLedgerEntry.FindSet() then
                    repeat
                        ClearDetailFields();

                        BeneficiaryName := VendorLedgerEntry."Vendor Name";
                        VendorLedgerEntry.CalcFields("Amount (LCY)");
                        Amount := VendorLedgerEntry."Amount (LCY)";

                        if Vendor.Get(VendorLedgerEntry."Vendor No.") then
                            if VendorBankAccount.Get(Vendor."No.", Vendor."Preferred Bank Account Code") then begin
                                SwiftCode := VendorBankAccount."Swift Code";
                                AccountNo := VendorBankAccount."Bank Account No.";
                                City := VendorBankAccount.City;
                            end;

                        RowNo += 1;
                        WriteDetailLine();

                    until VendorLedgerEntry.Next() = 0;

                // ============================================================
                // STEP 3 — DETAILED EMPLOYEE LEDGER ENTRIES LOOP
                // ============================================================
                DetailedEmplLedgerEntry.Reset();
                DetailedEmplLedgerEntry.SetRange("Document No.", BankAccountLedgerEntry."Document No.");
                DetailedEmplLedgerEntry.SetRange("Entry Type", DetailedEmplLedgerEntry."Entry Type"::"Initial Entry");
                if DetailedEmplLedgerEntry.FindSet() then
                    repeat
                        ClearDetailFields();

                        //BeneficiaryName := DetailedEmplLedgerEntry."Employee Name";
                        Amount := DetailedEmplLedgerEntry."Amount (LCY)";

                        if Employee.Get(DetailedEmplLedgerEntry."Employee No.") then begin
                            SwiftCode := Employee."SWIFT Code";
                            AccountNo := Employee."Bank Account No.";
                            BeneficiaryName := Employee."First Name" + ' ' + Employee."Last Name";
                            City := '';
                        end;

                        RowNo += 1;
                        WriteDetailLine();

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
        ExcelBuffer: Record "Excel Buffer" temporary;
        CompanyInfo: Record "Company Information";
        VendorLedgerEntry: Record "Vendor Ledger Entry";
        Vendor: Record Vendor;
        VendorBankAccount: Record "Vendor Bank Account";
        DetailedEmplLedgerEntry: Record "Detailed Employee Ledger Entry";
        Employee: Record Employee;

        RowNo: Integer;
        SwiftCode: Text[20];
        AccountNo: Text[30];
        City: Text[30];
        BeneficiaryName: Text[100];
        Amount: Decimal;

    // ============================================================
    // CLEAR DETAIL FIELDS
    // ============================================================
    local procedure ClearDetailFields()
    begin
        SwiftCode := '';
        AccountNo := '';
        City := '';
        BeneficiaryName := '';
        Amount := 0;
    end;

    // ============================================================
    // INIT COLUMN HEADERS — Row 1
    // ============================================================
    local procedure InitColumnHeaders()
    begin
        AddCell(1, 1, 'IFSC CODE', true);
        AddCell(1, 2, 'BENEFICIARY AC NO', true);
        AddCell(1, 3, 'INSTRUMENT TYPE', true);
        AddCell(1, 4, 'AMOUNT', true);
        AddCell(1, 5, 'BENEFICIARY NAME', true);
        AddCell(1, 6, 'ADDRESS', true);
    end;

    // ============================================================
    // WRITE HEADER ROW — BLE + Company Info fields
    // ============================================================
    local procedure WriteHeaderRow(BLE: Record "Bank Account Ledger Entry")
    begin
        AddCell(RowNo, 1, BLE."Bank Account No.", false);   // ACCOUNT NO
        AddCell(RowNo, 2, 'CHEQUE', false);   // INSTRUMENT TYPE - Fixed
        AddCell(RowNo, 3, Format(BLE."Posting Date", 0, '<Day,2><Month,2><Year4>'), false);   // CHEQUE DATE
        AddCell(RowNo, 4, BLE."Document No.", false);   // CHEQUE NO
        AddCell(RowNo, 5, Format(Abs(BLE.Amount), 0, '<Precision,2:2><Standard Format,1>'), false);   // CHQ AMOUNT
        AddCell(RowNo, 6, CompanyInfo.Name, false);   // AC NAME
        AddCell(RowNo, 7, 'Vendor Payments', false);   // NARRATION - Fixed
        AddCell(RowNo, 8, '1', false);   // Fixed Value
    end;

    // ============================================================
    // WRITE DETAIL LINE — Vendor + Employee rows
    // ============================================================
    local procedure WriteDetailLine()
    begin
        AddCell(RowNo, 1, SwiftCode, false);   // IFSC CODE
        AddCell(RowNo, 2, AccountNo, false);   // BENEFICIARY AC NO
        AddCell(RowNo, 3, '10', false);   // INSTRUMENT TYPE - Fixed
        AddCell(RowNo, 4, Format(Abs(Amount), 0, '<Precision,2:2><Standard Format,1>'), false);   // AMOUNT
        AddCell(RowNo, 5, BeneficiaryName, false);   // BENEFICIARY NAME
        AddCell(RowNo, 6, City, false);   // ADDRESS
    end;

    // ============================================================
    // ADD CELL — ExcelBuffer helper
    // ============================================================
    local procedure AddCell(RowNum: Integer; ColNum: Integer; CellValue: Text; IsBold: Boolean)
    begin
        ExcelBuffer.Init();
        ExcelBuffer.Validate("Row No.", RowNum);
        ExcelBuffer.Validate("Column No.", ColNum);
        ExcelBuffer."Cell Value as Text" := CopyStr(CellValue, 1, MaxStrLen(ExcelBuffer."Cell Value as Text"));
        ExcelBuffer.Bold := IsBold;
        ExcelBuffer.Insert();
    end;

    // ============================================================
    // CREATE EXCEL — build and open
    // ============================================================
    local procedure CreateExcel()
    var
        FileName: Text;
    begin
        FileName := 'NEFT_Export_' + Format(Today(), 0, '<Day,2><Month,2><Year4>');
        ExcelBuffer.CreateNewBook(FileName);
        ExcelBuffer.WriteSheet('NEFT Export', CompanyInfo.Name, UserId());
        ExcelBuffer.CloseBook();
        ExcelBuffer.OpenExcel();
    end;
}