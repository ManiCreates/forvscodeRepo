// report 50108 "Packing List- Report"
// {
//     UsageCategory = ReportsAndAnalysis;
//     ApplicationArea = All;
//     DefaultLayout = RDLC;
//     RDLCLayout = 'Objects\Layouts\50108.PackingList.rdl';

//     dataset
//     {
//         dataitem(WhseHdr; "Warehouse Shipment Header")
//         {
//             RequestFilterFields = "No.";

//             //company info
//             column(CompanyName; CompanyInfo.Name) { }
//             column(CompanyAddr1; CompanyInfo.Address) { }
//             column(CompanyAddr2; CompanyInfo."Address 2") { }
//             column(CompanyCity; CompanyInfo.City) { }
//             column(CompanyPostCode; CompanyInfo."Post Code") { }
//             column(CompanyCountry; CompanyInfo."Country/Region Code") { }
//             column(CompanyGST; CompanyInfo."GST Registration No.") { }
//             column(Companypic; CompanyInfo.Picture) { }
//             column(CompanyPan; CompanyInfo."P.A.N. No.") { }
//             column(CompanyCin; CompanyInfo."Registration No.") { }
//             column(CompanyCountryName; CompanyCountryName) { }

//             //shipment details
//             column(ShipmentNo; "No.") { }
//             column(ShipmentDate; "Shipment Date") { }
//             column(PostingDate; "Posting Date") { }
//             column(ShipmentMethodCode; "Shipment Method Code") { }
//             column(Payment_Method_Code; Payment_Method_Code) { }

//             //shipping parameters
//             column(AT_Pre_Carriage_By; "AT_Pre Carriage By") { }
//             column(AT_Bank_InvHdr; AT_Bank) { }
//             column(AT_PortofDischarge_InvHdr; "AT_Port of Discharge") { }
//             column(AT_PlaceofReceipt_InvHdr; "AT_Place of Receipt") { }
//             column(AT_OtherComments_InvHdr; "AT_Other Comments") { }
//             column(AT_MarksNo_InvHdr; "AT_Marks &amp; No.") { }
//             column(AT_FinalDestination_InvHdr; "AT_Final Destination") { }
//             column(AT_CustomInvoiceNo_InvHdr; "AT_Custom Invoice No.") { }
//             column(AT_CustomInvoiceDate_InvHdr; "AT_Custom Invoice Date") { }
//             column(AT_CurrencyExchangeRate_InvHdr; "AT_Currency Exchange Rate") { }
//             column(AT_ContainerNo_InvHdr; "AT_Container No.") { }
//             column(AT_ConsigneeShortAddress_InvHdr; "AT_Consignee Short Address") { }
//             column(AT_PortofLoading_InvHdr; "AT_Port of Loading") { }
//             column(AT_Remarks_InvHdr; AT_Remarks) { }
//             column(AT_VesselFlightNo_InvHdr; "AT_Vessel/Flight No.") { }

//             //========== Bill-to (from Sales Order) ==========
//             column(BillToName; BillToName) { }
//             column(BillToAddress; BillToAddress) { }
//             column(BillToAddress2; BillToAddress2) { }
//             column(BillToCity; BillToCity) { }
//             column(BillToPostCode; BillToPostCode) { }
//             column(BillToCountry; BillToCountry) { }
//             column(BillToCountryName; BillToCountryName) { }

//             //========== Ship-to (from Sales Order) ==========
//             column(ShipToName; ShipToName) { }
//             column(ShipToAddress; ShipToAddress) { }
//             column(ShipToAddress2; ShipToAddress2) { }
//             column(ShipToCity; ShipToCity) { }
//             column(ShipToPostCode; ShipToPostCode) { }
//             column(ShipToCountry; ShipToCountry) { }
//             column(ShipToCountryName; ShipToCountryName) { }
//             column(FPNum; FPNum) { }
//             column(Netweight; Netweight) { }
//             column(TotalNetWeight; TotalNetWeight) { }
//             column(totalQnt; totalQnt) { }
//             column(HSNCode; HSNCode) { }

