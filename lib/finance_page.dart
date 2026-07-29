import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:url_launcher/url_launcher.dart';

import 'add_bill_page.dart';
import 'pay_bill_page.dart';

class FinancePage extends StatefulWidget {
  const FinancePage({super.key});

  @override
  State<FinancePage> createState() => _FinancePageState();
}

class _FinancePageState extends State<FinancePage> {
  List bills = [];
  final TextEditingController search = TextEditingController();

  String status = "ALL";

  double totalBills = 0;
  double totalPaid = 0;
  double totalOutstanding = 0;

  bool loading = true;

  final String apiUrl =
      "https://inventorysys.spademetallics.com/inventory_apis/fetch_bills_api_1.php";

  @override
  void initState() {
    super.initState();
    loadBills();
  }

  /* ---------------- API CALL ---------------- */

  Future<void> loadBills() async {
    setState(() => loading = true);

    try {
      String statusParam = status == "ALL" ? "" : status;

      var url = Uri.parse(
        "$apiUrl?search=${search.text}&status=$statusParam",
      );

      //debugPrint("API URL: $url");

      var response = await http.get(url).timeout(
            const Duration(seconds: 10),
          );

      //  debugPrint("RESPONSE: ${response.body}");

      var data = jsonDecode(response.body);

      if (data["status"] == "success") {
        bills = data["data"] ?? [];
        calculateTotals();
      } else {
        bills = [];
      }
    } catch (e) {
      debugPrint("ERROR: $e");
      bills = [];
    }

    setState(() => loading = false);
  }

  /* ---------------- TOTALS ---------------- */

  void calculateTotals() {
    totalBills = 0;
    totalPaid = 0;
    totalOutstanding = 0;

    for (var b in bills) {
      totalBills += double.tryParse(b["bill_amount"].toString()) ?? 0;
      totalPaid += double.tryParse(b["total_paid"].toString()) ?? 0;
      totalOutstanding += double.tryParse(b["outstanding"].toString()) ?? 0;
    }
  }

  /* ---------------- WHATSAPP ---------------- */

  Future<void> openWhatsApp(
      phone, customer, billno, amount, outstanding) async {
    String msg =
        "*$customer*\nBill No *$billno*\nAmount ₹$amount\nDue ₹$outstanding";

    final url =
        Uri.parse("https://wa.me/$phone?text=${Uri.encodeComponent(msg)}");

    if (await canLaunchUrl(url)) {
      await launchUrl(
        url,
        mode: LaunchMode.externalApplication,
      );
    }
  }
  /* ---------------- STATUS ---------------- */

  Widget statusBadge(String? s) {
    Color color = Colors.grey;

    if (s == "PAID") color = Colors.green;
    if (s == "PARTIAL") color = Colors.orange;
    if (s == "DUE") color = Colors.red;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        s ?? "",
        style: const TextStyle(color: Colors.white),
      ),
    );
  }

  /* ---------------- SUMMARY ---------------- */

  Widget summaryCard(String title, double value, Color color) {
    return Expanded(
      child: Card(
        color: color,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Text(title, style: const TextStyle(color: Colors.white)),
              const SizedBox(height: 5),
              Text(
                "₹ ${value.toStringAsFixed(0)}",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /* ---------------- BILL CARD ---------------- */
  Widget billCard(var b) {
    Color dueColor = Colors.green;

    switch ((b["due_status"] ?? "").toString()) {
      case "OVERDUE":
        dueColor = Colors.red;
        break;

      case "TODAY":
        dueColor = Colors.orange;
        break;

      default:
        dueColor = Colors.green;
    }

    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Header
            Row(
              children: [
                Expanded(
                  child: Text(
                    b["customer"],
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                statusBadge(b["status"]),
              ],
            ),

            const SizedBox(height: 8),

            Text(
              "Bill No : ${b["bill_no"]}",
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),

            const SizedBox(height: 8),

            Row(
              children: [
                const Icon(Icons.calendar_today, size: 16),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    "Bill Date : ${b["bill_date"]} (${b["bill_age_days"]} Days)",
                  ),
                )
              ],
            ),

            const SizedBox(height: 5),

            Row(
              children: [
                const Icon(Icons.event, size: 16),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    "Due Date : ${b["due_date"]}",
                  ),
                )
              ],
            ),

            const SizedBox(height: 5),

            Row(
              children: [
                const Icon(Icons.schedule, size: 16),
                const SizedBox(width: 6),
                Text(
                  b["due_text"],
                  style: TextStyle(
                    color: dueColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const Divider(height: 25),

            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Bill Amount",
                        style: TextStyle(color: Colors.grey[700]),
                      ),
                      Text(
                        "₹ ${b["bill_amount"]}",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Paid",
                        style: TextStyle(color: Colors.grey[700]),
                      ),
                      Text(
                        "₹ ${b["total_paid"]}",
                        style: const TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Outstanding",
                        style: TextStyle(color: Colors.grey[700]),
                      ),
                      Text(
                        "₹ ${b["outstanding"]}",
                        style: const TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.payment),
                    label: const Text("Pay"),
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PayBillPage(
                            billId: b["bill_id"].toString(),
                          ),
                        ),
                      );

                      loadBills();
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                    ),
                    icon: const Icon(Icons.message),
                    label: const Text("WhatsApp"),
                    onPressed: () {
                      openWhatsApp(
                        b["phone"],
                        b["customer"],
                        b["bill_no"],
                        b["bill_amount"],
                        b["outstanding"],
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /* ---------------- UI ---------------- */

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Finance Dashboard"),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddBillPage()),
              );
              loadBills();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          /* SUMMARY */
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                summaryCard("Bills", totalBills, Colors.blue),
                summaryCard("Paid", totalPaid, Colors.green),
                summaryCard("Due", totalOutstanding, Colors.red),
              ],
            ),
          ),

          /* SEARCH + FILTER */
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: search,
                    decoration: const InputDecoration(
                      hintText: "Search",
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => loadBills(),
                  ),
                ),
                const SizedBox(width: 10),
                DropdownButton<String>(
                  value: status,
                  items: ["ALL", "PENDING", "PARTIAL", "PAID", "DUE"]
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (v) {
                    setState(() => status = v!);
                    loadBills();
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 5),

          /* LIST */
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : bills.isEmpty
                    ? const Center(child: Text("No Bills Found"))
                    : ListView.builder(
                        itemCount: bills.length,
                        itemBuilder: (_, i) => billCard(bills[i]),
                      ),
          ),
        ],
      ),
    );
  }
}
