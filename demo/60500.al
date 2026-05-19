tableextension 60500 "VendorExt_FlowField" extends Vendor
{
    fields
    {
        field(50000; "Total Posted Invoices"; Integer)
        {
            Caption = 'Total Posted Invoices';
            FieldClass = FlowField;
            CalcFormula = Count("Purch. Inv. Header" WHERE("Buy-from Vendor No." = FIELD("No.")));
        }
        field(50001; "Total Purchase Amount"; Decimal)
        {
            Caption = 'Total Purchase Amount';
            FieldClass = FlowField;
            CalcFormula = Sum("Purch. Inv. Line"."Line Amount" WHERE("Buy-from Vendor No." = FIELD("No.")));
        }

    }
}