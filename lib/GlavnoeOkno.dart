import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'database_helper.dart';
import 'dobavitsemiu.dart';

import 'screens/obnovit_dannie.dart';
import 'screens/konvert_valut.dart';
import 'screens/prosmotr_otcheta.dart';
import 'screens/onas.dart';
import 'screens/pomosh.dart';
import 'screens/profil.dart';

class GlavnoeOkno extends StatefulWidget {
  final String login;

  const GlavnoeOkno({super.key, required this.login});

  @override
  State<GlavnoeOkno> createState() => _HomePageState();
}

class _HomePageState extends State<GlavnoeOkno> {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Map<String, dynamic>? family;

  // --- Расходы ---
  List<Map<String, dynamic>> expenses = [];
  double totalExpense = 0;

  // --- Доходы ---
  List<Map<String, dynamic>> incomes = [];
  double totalIncome = 0;

  // Режим отображения: "expenses" или "income"
  String currentMode = "expenses";

  bool isLoading = true;
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => isLoading = true);

    try {
      final fam = await _dbHelper.getFamilyByUser(widget.login);

      if (fam == null) {
        setState(() {
          family = null;
          expenses = [];
          incomes = [];
          totalExpense = 0;
          totalIncome = 0;
          isLoading = false;
        });
        return;
      }

      final familyId = fam['id'] as int;

      // Загрузка расходов
      final exp = await _dbHelper.getExpenses(familyId);
      final double expTotal = exp.fold<double>(
        0,
        (sum, e) => sum + ((e['amount'] as num?)?.toDouble() ?? 0),
      );

      // Загрузка доходов
      final inc = await _dbHelper.getIncomes(familyId);
      final double incTotal = inc.fold<double>(
        0,
        (sum, e) => sum + ((e['amount'] as num?)?.toDouble() ?? 0),
      );

      setState(() {
        family = fam;
        expenses = exp;
        incomes = inc;
        totalExpense = expTotal;
        totalIncome = incTotal;
        isLoading = false;
      });
    } catch (e) {
      debugPrint("Ошибка загрузки данных: $e");
      setState(() => isLoading = false);
    }
  }

  // ░░░ Кнопка действий ░░░
  Widget _buildActionButton(IconData icon, String text) {
    return SizedBox(
      width: 140,
      height: 70,
      child: ElevatedButton(
        onPressed: () {
          if (text == 'Обновить данные') {
          Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => ObnovitDannie(login: widget.login),
  ),
).then((updated) {
  if (updated == true) {
    _loadData();
  }
});
          } else if (text == 'Конверт валют') {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => KonvertValut()),
            );
          } else if (text == 'Просмотреть отчёт') {
            Navigator.push(
              context,
           MaterialPageRoute(
  builder: (context) => ProsmotrOtcheta(login: widget.login),
),
            );
          } else if (text == 'О нас') {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => Onas()),
            );
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.greenAccent,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.black, size: 25),
            const SizedBox(height: 6),
            Text(
              text,
              style: const TextStyle(fontSize: 13, color: Colors.black),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Container(
          color: Colors.white,
          child: Column(
            children: [
              // ░░░ Хедер ░░░
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 20),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.purpleAccent, Colors.blueAccent],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: const Center(
                  child: Text(
                    'Семейный помощник',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // ░░░ Добавить семью или переключатель ░░░
              if (family == null) ...[
                SizedBox(
                  width: 250,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      final updated = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DobavitSemiu(login: widget.login),
                        ),
                      );

                      if (updated == true) _loadData();
                    },
                    icon: const Icon(Icons.family_restroom, color: Colors.black),
                    label: const Text(
                      'Добавить семью',
                      style: TextStyle(color: Colors.black, fontSize: 16),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.greenAccent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ] else ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => currentMode = "expenses"),
                            child: Container(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: currentMode == "expenses"
                                    ? Colors.pinkAccent
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                "Расходы",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => currentMode = "income"),
                            child: Container(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: currentMode == "income"
                                    ? Colors.greenAccent
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                "Доходы",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 20),

              // ░░░ Статусы ░░░
              if (isLoading)
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator(),
                )
              else if (family == null)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'У вас пока нет сохранённой семьи.\nНажмите "Добавить семью".',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.black54,
                    ),
                  ),
                )
              else ...[
                // ░░░ Название семьи ░░░
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    'Семья: ${family!['name'] ?? ""}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // ░░░ Круг расходов/доходов ░░░
                SizedBox(
                  width: 180,
                  height: 180,
                  child: (() {
                    final data =
                        currentMode == "expenses" ? expenses : incomes;
                    final total = currentMode == "expenses"
                        ? totalExpense
                        : totalIncome;

                    if (data.isEmpty) {
                      return CustomPaint(
                        painter: EmptyExpenseCirclePainter(),
                        child: Center(
                          child: Text(
                            currentMode == "expenses"
                                ? "Нет расходов"
                                : "Нет доходов",
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.black54,
                            ),
                          ),
                        ),
                      );
                    }

                    return CustomPaint(
                      painter: ExpenseCirclePainter(data),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              currentMode == "expenses"
                                  ? "Расходы"
                                  : "Доходы",
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.black54,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${total.toStringAsFixed(0)} ₽',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  })(),
                ),

                const SizedBox(height: 10),

                // ░░░ Список расходов/доходов ░░░
     Padding(
  padding: const EdgeInsets.symmetric(horizontal: 25),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: (() {
      final data = currentMode == "expenses" ? expenses : incomes;
      final total = currentMode == "expenses" ? totalExpense : totalIncome;

      if (data.isEmpty) return <Widget>[];

      final colors = [
        Colors.purple,
        Colors.blue,
        Colors.green,
        Colors.orange,
        Colors.pink,
        Colors.red,
        Colors.teal,
        Colors.amber,
      ];

      return data.asMap().entries.map((entry) {
        final i = entry.key;
        final e = entry.value;

        final double amount =
            (e['amount'] as num?)?.toDouble() ?? 0;

        final percent = total == 0 ? 0 : (amount / total) * 100;

        return Container(
          margin: const EdgeInsets.symmetric(vertical: 5),
          child: Row(
            children: [
              Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  color: colors[i % colors.length],
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  e['name'] ?? 'Без категории',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Text(
                '${amount.toStringAsFixed(0)} ₽',
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(width: 6),
              Text(
                '${percent.toStringAsFixed(1)}%',
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.black54,
                ),
              ),
            ],
          ),
        );
      }).toList();
    })(),
  ),
)
              ],

              const SizedBox(height: 30),

              // ░░░ 4 больших кнопки ░░░
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildActionButton(Icons.refresh, 'Обновить данные'),
                        _buildActionButton(
                            Icons.currency_exchange, 'Конверт валют'),
                      ],
                    ),
                    const SizedBox(height: 15),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildActionButton(
                            Icons.insert_chart_outlined, 'Просмотреть отчёт'),
                        _buildActionButton(Icons.info_outline, 'О нас'),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      // ░░░ Нижняя навигация ░░░
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.purpleAccent, Colors.blueAccent],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
        ),
        child: BottomNavigationBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedItemColor: Colors.black,
          unselectedItemColor: Colors.black54,
          currentIndex: _selectedIndex,
          onTap: (index) {
            _onItemTapped(index);

            if (index == 0) {
              _loadData();
            } else if (index == 1) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => Pomosh()),
              );
            } else if (index == 2) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => Profil(login: widget.login),
                ),
              );
            }
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: 'Главный экран',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.help_outline),
              label: 'Помощь',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              label: 'Профиль',
            ),
          ],
        ),
      ),
    );
  }
}

