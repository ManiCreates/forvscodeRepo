pageextension 60513 "PostedSalesInvoicelist_Ext" extends "Posted Sales Invoices"
{
    actions
    {
        addlast(Processing)
        {
            action("Domestic Packing List")
            {
                ApplicationArea = All;
                Promoted = true;
                PromotedCategory = Report;

                trigger OnAction()
                var
                    SelInvHdr: Record "Sales Invoice Header";
                    SalesInvLine: Record "Sales Invoice Line";
                    InvNoFilter: Text;
                begin
                    // 1) Get selected posted invoice headers
                    CurrPage.SetSelectionFilter(SelInvHdr);

                    if SelInvHdr.IsEmpty() then
                        Error('Please select at least one posted invoice.');

                    // 2) Build a filter string like: INV-001|INV-002|INV-003
                    InvNoFilter := BuildNoFilterFromSelection(SelInvHdr);

                    // 3) Apply it to Sales Invoice Line (Table 113)
                    SalesInvLine.Reset();
                    SalesInvLine.SetFilter("Document No.", InvNoFilter);
                    SalesInvLine.SetFilter(Type, '<>%1', SalesInvLine.Type::" "); // ignore blank type lines (optional)

                    // 4) Run the report using lines record (matches report DataItem table)
                    Report.RunModal(Report::MyReport, true, false, SalesInvLine);
                end;
            }
        }
    }

    local procedure BuildNoFilterFromSelection(var SelInvHdr: Record "Sales Invoice Header"): Text
    var
        FilterTxt: Text;
        First: Boolean;
    begin
        First := true;

        if SelInvHdr.FindSet() then
            repeat
                if First then begin
                    FilterTxt := SelInvHdr."No.";
                    First := false;
                end else
                    FilterTxt += '|' + SelInvHdr."No.";
            until SelInvHdr.Next() = 0;

        exit(FilterTxt);
    end;
}