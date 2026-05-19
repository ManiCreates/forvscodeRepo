report 60508 "Complex Analysis Report"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    Caption = 'Complex Analysis Report';
    DefaultLayout = RDLC; // or Word
    RDLCLayout = 'src/report/layouts/ComplexAnalysis.rdlc';
    WordLayout = 'src/report/layouts/ComplexAnalysis.docx';
    dataset
    {
        dataitem("Item Ledger Entry"; "Item Ledger Entry")
        {
            // Typical filters exposed in RequestPage
            RequestFilterFields = "Posting Date", "Item No.", "Location Code";

            // Example columns you’ll use in layout
            column(ItemNo; "Item Ledger Entry"."Item No.") { }
            column(PostingDate; "Item Ledger Entry"."Posting Date") { }
            column(LocationCode; "Item Ledger Entry"."Location Code") { }
            column(DocumentNo; "Item Ledger Entry"."Document No.") { }
            column(Quantity; "Item Ledger Entry".Quantity) { }
            column(BaseQty; "Item Ledger Entry".Quantity) { }
            column(ValueLCY; ValueLCY) { }
            column(ValueFCY; ValueFCY) { }
            column(DimName1; DimName1) { }
            column(DimName2; DimName2) { }
            column(SubcontractCostLCY; SubcontractCostLCY) { }
            column(GSTAmount; GSTAmount) { }
            column(PeriodBucket; PeriodBucket) { }

            trigger OnPreDataItem()
            begin
                // Set additional filters for performance
                SetRange("Posting Date", StartDate, EndDate);
            end;

            trigger OnAfterGetRecord()
            var
                ValueEntry: Record "Value Entry";
                DimMgt: Codeunit DimensionManagement;
            begin
                // Compute flowfields / sums
                CalcFields("Cost Amount (Actual)", "Cost Amount (Expected)");

                // Value in LCY (example)
                ValueLCY := "Item Ledger Entry"."Cost Amount (Actual)";

                // Value in FCY (example: using currency factor on posting date)
                ValueFCY := ConvertToFCY(ValueLCY, "Item Ledger Entry"."Posting Date", CurrencyCode);

                // Dimension captions (global dims for fast grouping)
                DimName1 := GetDimName("Item Ledger Entry"."Global Dimension 1 Code");
                DimName2 := GetDimName("Item Ledger Entry"."Global Dimension 2 Code");

                // Subcontracting add-on cost: sum value entries with type = Subcontracting
                SubcontractCostLCY := GetSubcontractCost("Item Ledger Entry"."Entry No.");

                // GST/VAT computation from related entries (demo)
                GSTAmount := GetTaxAmount("Item Ledger Entry"."Document No.", "Item Ledger Entry"."Posting Date");

                // Period bucketing (e.g., month/quarter)
                PeriodBucket := GetPeriodBucket("Item Ledger Entry"."Posting Date", PeriodGranularity);
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(content)
            {
                group(Options)
                {
                    field(StartDate; StartDate) { ApplicationArea = All; Caption = 'From Date'; }
                    field(EndDate; EndDate) { ApplicationArea = All; Caption = 'To Date'; }
                    field(CurrencyCode; CurrencyCode) { Caption = 'Currency'; ApplicationArea = All; }
                    field(PeriodGranularity; PeriodGranularity)
                    {
                        ApplicationArea = All;
                        Caption = 'Bucket (Day/Month/Quarter)';
                        ToolTip = 'Choose how to bucket posting dates.';
                    }
                }
            }
        }
    }

    var
        StartDate: Date;
        EndDate: Date;
        CurrencyCode: Code[10];
        PeriodGranularity: Option Day,Month,Quarter;
        ValueLCY: Decimal;
        ValueFCY: Decimal;
        SubcontractCostLCY: Decimal;
        GSTAmount: Decimal;
        DimName1: Text[50];
        DimName2: Text[50];
        PeriodBucket: Text[30];

    local procedure ConvertToFCY(AmountLCY: Decimal; PostDate: Date; CurrCode: Code[10]) AmountFCY: Decimal
    var
        CurrExchRate: Record "Currency Exchange Rate";
    begin
        if CurrCode = '' then
            exit(AmountLCY);
        CurrExchRate.Reset();
        CurrExchRate.SetRange("Currency Code", CurrCode);
        CurrExchRate.SetRange("Starting Date", PostDate);
        if CurrExchRate.FindLast() then
            AmountFCY := Round(AmountLCY / CurrExchRate."Relational Exch. Rate Amount", 0.01)
        else
            AmountFCY := AmountLCY;
    end;

    local procedure GetDimName(DimCode: Code[20]) DimName: Text[50]
    var
        DimValue: Record "Dimension Value";
    begin
        if DimCode = '' then
            exit('');
        DimValue.Reset();
        DimValue.SetRange("Dimension Code", GetDimName(DimCode));//GetGlobalDimCodeForValue(DimCode));
        DimValue.SetRange(Code, DimCode);
        if DimValue.FindFirst() then
            exit(DimValue.Name);
        exit(DimCode);
    end;

    local procedure GetSubcontractCost(ItemLedgEntryNo: Integer) CostLCY: Decimal
    var
        ValueEntry: Record "Value Entry";
    begin
        // Example: filter on subcontracting type/custom reason codes
        ValueEntry.SetRange("Item Ledger Entry No.", ItemLedgEntryNo);
        ValueEntry.SetRange("Entry Type", ValueEntry."Entry Type"::"Direct Cost - Non Inventory");
        if ValueEntry.FindSet() then
            repeat
                CostLCY += ValueEntry."Cost Amount (Actual)";
            until ValueEntry.Next() = 0;
    end;

    local procedure GetTaxAmount(DocumentNo: Code[20]; PostingDate: Date) TaxAmt: Decimal
    var
        TaxEntry: Record "VAT Entry"; // or "VAT Entry" depending on localization
    begin
        if TaxEntry.Get(DocumentNo, PostingDate) then
            TaxAmt := TaxEntry.Amount;
    end;

    local procedure GetPeriodBucket(PostDate: Date; Gran: Option Day,Month,Quarter) Bucket: Text[30]
    begin
        case Gran of
            Gran::Day:
                Bucket := Format(PostDate, 0, '<Day,2>/<Month,2>/<Year,4>');
            Gran::Month:
                Bucket := Format(PostDate, 0, '<Month,2>/<Year,4>');
            Gran::Quarter:
                Bucket := 'Q' + Format((Date2DMY(PostDate, 2) - 1) div 3 + 1) + ' ' + Format(Date2DMY(PostDate, 3));
        end;
    end;
}

