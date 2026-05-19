pageextension 60503 PurchaseOrderSubform extends "Purchase Order Subform"
{
    layout
    {
        addafter(Description)
        {
            field("Vendor Name Lookup"; Rec."Vendor Name Lookup")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the Vendor Name Lookup field.', Comment = '%';
            }
        }
    }
}
