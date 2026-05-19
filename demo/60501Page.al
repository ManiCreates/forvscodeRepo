pageextension 60549 "VendorCardExt_FlowField" extends "Vendor Card"
{
    layout
    {
        addlast(General)
        {
            field("Total Posted Invoices"; Rec."Total Posted Invoices")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the Total Posted Invoices field.', Comment = '%';
            }
            field("Total Purchase Amount"; Rec."Total Purchase Amount")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the Total Purchase Amount field.', Comment = '%';
            }
        }
    }
}
