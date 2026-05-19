page 60500 "Lines"
{
    PageType = ListPart;
    SourceTable = "My PO Line";
    AutoSplitKey = true;
    ApplicationArea = ALL;

    layout
    {
        area(content)
        {
            repeater(Lines)
            {
                field("Item No."; Rec."Item No.")
                {
                    ApplicationArea = All;
                    TableRelation = Item;
                    trigger OnValidate()
                    var
                        recitem: Record Item;
                    begin
                        if recitem.get(Rec."Item No.") then
                            Rec.Descrption := recitem.Description;
                    end;
                }
                field(Descrption; Rec.Descrption) { ApplicationArea = all; }
                field(Quantity; rec.Quantity)
                {
                    ApplicationArea = All;

                }
                field("Unit Cost"; rec."Unit Cost")
                {
                    ApplicationArea = All;

                }
                field(Amount; rec.Amount)
                {
                    ApplicationArea = All;


                }
            }

        }

    }
    actions
    {
        area(Prompting) // HOME
        {
            action(Release)
            {
                Caption = 'Release';
                //Image = ReleaseDoc;
                ApplicationArea = All;

                // trigger OnAction()
                // begin
                //     Rec.Status := Rec.Status::Released;
                //     Rec.Modify();
                // end;
            }
        }
    }


    var
        CalcAmount: Decimal;
}


