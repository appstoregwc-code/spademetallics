import 'package:flutter/material.dart';
import 'finance_page.dart';
import 'stock_page.dart';

class AdminPage extends StatelessWidget {
  final String username;

  const AdminPage({super.key, required this.username});

  @override
  Widget build(BuildContext context) {
    // ✅ Responsive columns (important)
    int crossAxisCount = MediaQuery.of(context).size.width > 900 ? 4 : 2;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Dashboard"),
        backgroundColor: Colors.deepPurple,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Navigator.pop(context);
            },
          )
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ✅ Welcome text
            Text(
              "Welcome, $username 👋",
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            // ✅ Dashboard Grid
            Expanded(
              child: GridView.count(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 20,
                mainAxisSpacing: 20,
                children: [
                  dashboardButton(
                    context,
                    "Finance",
                    Icons.account_balance,
                    Colors.green,
                    const FinancePage(),
                  ),

                  dashboardButton(
    context,
    "Stock",
    Icons.inventory,
    Colors.teal,
    const StockPage(),
      ),

                  dashboardButton(
                    context,
                    "Settings",
                    Icons.settings,
                    Colors.orange,
                    null,
                  ),

                  dashboardButton(
                    context,
                    "Users",
                    Icons.people,
                    Colors.brown,
                    null,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget dashboardButton(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    Widget? page,
  ) {
    return InkWell(
      onTap: () {
        if (page != null) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => page),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("$title page coming soon")),
          );
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: Colors.white),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}