//             // LBH + weights (from codeunit)
//             column(LBHQtyText; LBHQtyText) { }
//             column(LBHOnlyText; LBHOnlyText) { }
//             column(TotalItemsNetWeight; TotalItemsNetWeight) { }
//             column(TotalGrossWeight; TotalGrossWeight) { }
//             column(TotalBoxes; TotalBoxes) { }

//             dataitem(WhseLine; "Warehouse Shipment Line")
//             {
//                 DataItemLink = "No." = field("No.");
//                 DataItemLinkReference = WhseHdr;

//                 column(LineNo; "Line No.") { }
//                 column(PO_S_No_; "PO S.No.") { }
//                 column(Grade; Grade) { }
//                 column(ItemNo; "Item No.") { }
//                 column(Description; Description) { }
//                 column(Quantity; Quantity) { }
//                 column(UnitofMeasureCode; "Unit of Measure Code") { }
//                 column(SourceType; "Source Type") { }
//                 column(SourceNo; "Source No.") { }
//                 column(SourceLineNo; "Source Line No.") { }

//                 trigger OnAfterGetRecord()
//                 var
//                     SL: Record "Sales Line";
//                     RecItemPattern: Record "Item Pattern";
//                 begin
//                     totalQnt += Quantity;

//                     Clear(FPNum);
//                     RecItemPattern.Reset();
//                     RecItemPattern.SetRange("Item No.", "Item No.");   // FIX
//                     if RecItemPattern.FindSet() then
//                         FPNum := RecItemPattern."Pattern Part No.";

//                     Clear(Netweight);
//                     if RecItem.Get("Item No.") then begin               // FIX
//                         Netweight := Round(Quantity * RecItem."Net Weight", 0.01, '=');
//                         TotalNetWeight += Netweight;
//                     end;

//                     // HSN from Sales Line (optional)
//                     Clear(HSNCode);
//                     if "Source Type" = Database::"Sales Line" then begin
//                         SL.Reset();
//                         SL.SetRange("Document Type", "Source Subtype");
//                         SL.SetRange("Document No.", "Source No.");
//                         SL.SetRange("Line No.", "Source Line No.");
//                         if SL.FindFirst() then
//                             HSNCode := SL."HSN/SAC Code";
//                     end;
//                 end;
//             }

//             // =========================================================
//             // NEW: One-record-per-box dataitem for "one line per box"
//             // =========================================================
//             dataitem(PLBox; "Packing List Table")
//             {
//                 DataItemLink = "Whse Shipment No" = field("No.");
//                 DataItemLinkReference = WhseHdr;
//                 DataItemTableView = sorting("Whse Shipment No", "Box No.", "Line No.") order(ascending);

//                 // One-row-per-box outputs
//                 column(BoxNo; "Box No.") { }
//                 column(LBH; LBHTextInch) { }
//                 column(ItemsQtyPerBox; ItemsQtyPerBox) { }
//                 column(ItemsNetPerBox; ItemsNetPerBox) { }
//                 column(BoxNetPerBox; BoxNetPerBox) { }
//                 column(GrossPerBox; GrossPerBox) { }
//                 column(BoxItemsText; BoxItemsText) { }  // e.g., IT001 x 2; IT002 x 1

//                 trigger OnAfterGetRecord()
//                 var
//                     ItemRec: Record Item;
//                     PL: Record "Packing List Table";
//                     ItemNet: Decimal;
//                     inchesPerMeter: Decimal;
//                     firstItemFound: Boolean;
//                 begin
//                     // Keep exactly ONE row per physical box -> use wooden/ply (box) line only
//                     Clear(ItemRec);
//                     if ("Item No." = '') or not ItemRec.Get("Item No.") then begin
//                         CurrReport.Skip();
//                         exit;
//                     end;
//                     if not BX_IsWoodenBoxItem(ItemRec) then begin
//                         CurrReport.Skip();
//                         exit;
//                     end;

