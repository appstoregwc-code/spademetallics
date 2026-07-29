import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'summary_model.dart';


class StockSummaryPage extends StatefulWidget {
  const StockSummaryPage({super.key});

  @override
  State<StockSummaryPage> createState() => _StockSummaryPageState();
}

class _StockSummaryPageState extends State<StockSummaryPage> {
  Map<String, dynamic> data = {};
  bool isLoading = true;

  final String apiUrl =
      "https://inventorysys.spademetallics.com/inventory_apis/get-stock-summary.php";

  @override
  void initState() {
    super.initState();
    fetchSummary();
  }

  Future<void> fetchSummary() async {
    try {
      final res = await http.get(Uri.parse(apiUrl));

      if (res.statusCode == 200) {
        setState(() {
          data = json.decode(res.body);
          isLoading = false;
        });
      }
    } catch (e) {
      print("ERROR: $e");
    }
  }

  Widget summaryCard(String type, dynamic value) {
    List grades = value['grades'];
    double total = double.parse(value['totalTons'].toString());

    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 15),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  type,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Chip(label: Text("${grades.length} Grades")),
              ],
            ),

            const Divider(),

            // Table-like list
            ...grades.map((g) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(g['gradeName']),
                    Text("${g['tons']} Ton"),
                  ],
                ),
              );
            }),

            const Divider(),

            // Total
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                "Total: ${total.toStringAsFixed(2)} Ton",
                style: const TextStyle(
                    fontWeight: FontWeight.bold, color: Colors.green),
              ),
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Stock Summary"),
        backgroundColor: Colors.deepPurple,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: fetchSummary,
              child: ListView(
                padding: const EdgeInsets.all(15),
                children: data.entries
                    .map((e) => summaryCard(e.key, e.value))
                    .toList(),
              ),
            ),
    );
  }
}