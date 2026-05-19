report 60507 "My Purchase Order"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    Caption = 'Purchase Order';
    DefaultLayout = RDLC;
    RDLCLayout = '50103.SubContractBillEntry.rdl';
    PreviewMode = PrintLayout;
    EnableHyperlinks = true;

    Permissions =
        tabledata "Purchase Header" = R,
        tabledata "Purchase Line" = R;

    ProcessingOnly = false;
    dataset

    {
        dataitem("Purch. Inv. Header"; "Purch. Inv. Header")
        {
            column(No_; "No.") { }
        }
    }
}
