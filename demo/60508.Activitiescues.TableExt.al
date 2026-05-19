tableextension 60508 activitiescueTableExt extends "Activities Cue"
{
    fields
    {
        // Add changes to table fields here
        field(60508; releasedpurchaseinvoice; Integer)
        {
            Caption = 'DocumentType is Order';
            FieldClass = FlowField;
            CalcFormula = Count("Purchase Header"
        WHERE("Document Type" = CONST(Order)));
        }
    }
    var
        myInt: Integer;
}