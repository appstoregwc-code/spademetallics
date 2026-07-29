import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AddBillPage extends StatefulWidget {
  const AddBillPage({super.key});

  @override
  State<AddBillPage> createState() => _AddBillPageState();
}

class _AddBillPageState extends State<AddBillPage> {
  final TextEditingController billNo = TextEditingController();
  final TextEditingController billAmount = TextEditingController();

  String? selectedCustomer;
  String? billDate;
  String? dueDate;

  int customerCycle = 0;

  List customers = [];

  bool loading = true;
  bool saving = false;

  final String apiBase =
      "https://inventorysys.spademetallics.com/inventory_apis/";

  @override
  void initState() {
    super.initState();
    fetchCustomers();
  }

  /* ---------------- FETCH CUSTOMERS ---------------- */

  Future<void> fetchCustomers() async {
    try {
      var response = await http
          .get(Uri.parse("${apiBase}customer_list_api.php"))
          .timeout(const Duration(seconds: 10));

      //  debugPrint("Customers API: ${response.body}");

      var data = jsonDecode(response.body);

      if (data["status"] == "success") {
        customers = data["data"];
      }
    } catch (e) {
      showMessage("Error loading customers");
    }

    setState(() => loading = false);
  }

  /* ---------------- CALCULATE DUE DATE ---------------- */

  void calculateDueDate() {
    if (billDate == null || customerCycle == 0) return;

    DateTime bill = DateTime.parse(billDate!);
    DateTime due = bill.add(Duration(days: customerCycle));

    setState(() {
      dueDate = due.toString().split(" ")[0];
    });
  }

  /* ---------------- MESSAGE ---------------- */

  void showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  /* ---------------- SAVE BILL ---------------- */

  Future<void> saveBill() async {
    if (selectedCustomer == null ||
        billNo.text.isEmpty ||
        billAmount.text.isEmpty ||
        billDate == null ||
        dueDate == null) {
      showMessage("Please fill all fields");
      return;
    }

    setState(() => saving = true);

    try {
      var response = await http.post(
        Uri.parse("${apiBase}create_bill_api.php"),
        body: {
          "customer_id": selectedCustomer,
          "bill_no": billNo.text,
          "bill_date": billDate,
          "bill_amount": billAmount.text,
          "due_date": dueDate,
        },
      ).timeout(const Duration(seconds: 10));

      debugPrint("Save API: ${response.body}");

      var data = jsonDecode(response.body);

      if (data["status"] == "success") {
        showMessage("Bill Saved Successfully");
        Navigator.pop(context);
      } else {
        showMessage(data["message"] ?? "Failed");
      }
    } catch (e) {
      debugPrint("SAVE ERROR: $e");
      showMessage("Network Error");
    }

    setState(() => saving = false);
  }

  /* ---------------- UI ---------------- */
  @override
  Widget build(BuildContext context) {
    double width =
        MediaQuery.of(context).size.width > 600 ? 450 : double.infinity;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Create Bill"),
        backgroundColor: Colors.blue,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: SizedBox(
                width: width,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          /// CUSTOMER
                          DropdownButtonFormField<String>(
                            isExpanded: true,
                            value: selectedCustomer,
                            decoration: const InputDecoration(
                              labelText: "Customer",
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.person),
                            ),
                            items: customers.map<DropdownMenuItem<String>>((c) {
                              return DropdownMenuItem<String>(
                                value: c["CustomerID"].toString(),
                                child: Text(
                                  "${c["CustomerName"]} (${c["CustomerBillCycle"]} Days)",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList(),
                            selectedItemBuilder: (context) {
                              return customers.map<Widget>((c) {
                                return Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    c["CustomerName"],
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                  ),
                                );
                              }).toList();
                            },
                            onChanged: (value) {
                              setState(() {
                                selectedCustomer = value;
                              });

                              var customer = customers.firstWhere(
                                (c) => c["CustomerID"].toString() == value,
                              );

                              customerCycle = int.tryParse(
                                      customer["CustomerBillCycle"]
                                          .toString()) ??
                                  0;

                              calculateDueDate();
                            },
                          ),

                          if (customerCycle > 0) ...[
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.schedule,
                                    color: Colors.blue,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    "Credit Period : $customerCycle Days",
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          const SizedBox(height: 20),

                          /// BILL NUMBER
                          TextField(
                            controller: billNo,
                            decoration: const InputDecoration(
                              labelText: "Bill Number",
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.receipt_long),
                            ),
                          ),

                          const SizedBox(height: 20),

                          /// BILL DATE
                          TextField(
                            readOnly: true,
                            decoration: InputDecoration(
                              labelText: "Bill Date",
                              hintText: billDate ?? "Select Bill Date",
                              border: const OutlineInputBorder(),
                              prefixIcon: const Icon(Icons.calendar_today),
                            ),
                            controller: TextEditingController(
                              text: billDate ?? "",
                            ),
                            onTap: () async {
                              DateTime? picked = await showDatePicker(
                                context: context,
                                initialDate: DateTime.now(),
                                firstDate: DateTime(2023),
                                lastDate: DateTime(2100),
                              );

                              if (picked != null) {
                                setState(() {
                                  billDate =
                                      "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
                                });

                                calculateDueDate();
                              }
                            },
                          ),

                          const SizedBox(height: 20),

                          /// BILL AMOUNT
                          TextField(
                            controller: billAmount,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: "Bill Amount",
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.currency_rupee),
                            ),
                          ),

                          const SizedBox(height: 20),

                          /// DUE DATE
                          TextField(
                            readOnly: true,
                            controller: TextEditingController(
                              text: dueDate ?? "",
                            ),
                            decoration: const InputDecoration(
                              labelText: "Due Date",
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.event_available),
                            ),
                          ),

                          const SizedBox(height: 25),

                          SizedBox(
                            height: 50,
                            child: ElevatedButton(
                              onPressed: saving ? null : saveBill,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
                              ),
                              child: saving
                                  ? const SizedBox(
                                      height: 22,
                                      width: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Text(
                                      "Save Bill",
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
