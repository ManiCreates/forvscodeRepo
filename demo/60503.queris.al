query 60503 testingquery
{
    QueryType = Normal;

    elements
    {
        dataitem(DataItemName7; Customer)
        {
            DataItem(salesheader; "Sales Header")
            {
                DataItemLink = "Sell-to Customer No." = DataItemName7."No.";
                column(customerno; "Sell-to Customer No.") { }
                column(name; "Sell-to Customer Name") { }
                column(totalsales; Amount) { Method = Sum; }
            }
        }
    }

    var
        myInt: Integer;

    trigger OnBeforeOpen()
    begin

    end;
}