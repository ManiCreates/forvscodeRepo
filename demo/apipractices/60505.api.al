page 60505 "API Customer Reg"
{
    PageType = API;
    Caption = 'Customer Registration API';
    EntityName = 'customer';
    EntitySetName = 'customers';
    SourceTable = Customer;
    APIPublisher = 'mani';
    APIGroup = 'customerreg';
    APIVersion = 'v1.0';
    DelayedInsert = true;


    layout
    {
        area(content)
        {
            field(no; Rec."No.") { }
            field(name; Rec.Name) { }
            field(phone; Rec."Phone No.") { }
            field(email; Rec."E-Mail") { }

        }
    }
}
