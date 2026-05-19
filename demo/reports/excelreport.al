report 60510 "Item Excel Report"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultLayout = Excel;
    ExcelLayout = 'ItemExcelReport.xlsx';

    dataset
    {
        dataitem(Item; Item)
        {
            column(ItemNo; "No.") { }
            column(Description; Description) { }
            column(BaseUnit; "Base Unit of Measure") { }
            column(UnitPrice; "Unit Price") { }
            column(Inventory; Inventory) { }
        }
    }
}