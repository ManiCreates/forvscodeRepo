page 60501 "My Purchase Order"
{
    PageType = Document;
    SourceTable = "My PO Header";
    ApplicationArea = ALL;
    UsageCategory = Documents;

    layout
    {
        area(content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Vendor No."; Rec."Vendor No.")
                {
                    ApplicationArea = All;
                    TableRelation = Vendor;
                    trigger OnValidate()
                    var
                        VendorRec: Record Vendor;
                    begin
                        // if VendorRec."No." = '' then begin
                        //     rec."Vendor Name" := '';
                        //     exit;
                        // end;

                        if VendorRec.Get(Rec."Vendor No.") then
                            Rec."Vendor Name" := VendorRec.Name;
                    end;
                }
                field("Vendor Name"; rec."Vendor Name") { ApplicationArea = All; Editable = false; }//TableRelation = Vendor; 
                field("Order Date"; rec."Order Date") { ApplicationArea = All; }
            }

            part(Lines; "Lines")
            {
                ApplicationArea = ALL;
                SubPageLink = "Document No." = field("No.");
            }
        }
    }
    actions
    {
        // 🔹 HOME TAB
        area(processing)
        {
            // Prepare tab
            group(Prepare)
            {
                // Caption = 'Prepare';
                // Image = Prepare;


                action(Release)
                {
                    Caption = 'Release';
                    Image = ReleaseDoc;
                    ApplicationArea = All;
                    Promoted = true;
                    PromotedCategory = Report;
                }
            }

            // Request Approval tab
            group(RequestApproval)
            {
                Caption = 'Request Approval';
                Image = Approvals;

                action(SendApproval)
                {
                    Caption = 'Send Approval Request';
                    Image = SendApprovalRequest;
                    ApplicationArea = All;
                    Promoted = true;
                }
            }
        }

        // 🔹 PRINT / SEND TAB
        area(reporting)
        {
            action(PrintDoc)
            {
                Caption = 'Print';
                Image = Print;
                ApplicationArea = All;
            }

            action(SendDoc)
            {
                Caption = 'Send';
                Image = SendTo;
                ApplicationArea = All;
            }
        }

        // 🔹 ORDER TAB
        area(navigation)
        {
            group(Order)
            {
                Caption = 'Order';
                Image = Order;

                action(Linesm)
                {
                    Caption = 'Lines';
                    //Image = Lines;
                    ApplicationArea = All;
                }
            }
        }
    }




}

