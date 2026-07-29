import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'stock_model.dart';
import 'stock_summary_page.dart';
import 'finance_page.dart';

class StockPage extends StatefulWidget {
  const StockPage({super.key});

  @override
  State<StockPage> createState() => _StockPageState();
}

class _StockPageState extends State<StockPage> {
  Map<String, List<Stock>> stockData = {};
  bool isLoading = true;

  String searchQuery = "";
  String selectedFilter = "All";
  String selectedGradeName = "All";
  String selectedGradeType = "All";

  final String apiUrl =
      "https://inventorysys.spademetallics.com/inventory_apis/get-stock-status.php";

  @override
  void initState() {
    super.initState();
    fetchStock();
  }

  // ✅ FETCH DATA
  Future<void> fetchStock() async {
    try {
      final response = await http.get(Uri.parse(apiUrl));

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);

        if (!mounted) return;

        setState(() {
          stockData = {
            "Ready State": List.from(jsonData['readyState'] ?? [])
                .map((e) => Stock.fromJson(e))
                .toList(),
            "One Week": List.from(jsonData['oneWeek'] ?? [])
                .map((e) => Stock.fromJson(e))
                .toList(),
            "Two Weeks": List.from(jsonData['twoWeeks'] ?? [])
                .map((e) => Stock.fromJson(e))
                .toList(),
            "Three Weeks": List.from(jsonData['threeWeeks'] ?? [])
                .map((e) => Stock.fromJson(e))
                .toList(),
            "Unavailable": List.from(jsonData['unavailable'] ?? [])
                .map((e) => Stock.fromJson(e))
                .toList(),
          };

          isLoading = false;
        });
      }
    } catch (e) {
      print("ERROR: $e");
    }
  }

// ✅ FILTER
  List<Stock> filterStocks(List<Stock> list) {
    return list.where((stock) {
      final query = searchQuery.toLowerCase();

      bool matchesSearch = stock.gradeName.toLowerCase().contains(query) ||
          stock.gradeType.toLowerCase().contains(query);

      bool matchesGradeName =
          selectedGradeName == "All" || stock.gradeName == selectedGradeName;

      bool matchesGradeType =
          selectedGradeType == "All" || stock.gradeType == selectedGradeType;

      return matchesSearch && matchesGradeName && matchesGradeType;
    }).toList();
  }

  /// ===============================
  /// GRADE NAME DROPDOWN LIST
  /// ===============================
  List<String> getGradeNames() {
    Set<String> names = {"All"};

    for (var list in stockData.values) {
      for (var stock in list) {
        names.add(stock.gradeName);
      }
    }

    List<String> result = names.toList();
    result.sort();

    return result;
  }

  /// ===============================
  /// GRADE TYPE DROPDOWN LIST
  /// ===============================
  List<String> getGradeTypes() {
    Set<String> types = {"All"};

    for (var list in stockData.values) {
      for (var stock in list) {
        types.add(stock.gradeType);
      }
    }

    List<String> result = types.toList();
    result.sort();

    return result;
  }