//                     // LBH for this box in inches (e.g., 21"X21"X25")
//                     inchesPerMeter := 39.3701;
//                     LBHTextInch :=
//                         BX_FormatInches("Length in Mtr", inchesPerMeter) + 'X' +
//                         BX_FormatInches("Width in Mtr", inchesPerMeter) + 'X' +
//                         BX_FormatInches("Height in Mtr", inchesPerMeter);

//                     // Box Net = this (wooden) line's own net weight
//                     ItemNet := ItemRec."Net Weight";
//                     BoxNetPerBox := Round(Quantity * ItemNet, 0.001, '=');

//                     // Sum the items that belong to THIS box (exclude wooden/ply)
//                     Clear(ItemsQtyPerBox);
//                     Clear(ItemsNetPerBox);
//                     Clear(BoxItemsText);
//                     firstItemFound := false;

//                     PL.Reset();
//                     PL.SetRange("Whse Shipment No", "Whse Shipment No");
//                     PL.SetRange("Box No.", "Box No.");
//                     if PL.FindSet() then
//                         repeat
//                             if (PL."Item No." <> '') and ItemRec.Get(PL."Item No.") then begin
//                                 if not BX_IsWoodenBoxItem(ItemRec) then begin
//                                     ItemsQtyPerBox += PL.Quantity;
//                                     ItemsNetPerBox += Round(PL.Quantity * ItemRec."Net Weight", 0.001, '=');

//                                     // Build small summary: PartNo x Qty; PartNo x Qty; ...
//                                     if firstItemFound then
//                                         BoxItemsText += '; ';
//                                     BoxItemsText += Format(PL."Item No.") + ' x ' + Format(PL.Quantity);
//                                     firstItemFound := true;
//                                 end;
//                             end;
//                         until PL.Next() = 0;

//                     // Gross per box = Items Net + Box Net
//                     GrossPerBox := ItemsNetPerBox + BoxNetPerBox;
//                 end;
//             }

//             trigger OnPreDataItem()
//             begin
//                 CompanyInfo.Get();
//                 Clear(CompanyCountryName);
//                 if (CompanyInfo."Country/Region Code" <> '') and CountryRegion.Get(CompanyInfo."Country/Region Code") then
//                     CompanyCountryName := CountryRegion.Name;
//             end;

//             trigger OnAfterGetRecord()
//             var
//                 WLine: Record "Warehouse Shipment Line";
//                 SHdr: Record "Sales Header";
//             begin
//                 ClearBillToShipTo();

//                 // Reset per-shipment running totals (so they don't leak across shipments)
//                 Clear(totalQnt);
//                 Clear(TotalNetWeight);

//                 // Clear LBH/weight outputs before building
//                 Clear(TotalBoxes);
//                 Clear(LBHQtyText);
//                 Clear(LBHOnlyText);
//                 Clear(TotalItemsNetWeight);
//                 Clear(TotalGrossWeight);

//                 // Get Sales Header via first line's Source No.
//                 WLine.Reset();
//                 WLine.SetRange("No.", "No.");
//                 if WLine.FindFirst() then begin
//                     SHdr.Reset();
//                     SHdr.SetRange("Document Type", SHdr."Document Type"::Order);
//                     SHdr.SetRange("No.", WLine."Source No.");
//                     if SHdr.FindFirst() then begin
//                         Payment_Method_Code := SHdr."Payment Method Code";
//                         // Bill-to
//                         BillToName := SHdr."Bill-to Name";
//                         BillToAddress := SHdr."Bill-to Address";
//                         BillToAddress2 := SHdr."Bill-to Address 2";
//                         BillToCity := SHdr."Bill-to City";
//                         BillToPostCode := SHdr."Bill-to Post Code";
//                         BillToCountry := SHdr."Bill-to Country/Region Code";
//                         if (BillToCountry <> '') and CountryRegion.Get(BillToCountry) then
//                             BillToCountryName := CountryRegion.Name;

