import 'package:flutter/material.dart';
import 'database_helper.dart';

class DobavitSemiu extends StatefulWidget {
  final String login;

  const DobavitSemiu({super.key, required this.login});

  @override
  State<DobavitSemiu> createState() => _DobavitSemiuState();
}class _DobavitSemiuState extends State<DobavitSemiu> {
  final TextEditingController _familyNameController = TextEditingController();

  /// Расходы
  final List<TextEditingController> _expenseNameControllers = [
    TextEditingController()
  ];
  final List<TextEditingController> _expenseAmountControllers = [
    TextEditingController()
  ];

  /// Доходы
  final List<TextEditingController> _incomeNameControllers = [
    TextEditingController()
  ];
  final List<TextEditingController> _incomeAmountControllers = [
    TextEditingController()
  ];

  final DatabaseHelper _dbHelper = DatabaseHelper();

  /// Добавить строку расходов
  void _addExpenseField() {
    setState(() {
      _expenseNameControllers.add(TextEditingController());
      _expenseAmountControllers.add(TextEditingController());
    });
  }

  /// Добавить строку доходов
  void _addIncomeField() {
    setState(() {
      _incomeNameControllers.add(TextEditingController());
      _incomeAmountControllers.add(TextEditingController());
    });
  }  Future<void> _saveData() async {
    final familyName = _familyNameController.text.trim();

    if (familyName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Введите название семьи ❗')),
      );
      return;
    }

    // ------------------ СБОР РАСХОДОВ ------------------
    final List<Map<String, dynamic>> expenses = [];
    for (int i = 0; i < _expenseNameControllers.length; i++) {
      final name = _expenseNameControllers[i].text.trim();
      final amountText = _expenseAmountControllers[i].text.trim();

      if (name.isNotEmpty && amountText.isNotEmpty) {
        final amount = double.tryParse(amountText) ?? 0;
        expenses.add({'name': name, 'amount': amount});
      }
    }

    // ------------------ СБОР ДОХОДОВ ------------------
    final List<Map<String, dynamic>> incomes = [];
    for (int i = 0; i < _incomeNameControllers.length; i++) {
      final name = _incomeNameControllers[i].text.trim();
      final amountText = _incomeAmountControllers[i].text.trim();

      if (name.isNotEmpty && amountText.isNotEmpty) {
        final amount = double.tryParse(amountText) ?? 0;
        incomes.add({'name': name, 'amount': amount});
      }
    }

    if (expenses.isEmpty && incomes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Добавьте хотя бы один доход или расход ❗')),
      );
      return;
    }

    // Бюджет семьи = доходы - расходы
    final double totalIncome =
        incomes.fold(0, (sum, e) => sum + (e['amount'] as double));

    final double totalExpense =
        expenses.fold(0, (sum, e) => sum + (e['amount'] as double));

    final double familyBudget = totalIncome - totalExpense;

    // --------- 1) Создаём семью ---------
    final familyId = await _dbHelper.createFamily(
      widget.login,
      familyName,
      familyBudget,
    );

    // --------- 2) Сохраняем расходы ---------
    for (final e in expenses) {
      await _dbHelper.addExpense(
        familyId,
        e['name'] as String,
        e['amount'] as double,
      );
    }

    // --------- 3) Сохраняем доходы ---------
    for (final e in incomes) {
      await _dbHelper.addIncome(
        familyId,
        e['name'] as String,
        e['amount'] as double,
      );
    }

    if (!mounted) return;

    Navigator.pop(context, true);
  }  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Добавить семью',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.indigo, Colors.pinkAccent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ----------------- НАЗВАНИЕ СЕМЬИ -----------------
            const Text(
              'Название семьи:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _familyNameController,
              decoration: InputDecoration(
                hintText: 'Введите название семьи',
                filled: true,
                fillColor: Colors.blue[100],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),

            const SizedBox(height: 25),

            // ----------------- БЛОК РАСХОДОВ -----------------
            const Text(
              'Расходы:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),

            Column(
              children: List.generate(_expenseNameControllers.length, (index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _expenseNameControllers[index],
                          decoration: InputDecoration(
                            hintText: 'Категория',
                            filled: true,
                            fillColor: Colors.grey[200],
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onChanged: (value) {
                            if (index ==
                                    _expenseNameControllers.length - 1 &&
                                value.isNotEmpty) {
                              _addExpenseField();
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 100,
                        child: TextField(
                          controller: _expenseAmountControllers[index],
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            hintText: '₽',
                            filled: true,
                            fillColor: Colors.grey[200],
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),

            const SizedBox(height: 25),

            // ----------------- БЛОК ДОХОДОВ -----------------
            const Text(
              'Доходы:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),

            Column(
              children: List.generate(_incomeNameControllers.length, (index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _incomeNameControllers[index],
                          decoration: InputDecoration(
                            hintText: 'Категория дохода',
                            filled: true,
                            fillColor: Colors.green[100],
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onChanged: (value) {
                            if (index ==
                                    _incomeNameControllers.length - 1 &&
                                value.isNotEmpty) {
                              _addIncomeField();
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 100,
                        child: TextField(
                          controller: _incomeAmountControllers[index],
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            hintText: '₽',
                            filled: true,
                            fillColor: Colors.green[100],
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),

            const SizedBox(height: 30),

            // ----------------- КНОПКА СОХРАНЕНИЯ -----------------
            Center(
              child: ElevatedButton(
                onPressed: _saveData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pinkAccent,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'Сохранить семью',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}