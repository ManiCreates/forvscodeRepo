page 60511 "My Prod. Order Lines"
{
    PageType = ListPart;
    SourceTable = "My Prod. Order Line";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("Line No."; Rec."Line No.") { }
                field("Item No."; Rec."Item No.") { }
                field(Description; Rec.Description) { }
                field(Quantity; Rec.Quantity) { }
                field("Unit of Measure Code"; Rec."Unit of Measure Code") { }
                field("Location Code"; Rec."Location Code") { }
            }
        }
    }
}
