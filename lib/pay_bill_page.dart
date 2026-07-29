import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class PayBillPage extends StatefulWidget {
  final String billId;

  const PayBillPage({super.key, required this.billId});

  @override
  State<PayBillPage> createState() => _PayBillPageState();
}

class _PayBillPageState extends State<PayBillPage> {
  Map bill = {};
  bool loading = true;
  bool saving = false;

  final TextEditingController amount = TextEditingController();
  final TextEditingController remarks = TextEditingController();

  String paymentMode = "Cash";

  final String apiUrl =
      "https://inventorysys.spademetallics.com/inventory_apis/bill_detail_api.php";

  final String payApiUrl =
      "https://inventorysys.spademetallics.com/inventory_apis/save_payment_api.php";

  @override
  void initState() {
    super.initState();
    loadBill();
  }

  /* ---------------- LOAD BILL ---------------- */

  Future<void> loadBill() async {
    try {
      var url = Uri.parse("$apiUrl?bill_id=${widget.billId}");

      var response =
          await http.get(url).timeout(const Duration(seconds: 10));

   //   debugPrint("Bill API URL: $url");
   //   debugPrint("Bill Response: ${response.body}");

      var data = jsonDecode(response.body);

      if (data["status"] == "success") {
        setState(() {
          bill = data["data"];
        });
      } else {
        showMessage(data["message"] ?? "Failed to load bill");
      }
    } catch (e) {
      debugPrint("LOAD ERROR: $e");
      showMessage("Error loading bill");
    }

    setState(() => loading = false);
  }

  /* ---------------- PAY BILL ---------------- */

  Future<void> payBill() async {
    debugPrint("PAY BUTTON CLICKED");

    if (amount.text.isEmpty) {
      showMessage("Enter payment amount");
      return;
    }

    setState(() => saving = true);

    try {
      var url = Uri.parse(payApiUrl);

      var response = await http.post(url, body: {
        "bill_id": widget.billId,
        "paid_amount": amount.text,
        "payment_date": DateTime.now().toString().split(" ")[0],
        "payment_mode": paymentMode,
        "remarks": remarks.text,
      }).timeout(const Duration(seconds: 10));

      debugPrint("Payment API URL: $url");
      debugPrint("Payment Response: ${response.body}");

      var data = jsonDecode(response.body);

      if (data["status"] == "success") {
        showMessage("Payment Saved Successfully");

        Navigator.pop(context);
      } else {
        showMessage(data["message"] ?? "Payment Failed");
      }
    } catch (e) {
      debugPrint("PAY ERROR: $e");
      showMessage("Network Error / CORS issue");
    }

    setState(() => saving = false);
  }

  /* ---------------- SNACKBAR ---------------- */

  void showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  /* ---------------- UI ---------------- */

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Pay Bill"),
        backgroundColor: Colors.green,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : bill.isEmpty
              ? const Center(child: Text("No Bill Found"))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      /* 🔹 BILL INFO CARD */
                      Card(
                        elevation: 3,
                        child: Padding(
                          padding: const EdgeInsets.all(15),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                bill["CustomerName"] ?? "",
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text("Bill No: ${bill["BillNo"] ?? ""}"),
                              Text(
                                  "Bill Amount: ₹${bill["BillAmount"] ?? "0"}"),
                              const SizedBox(height: 5),
                              Text(
                                "Outstanding: ₹${bill["Outstanding"] ?? "0"}",
                                style: const TextStyle(
                                  color: Colors.red,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      /* 🔹 PAYMENT FORM */

                      TextField(
                        controller: amount,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: "Payment Amount",
                          border: OutlineInputBorder(),
                        ),
                      ),

                      const SizedBox(height: 15),

                      DropdownButtonFormField<String>(
                        value: paymentMode,
                        items: ["Cash", "Bank", "UPI", "Cheque"]
                            .map((e) => DropdownMenuItem(
                                  value: e,
                                  child: Text(e),
                                ))
                            .toList(),
                        onChanged: (v) {
                          setState(() => paymentMode = v!);
                        },
                        decoration: const InputDecoration(
                          labelText: "Payment Mode",
                          border: OutlineInputBorder(),
                        ),
                      ),

                      const SizedBox(height: 15),

                      TextField(
                        controller: remarks,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: "Remarks",
                          border: OutlineInputBorder(),
                        ),
                      ),

                      const SizedBox(height: 20),

                      /* 🔹 SUBMIT BUTTON */

                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: saving ? null : payBill,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                          ),
                          child: saving
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                  ),
                                )
                              : const Text("Submit Payment"),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}