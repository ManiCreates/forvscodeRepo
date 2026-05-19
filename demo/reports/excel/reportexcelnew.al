report 60548 "AT Bank NEFT new Export"
{
    Caption = 'AT Bank NEFT Export';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    ProcessingOnly = false;
    DefaultRenderingLayout = NEFTExcelLayout;

    dataset
    {
        dataitem(BankAccountLedgerEntry; "Bank Account Ledger Entry")
        {
            RequestFilterFields = "Document No.";

            // ── Header Columns ──────────────────────────────────────
            column(CompanyBankAccountNo; BankAccountLedgerEntry."Bank Account No.") { }
            column(InstrumentTypeHeader; InstrumentTypeHeaderTxt) { }
            column(ChequeDate; BankAccountLedgerEntry."Posting Date") { }
            column(ChequeNo; BankAccountLedgerEntry."Document No.") { }
            column(ChequeAmount; BankAccountLedgerEntry.Amount) { }
            column(CompanyName; CompanyInfo.Name) { }
            column(Narration; NarrationTxt) { }
            column(FixedOne; FixedOneTxt) { }

            // ── Detail Columns ──────────────────────────────────────
            column(IFSCCode; IFSCCode) { }
            column(BeneficiaryACNo; BeneficiaryACNo) { }
            column(InstrumentType; InstrumentTypeTxt) { }
            column(LineAmount; LineAmount) { }
            column(BeneficiaryName; BeneficiaryName) { }
            column(Address; Address) { }

            trigger OnPreDataItem()
            begin
                CompanyInfo.Get();
                InstrumentTypeHeaderTxt := 'CHEQUE';
                NarrationTxt := 'Vendor Payments';
                FixedOneTxt := '1';
                InstrumentTypeTxt := '10';
            end;

            trigger OnAfterGetRecord()
            begin
                // ============================================================
                // VENDOR LEDGER ENTRIES LOOP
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

                    until VendorLedgerEntry.Next() = 0;

                // ============================================================
                // DETAILED EMPLOYEE LEDGER ENTRIES LOOP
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

                    until DetailedEmplLedgerEntry.Next() = 0;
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

    rendering
    {
        layout(NEFTExcelLayout)
        {
            Type = Excel;
            LayoutFile = 'demo\reports\excel\layoutexcel\Rep50149.ATBankNEFTExport.xlsx';
            Caption = 'NEFT Export Excel Layout';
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

        InstrumentTypeHeaderTxt: Text[10];
        InstrumentTypeTxt: Text[10];
        NarrationTxt: Text[50];
        FixedOneTxt: Text[1];

    local procedure ClearDetailFields()
    begin
        IFSCCode := '';
        BeneficiaryACNo := '';
        Address := '';
        BeneficiaryName := '';
        LineAmount := 0;
    end;
}
