tableextension 60502 PurchaseHeaderExt extends "Purchase Line"
{
    fields
    {
        field(50100; "Vendor Name Lookup"; Text[100])
        {
            FieldClass = FlowField;
            CalcFormula = Lookup(Vendor.Name WHERE("No." = FIELD("Buy-from Vendor No.")));
        }
    }
}