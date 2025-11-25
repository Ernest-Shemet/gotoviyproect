import 'package:flutter/material.dart';
import '../database_helper.dart';

class ProsmotrOtcheta extends StatefulWidget {
  final String login;

  const ProsmotrOtcheta({super.key, required this.login});

  @override
  State<ProsmotrOtcheta> createState() => _ProsmotrOtchetaState();
}

class _ProsmotrOtchetaState extends State<ProsmotrOtcheta> {
  final DatabaseHelper _db = DatabaseHelper();

  bool loading = true;
  int familyId = 0;

  List<Map<String, dynamic>> expenses = [];
  List<Map<String, dynamic>> incomes = [];

  double sumExp = 0;
  double sumInc = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final family = await _db.getFamilyByUser(widget.login);

    if (family == null) {
      setState(() => loading = false);
      return;
    }

    familyId = family["id"];

    expenses = await _db.getExpenses(familyId);
    incomes = await _db.getIncomes(familyId);

    sumExp = expenses.fold(0, (s, e) => s + (e["amount"] as num).toDouble());
    sumInc = incomes.fold(0, (s, e) => s + (e["amount"] as num).toDouble());

    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1A1446), Color(0xFF6A2CD8)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: loading
              ? const Center(child: CircularProgressIndicator(color: Colors.white))
              : _buildContent(),
        ),
      ),
    );
  }

  Widget _buildContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const Text(
            "Отчёт",
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 25),

          _buildBlock(
            title: "Расходы",
            color: Colors.redAccent,
            total: sumExp,
            list: expenses,
          ),

          const SizedBox(height: 20),

          _buildBlock(
            title: "Доходы",
            color: Colors.greenAccent,
            total: sumInc,
            list: incomes,
          ),
        ],
      ),
    );
  }

  Widget _buildBlock({
    required String title,
    required double total,
    required Color color,
    required List<Map<String, dynamic>> list,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF120A3A),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Text(title,
              style: TextStyle(
                color: color,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              )),
          const SizedBox(height: 10),

          Text(
            "Итого: ${total.toStringAsFixed(2)} ₽",
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),

          const SizedBox(height: 10),

          if (list.isEmpty)
            const Text(
              "Нет данных",
              style: TextStyle(color: Colors.white54),
            ),

          ...list.map((e) => ListTile(
                title: Text(
                  e["name"],
                  style: const TextStyle(color: Colors.white),
                ),
                trailing: Text(
                  "${e["amount"]} ₽",
                  style: const TextStyle(color: Colors.white),
                ),
              )),
        ],
      ),
    );
  }
}