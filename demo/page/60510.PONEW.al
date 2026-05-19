page 60510 "My Production Order"
{
    PageType = List;
    SourceTable = "My Prod. Order Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Status; Rec.Status) { }
                field("Item No."; Rec."Item No.") { }
                field(Description; Rec.Description) { }
                field(Quantity; Rec.Quantity) { }
                field("Location Code"; Rec."Location Code") { }
                field("Due Date"; Rec."Due Date") { }
            }

            part(Lines; "My Prod. Order Lines")
            {
                SubPageLink = "Document No." = field("No.");
            }
        }
    }
}
