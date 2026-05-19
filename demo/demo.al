pageextension 60512 "PO Custom Report Action" extends "Purchase Order"
{
    actions
    {
        addlast(Processing) // Home tab
        {
            action("Purchase Order Confirm")
            {
                Caption = 'Purchase Order Confirm';
                ApplicationArea = All;
                Image = Print;

                // ⭐ THIS IS THE KEY
                Promoted = true;
                PromotedCategory = Process; // Same row as Post / Release
                PromotedOnly = true;

                //Enabled = Rec."Document Type" = Rec."Document Type"::Order;

                trigger OnAction()
                var
                    PH: Record "Purchase Header";
                begin
                    PH.SetRange("Document Type", Rec."Document Type");
                    PH.SetRange("No.", Rec."No.");

                    Report.RunModal(60501, true, true, PH);
                end;


            }
            action(RunTryFunction)
            {
                Caption = 'Run TryFunction';
                Image = Action;
                ApplicationArea = All;

                // trigger OnAction()
                // var
                //     Demo: Codeunit "TryFunction Demo";
                // begin
                //     Demo.StartProcess(); // 👈 THIS RUNS IT
                // end;
            }
        }
    }
}