// ░░░ Рисовка — пустой круг расходов/доходов ░░░
class EmptyExpenseCirclePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint circlePaint = Paint()
      ..color = Colors.grey[300]!
      ..strokeWidth = 12
      ..style = PaintingStyle.stroke;

    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = size.width / 2 - 6;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi,
      false,
      circlePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// ░░░ Рисовка — круг диаграммы (доходы/расходы) ░░░
class ExpenseCirclePainter extends CustomPainter {
  final List<Map<String, dynamic>> items;

  ExpenseCirclePainter(this.items);

  @override
  void paint(Canvas canvas, Size size) {
    if (items.isEmpty) return;

    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = size.width / 2 - 10;

    final Paint bg = Paint()
      ..color = Colors.grey[300]!
      ..strokeWidth = 12
      ..style = PaintingStyle.stroke;

    canvas.drawCircle(center, radius, bg);

    final double total = items.fold<double>(
      0,
      (sum, e) => sum + ((e['amount'] as num?)?.toDouble() ?? 0),
    );

    if (total == 0) return;

    double startAngle = -math.pi / 2;

    final paint = Paint()
      ..strokeWidth = 12
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final colors = [
      Colors.purple,
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.pink,
      Colors.red,
      Colors.teal,
      Colors.amber,
    ];

    for (int i = 0; i < items.length; i++) {
      final amount = (items[i]['amount'] as num?)?.toDouble() ?? 0;
      if (amount <= 0) continue;

      final sweep = (amount / total) * 2 * math.pi;
      paint.color = colors[i % colors.length];

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweep,
        false,
        paint,
      );

      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}