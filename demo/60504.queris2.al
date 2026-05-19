query 60504 testingqueris2scenario
{
    QueryType = Normal;
    elements
    {
        dataitem(DataItemName; Item)
        {
            dataitem(ItemLedger; "Item Ledger Entry")
            {
                DataItemLink = "Item No." = DataItemName."No.";
                column(Item_No_; "Item No.") { }
                column(name; Description) { }

                column(Item_Category_Code; "Item Category Code") { }
                column(Remaining_Quantity; "Remaining Quantity") { Method = Sum; }
            }

        }
    }
}