// ✅ CARD UI (FIXED)
  Widget stockCard(Stock stock, Color color) {
    final total = stock.weight * stock.quantity;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.8), color],
        ),
        borderRadius: BorderRadius.circular(15),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🔹 Title
          Text(
            stock.gradeName,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),

          Text(
            stock.gradeType,
            style: const TextStyle(color: Colors.white70),
          ),

          const SizedBox(height: 8),

          // 🔹 Dimensions (single line)
          Text(
            "W: ${stock.width}   T: ${stock.thickness}   L: ${stock.length}",
            style: const TextStyle(color: Colors.white),
          ),

          const SizedBox(height: 10),

          // 🔹 Qty + Total Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Qty: ${stock.quantity}",
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                ),
              ),
              Text(
                "${total.toStringAsFixed(1)} kg",
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ✅ SECTION
  Widget section(String title, List<Stock> list, Color color) {
    if (selectedFilter != "All" && selectedFilter != title) {
      return const SizedBox();
    }

    final filtered = filterStocks(list);
    if (filtered.isEmpty) return const SizedBox();

    int crossAxisCount = MediaQuery.of(context).size.width > 900 ? 4 : 2;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "$title (${filtered.length})",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: filtered.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            childAspectRatio: crossAxisCount > 2 ? 1.0 : 0.70,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemBuilder: (_, i) => stockCard(filtered[i], color),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  // ✅ FILTER CHIPS
  Widget filterChips() {
    final filters = [
      "All",
      "Ready State",
      "One Week",
      "Two Weeks",
      "Three Weeks",
      "Unavailable"
    ];

    return Wrap(
      spacing: 8,
      children: filters.map((f) {
        return ChoiceChip(
          label: Text(f),
          selected: selectedFilter == f,
          onSelected: (_) {
            setState(() => selectedFilter = f);
          },
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Stock Dashboard"),
        backgroundColor: Colors.deepPurple,
      ),

      // ✅ DRAWER
      drawer: Drawer(
        child: Column(
          children: [
            const UserAccountsDrawerHeader(
              decoration: BoxDecoration(color: Colors.deepPurple),
              accountName: Text("Admin"),
              accountEmail: Text("inventory@app.com"),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.person, color: Colors.deepPurple),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.inventory),
              title: const Text("Stock Dashboard"),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.bar_chart),
              title: const Text("Stock Summary"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const StockSummaryPage()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.account_balance),
              title: const Text("Finance"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const FinancePage()),
                );
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text("Logout"),
              onTap: () {
                Navigator.pop(context);
                Navigator.pop(context);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),

      // ✅ BODY
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : stockData.values.every((list) => list.isEmpty)
              ? const Center(child: Text("No Stock Available"))
              : RefreshIndicator(
                  onRefresh: fetchStock,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(15),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 🔍 SEARCH
                        TextField(
                          decoration: InputDecoration(
                            hintText: "Search by Grade or Type...",
                            prefixIcon: const Icon(Icons.search),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onChanged: (val) {
                            setState(() => searchQuery = val);
                          },
                        ),

                        const SizedBox(height: 10),

                        // 🎯 FILTERS
                        filterChips(),

                        const SizedBox(height: 15),

                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                isExpanded: true,
                                value: selectedGradeName,
                                decoration: const InputDecoration(
                                  labelText: "Grade Name",
                                  border: OutlineInputBorder(),
                                ),
                                items: getGradeNames()
                                    .map((name) => DropdownMenuItem<String>(
                                          value: name,
                                          child: Text(name),
                                        ))
                                    .toList(),
                                onChanged: (value) {
                                  setState(() {
                                    selectedGradeName = value!;
                                  });
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                isExpanded: true,
                                value: selectedGradeType,
                                decoration: const InputDecoration(
                                  labelText: "Grade Type",
                                  border: OutlineInputBorder(),
                                ),
                                items: getGradeTypes()
                                    .map((type) => DropdownMenuItem<String>(
                                          value: type,
                                          child: Text(type),
                                        ))
                                    .toList(),
                                onChanged: (value) {
                                  setState(() {
                                    selectedGradeType = value!;
                                  });
                                },
                              ),
                            ),
                          ],
                        ),

                        // 📊 DATA
                        section("Ready State", stockData["Ready State"] ?? [],
                            Colors.green),
                        section("One Week", stockData["One Week"] ?? [],
                            Colors.blue),
                        section("Two Weeks", stockData["Two Weeks"] ?? [],
                            Colors.orange),
                        section("Three Weeks", stockData["Three Weeks"] ?? [],
                            Colors.purple),
                        section("Unavailable", stockData["Unavailable"] ?? [],
                            Colors.red),
                      ],
                    ),
                  ),
                ),
    );
  }
}
