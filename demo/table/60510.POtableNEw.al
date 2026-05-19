table 60510 "My Prod. Order Header"
{
    DataClassification = ToBeClassified;
    Caption = 'new page';

    fields
    {
        field(1; "No."; Code[20])
        {
            DataClassification = CustomerContent;
        }
        field(2; Status; Option)
        {
            OptionMembers = Open,Released,Finished;
        }
        field(3; "Item No."; Code[20])
        {
            TableRelation = Item;
        }
        field(4; Description; Text[100]) { }
        field(5; Quantity; Decimal) { }
        field(6; "Location Code"; Code[10])
        {
            TableRelation = Location;
        }
        field(7; "Starting Date"; Date) { }
        field(8; "Ending Date"; Date) { }
        field(9; "Due Date"; Date) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}
