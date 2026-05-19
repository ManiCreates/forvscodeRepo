table 60511 "My Prod. Order Line"
{
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "Document No."; Code[20])
        {
            TableRelation = "My Prod. Order Header";
        }
        field(2; "Line No."; Integer) { }
        field(3; "Item No."; Code[20])
        {
            TableRelation = Item;
        }
        field(4; Description; Text[100]) { }
        field(5; Quantity; Decimal) { }
        field(6; "Unit of Measure Code"; Code[10])
        {
            TableRelation = "Unit of Measure";
        }
        field(7; "Location Code"; Code[10])
        {
            TableRelation = Location;
        }
    }

    keys
    {
        key(PK; "Document No.", "Line No.") { Clustered = true; }
    }
}
