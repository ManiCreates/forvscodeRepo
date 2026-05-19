report 60547 "AT Bank NEFT  new 2Export"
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
                OutputText := '';
            end;

            trigger OnAfterGetRecord()
            begin
                // ============================================================
                // LINE 1 — BLE HEADER LINE
                // ============================================================
                OutputText += BankAccountLedgerEntry."Bank Account No." + '~' +
                              'Cheque' + '~' +
                              Format(BankAccountLedgerEntry."Posting Date", 0, '<Day,2><Month,2><Year4>') + '~' +
                              BankAccountLedgerEntry."Document No." + '~' +
                              Format(Abs(BankAccountLedgerEntry.Amount), 0, '<Integer>') + '~' +
                              CompanyInfo.Name + '~' +
                              'Vendor Payments' + '~' +
                              '1' + '~' + NewLine();

                // ============================================================
                // LINE 2 — DETAIL COLUMN HEADER LINE
                // ============================================================
                OutputText += 'IFSC CODE' + '~' +
                              'BENEFICIARY AC NO' + '~' +
                              '10' + '~' +
                              'AMOUNT' + '~' +
                              'BENEFICIARY NAME' + '~' +
                              'ADDRESS' + '~' +
                              '2' + '~' + NewLine();

                // ============================================================
                // LINE 3+ — VENDOR LEDGER ENTRIES LOOP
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

                        OutputText += IFSCCode + '~' +
                                      BeneficiaryACNo + '~' +
                                      '10' + '~' +
                                      Format(Abs(LineAmount), 0, '<Integer>') + '~' +
                                      BeneficiaryName + '~' +
                                      Address + '~' +
                                      '2' + '~' + NewLine();

                    until VendorLedgerEntry.Next() = 0;

                // ============================================================
                // LINE N+ — DETAILED EMPLOYEE LEDGER ENTRIES LOOP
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

                        OutputText += IFSCCode + '~' +
                                      BeneficiaryACNo + '~' +
                                      '10' + '~' +
                                      Format(Abs(LineAmount), 0, '<Integer>') + '~' +
                                      BeneficiaryName + '~' +
                                      Address + '~' +
                                      '2' + '~' + NewLine();

                    until DetailedEmplLedgerEntry.Next() = 0;
            end;

            trigger OnPostDataItem()
            begin
                DownloadFile();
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
        CompanyInfo: Record "Company Information";
        VendorLedgerEntry: Record "Vendor Ledger Entry";
        Vendor: Record Vendor;
        VendorBankAccount: Record "Vendor Bank Account";
        DetailedEmplLedgerEntry: Record "Detailed Employee Ledger Entry";
        Employee: Record Employee;

        IFSCCode: Text[20];
        BeneficiaryACNo: Text[30];
        Address: Text[30];
        BeneficiaryName: Text[100];
        LineAmount: Decimal;
        OutputText: Text;

    // ============================================================
    // NEW LINE
    // ============================================================
    local procedure NewLine(): Text
    begin
        exit(NewLine());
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
    // DOWNLOAD FILE
    // ============================================================
    local procedure DownloadFile()
    var
        TempBlob: Codeunit "Temp Blob";
        OutStream: OutStream;
        InStream: InStream;
        FileName: Text;
    begin
        FileName := 'NEFT_' +
                    BankAccountLedgerEntry."Document No." + '_' +
                    Format(Today(), 0, '<Day,2><Month,2><Year4>') + '.txt';

        TempBlob.CreateOutStream(OutStream, TextEncoding::UTF8);
        OutStream.WriteText(OutputText);

        TempBlob.CreateInStream(InStream);
        DownloadFromStream(InStream, 'Download NEFT File', '', 'Text Files|*.txt', FileName);
    end;
}
