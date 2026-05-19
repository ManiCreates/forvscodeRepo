// codeunit 60500 "TryFunction Demo"
// {
//     procedure StartProcess()
//     begin
//         Message('1️⃣ Start Process');

//         if TryGetCustomer('C9999') then
//             Message('2️⃣ Customer Found')
//         else begin
//             Message('❌ Customer NOT Found');
//             Error('🛑 Process stopped here');
//         end;

//         Message('3️⃣ This message will NEVER show');
//     end;

//     [TryFunction]
//     procedure TryGetCustomer(var CustNo: Code[20])
//     var
//         Customer: Record Customer;
//     begin
//         Message('🔍 Trying to get customer...');
//         Customer.Get(CustNo); // fails
//         Message('✅ Customer fetched');
//     end;

//     trigger OnRun()
//     begin
//         StartProcess(); // 👈 THIS makes it runnable
//     end;
// }