//                         // Ship-to
//                         ShipToName := SHdr."Ship-to Name";
//                         ShipToAddress := SHdr."Ship-to Address";
//                         ShipToAddress2 := SHdr."Ship-to Address 2";
//                         ShipToCity := SHdr."Ship-to City";
//                         ShipToPostCode := SHdr."Ship-to Post Code";
//                         ShipToCountry := SHdr."Ship-to Country/Region Code";
//                         if (ShipToCountry <> '') and CountryRegion.Get(ShipToCountry) then
//                             ShipToCountryName := CountryRegion.Name;
//                     end;
//                 end;

//                 // Build LBH + totals from Packing List table through codeunit
//                 BoxAgg.BuildLBHNetGrossByWhseShipment(
//                     "No.",
//                     TotalBoxes,
//                     LBHQtyText,
//                     LBHOnlyText,
//                     TotalItemsNetWeight,
//                     TotalGrossWeight,
//                     TotalBoxesText);
//             end;
//         }
//     }

//     var
//         CompanyInfo: Record "Company Information";
//         CountryRegion: Record "Country/Region";
//         RecItem: Record Item;

//         //Bill-to
//         BillToName: Text[100];
//         BillToAddress: Text[100];
//         BillToAddress2: Text[100];
//         BillToCity: Text[100];
//         BillToPostCode: Code[20];
//         BillToCountry: Code[10];
//         BillToCountryName: Text[100];

//         Netweight: Decimal;
//         HSNCode: Code[20];
//         totalQnt: Decimal;

//         //Ship-to
//         ShipToName: Text[100];
//         ShipToAddress: Text[100];
//         ShipToAddress2: Text[100];
//         ShipToCity: Text[100];
//         ShipToPostCode: Code[20];
//         ShipToCountry: Code[10];
//         ShipToCountryName: Text[100];
//         Payment_Method_Code: code[25];

//         CompanyCountryName: Text[100];
//         FPNum: Text[100];
//         TotalNetWeight: Decimal;

//         // Codeunit + outputs
//         BoxAgg: Codeunit "ATN Box WS LBH Summary";
//         TotalBoxes: Integer;
//         LBHQtyText: Text[2048];
//         LBHOnlyText: Text[2048];
//         TotalItemsNetWeight: Decimal;
//         TotalBoxesText: Text[50];
//         TotalGrossWeight: Decimal;

//         // ===== NEW: PLBox outputs =====
//         LBHTextInch: Text[50];
//         ItemsQtyPerBox: Decimal;
//         ItemsNetPerBox: Decimal;
//         BoxNetPerBox: Decimal;
//         GrossPerBox: Decimal;
//         BoxItemsText: Text[1024];

//     local procedure ClearBillToShipTo()
//     begin
//         Clear(BillToName);
//         Clear(BillToAddress);
//         Clear(BillToAddress2);
//         Clear(BillToCity);
//         Clear(BillToPostCode);
//         Clear(BillToCountry);
//         Clear(BillToCountryName);

//         Clear(ShipToName);
//         Clear(ShipToAddress);
//         Clear(ShipToAddress2);
//         Clear(ShipToCity);
//         Clear(ShipToPostCode);
//         Clear(ShipToCountry);
//         Clear(ShipToCountryName);
//     end;

//     // local copies for report-level use
//     local procedure BX_IsWoodenBoxItem(ItemRec: Record Item): Boolean
//     var
//         Cat: Code[20];
//     begin
//         Cat := UpperCase(ItemRec."Item Category Code");
//         if (Cat = 'WOODBOX') or (Cat = 'PACK') or (Cat = 'BOX') or (Cat = 'WB') then
//             exit(true);
//         exit(false);
//     end;

//     local procedure BX_FormatInches(ValM: Decimal; factor: Decimal): Text[10]
//     var
//         v: Decimal;
//     begin
//         v := Round(ValM * factor, 0.01, '=');
//         exit(Format(v) + '"');
//     end;
// }