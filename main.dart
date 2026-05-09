import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Expense Tracker',
      theme: ThemeData(primarySwatch: Colors.green),
      home: ExpenseScreen(),
    );
  }
}

class ExpenseScreen extends StatefulWidget {
  @override
  _ExpenseScreenState createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends State<ExpenseScreen> {
  List expenses = [];

  TextEditingController titleController = TextEditingController();
  TextEditingController amountController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadExpenses();
  }

  // Add Expense
  void addExpense() async {
    if (titleController.text.isEmpty || amountController.text.isEmpty) {
      return;
    }

    setState(() {
      expenses.add({
        "title": titleController.text,
        "amount": amountController.text,
      });
    });

    saveExpenses();

    titleController.clear();
    amountController.clear();
  }

  // Save Data
  void saveExpenses() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    prefs.setString("expenses", jsonEncode(expenses));
  }

  // Load Data
  void loadExpenses() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    String? data = prefs.getString("expenses");

    if (data != null) {
      setState(() {
        expenses = jsonDecode(data);
      });
    }
  }

  // Delete Expense
  void deleteExpense(int index) {
    setState(() {
      expenses.removeAt(index);
    });

    saveExpenses();
  }

  // Total Expense
  int getTotalExpense() {
    int total = 0;

    for (var item in expenses) {
      total += int.parse(item['amount']);
    }

    return total;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],

      appBar: AppBar(title: Text("Expense Tracker"), centerTitle: true),

      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            // Total Card
            Card(
              elevation: 5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      "Total Expense",
                      style: TextStyle(fontSize: 18, color: Colors.grey),
                    ),

                    SizedBox(height: 10),

                    Text(
                      "₹${getTotalExpense()}",
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 20),

            // Title Input
            TextField(
              controller: titleController,
              decoration: InputDecoration(
                labelText: "Expense Title",
                border: OutlineInputBorder(),
              ),
            ),

            SizedBox(height: 15),

            // Amount Input
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: "Amount",
                border: OutlineInputBorder(),
              ),
            ),

            SizedBox(height: 20),

            // Add Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: addExpense,
                child: Text("Add Expense", style: TextStyle(fontSize: 18)),
              ),
            ),

            SizedBox(height: 20),

            // Expense List
            Expanded(
              child: expenses.isEmpty
                  ? Center(
                      child: Text(
                        "No Expenses Added",
                        style: TextStyle(fontSize: 18),
                      ),
                    )
                  : ListView.builder(
                      itemCount: expenses.length,
                      itemBuilder: (context, index) {
                        return Card(
                          margin: EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.green,
                              child: Icon(
                                Icons.currency_rupee,
                                color: Colors.white,
                              ),
                            ),

                            title: Text(
                              expenses[index]['title'],
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),

                            subtitle: Text("Expense Item"),

                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  "₹${expenses[index]['amount']}",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.red,
                                  ),
                                ),

                                SizedBox(width: 10),

                                IconButton(
                                  icon: Icon(Icons.delete, color: Colors.red),
                                  onPressed: () {
                                    deleteExpense(index);
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
