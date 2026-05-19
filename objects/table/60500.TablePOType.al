table 60500 "My PO Header"
{
    DataClassification = ToBeClassified;



    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; "Vendor No."; Code[20]) { }
        field(3; "Vendor Name"; Text[100]) { }
        field(4; "Order Date"; Date) { }
        field(5; Status; Enum "Purchase Document Status") { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}
