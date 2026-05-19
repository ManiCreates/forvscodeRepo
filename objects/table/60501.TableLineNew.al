table 60501 "My PO Line"
{
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "Document No."; Code[20])
        {
            DataClassification = ToBeClassified;
        }
        field(2; "Line No."; Integer) { DataClassification = ToBeClassified; }
        field(3; "Item No."; Code[20]) { DataClassification = ToBeClassified; }
        field(7; Descrption; Text[100])
        {
            DataClassification = ToBeClassified;
        }
        field(4; Quantity; Decimal)
        {
            DataClassification = ToBeClassified;
            trigger OnValidate()
            begin
                CalcAmount();
            end;
        }
        field(5; "Unit Cost"; Decimal)
        {
            DataClassification = ToBeClassified;
            trigger OnValidate()
            begin
                CalcAmount();
            end;
        }
        field(6; Amount; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;

        }
    }
    keys
    {
        key(PK; "Document No.", "Line No.") { Clustered = true; }
    }
    local procedure CalcAmount()
    begin
        Amount := Quantity * "Unit Cost";
    end;



}
