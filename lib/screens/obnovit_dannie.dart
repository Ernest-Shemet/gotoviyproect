import 'package:flutter/material.dart';
import '../database_helper.dart';

class ObnovitDannie extends StatefulWidget {
  final String login;

  const ObnovitDannie({super.key, required this.login});

  @override
  State<ObnovitDannie> createState() => _ObnovitDannieState();
}

class _ObnovitDannieState extends State<ObnovitDannie> {
  final DatabaseHelper _db = DatabaseHelper();

  bool _loading = true;
  bool _noFamily = false;

  int _familyId = 0;
  double _familyBudget = 0;

  final TextEditingController _familyNameController = TextEditingController();

  List<Map<String, dynamic>> _expenses = [];
  List<Map<String, dynamic>> _incomes = [];

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    setState(() {
      _loading = true;
      _noFamily = false;
    });

    final family = await _db.getFamilyByUser(widget.login);

    if (family == null) {
      setState(() {
        _noFamily = true;
        _loading = false;
      });
      return;
    }

    _familyId = family['id'] as int;
    _familyBudget = (family['total_budget'] as num?)?.toDouble() ?? 0.0;
    _familyNameController.text = (family['name'] ?? '').toString();

    _expenses = await _db.getExpenses(_familyId);
    _incomes = await _db.getIncomes(_familyId);

    setState(() => _loading = false);
  }

  // -------------------- Добавление строк --------------------

  void _addExpenseRow() {
    setState(() {
      _expenses = List.from(_expenses)
        ..add({'id': null, 'family_id': _familyId, 'name': '', 'amount': 0.0});
    });
  }

  void _addIncomeRow() {
    setState(() {
      _incomes = List.from(_incomes)
        ..add({'id': null, 'family_id': _familyId, 'name': '', 'amount': 0.0});
    });
  }

  // -------------------- Удаление строк --------------------

  Future<void> _deleteExpense(int index) async {
    final item = _expenses[index];
    final id = item['id'];

    if (id != null) await _db.deleteExpense(id);

    setState(() {
      _expenses = List.from(_expenses)..removeAt(index);
    });
  }

  Future<void> _deleteIncome(int index) async {
    final item = _incomes[index];
    final id = item['id'];

    if (id != null) await _db.deleteIncome(id);

    setState(() {
      _incomes = List.from(_incomes)..removeAt(index);
    });
  }

  // -------------------- Сохранение --------------------

  Future<void> _saveAll() async {
    final name = _familyNameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Введите название семьи')),
      );
      return;
    }

    double totalExpenses = 0;
    double totalIncomes = 0;

    for (final e in _expenses) {
      if ((e['name'] as String).trim().isEmpty) continue;
      totalExpenses += (e['amount'] as num).toDouble();
    }

    for (final i in _incomes) {
      if ((i['name'] as String).trim().isEmpty) continue;
      totalIncomes += (i['amount'] as num).toDouble();
    }

    _familyBudget = totalIncomes - totalExpenses;

    await _db.updateFamily(_familyId, name, _familyBudget);

    for (final e in _expenses) {
      final id = e['id'] as int?;
      final name = (e['name'] ?? '').toString().trim();
      final amount = (e['amount'] as num?)?.toDouble() ?? 0;
      if (name.isEmpty) continue;

      if (id == null) {
        await _db.addExpense(_familyId, name, amount);
      } else {
        await _db.updateExpense(id, name, amount);
      }
    }

    for (final i in _incomes) {
      final id = i['id'] as int?;
      final name = (i['name'] ?? '').toString().trim();
      final amount = (i['amount'] as num?)?.toDouble() ?? 0;
      if (name.isEmpty) continue;

      if (id == null) {
        await _db.addIncome(_familyId, name, amount);
      } else {
        await _db.updateIncome(id, name, amount);
      }
    }

    Navigator.pop(context, true);
  }

  // -------------------- UI --------------------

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
          child: _loading
              ? const Center(child: CircularProgressIndicator(color: Colors.white))
              : _noFamily
                  ? _buildNoFamily()
                  : _buildContent(),
        ),
      ),
    );
  }

  Widget _buildNoFamily() {
    return Center(
      child: Text(
        "Сначала создайте семью",
        style: TextStyle(color: Colors.white, fontSize: 18),
      ),
    );
  }

  Widget _buildContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 10),
          const Text(
            'Обновить данные семьи',
            style: TextStyle(fontSize: 22, color: Colors.white, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),

          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFF120A3A),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildFamilyInfo(),
                const SizedBox(height: 20),

                _buildSectionHeader(
                  title: "Расходы",
                  onAdd: _addExpenseRow,
                  icon: Icons.add_circle_outline,
                  color: Colors.redAccent,
                ),
                const SizedBox(height: 10),
                ..._buildEditorList(_expenses, true),

                const SizedBox(height: 20),
                _buildSectionHeader(
                  title: "Доходы",
                  onAdd: _addIncomeRow,
                  icon: Icons.add_circle_outline,
                  color: Colors.greenAccent,
                ),
                const SizedBox(height: 10),
                ..._buildEditorList(_incomes, false),
              ],
            ),
          ),

          const SizedBox(height: 25),

          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white12,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              "Текущий бюджет: ${_familyBudget.toStringAsFixed(0)} ₽",
              style: const TextStyle(color: Colors.white, fontSize: 18),
            ),
          ),

          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _saveAll,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.greenAccent,
                foregroundColor: Colors.black,
              ),
              child: const Text("Сохранить изменения"),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFamilyInfo() {
    return TextField(
      controller: _familyNameController,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: "Название семьи",
        labelStyle: const TextStyle(color: Colors.white70),
        filled: true,
        fillColor: Colors.white12,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required VoidCallback onAdd,
    required IconData icon,
    required Color color,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
        ),
        IconButton(
          icon: Icon(icon, color: color, size: 28),
          onPressed: onAdd,
        ),
      ],
    );
  }

  List<Widget> _buildEditorList(List<Map<String, dynamic>> list, bool isExpense) {
    return List.generate(list.length, (index) {
      final item = list[index];
      return _buildRowEditor(
        map: item,
        onDelete: () => isExpense ? _deleteExpense(index) : _deleteIncome(index),
      );
    });
  }

  Widget _buildRowEditor({
    required Map<String, dynamic> map,
    required VoidCallback onDelete,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white12,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: TextFormField(
              initialValue: map['name'],
              style: const TextStyle(color: Colors.white),
              onChanged: (v) => map['name'] = v,
              decoration: InputDecoration(
                hintText: "Название",
                hintStyle: const TextStyle(color: Colors.white54),
                filled: true,
                fillColor: Colors.white10,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: TextFormField(
              initialValue: map['amount'].toString(),
              style: const TextStyle(color: Colors.white),
              keyboardType: TextInputType.number,
              onChanged: (v) => map['amount'] = double.tryParse(v.replaceAll(',', '.')) ?? 0,
              decoration: InputDecoration(
                hintText: "₽",
                hintStyle: const TextStyle(color: Colors.white54),
                filled: true,
                fillColor: Colors.white10,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
          IconButton(
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
          )
        ],
      ),
    );
  }
}