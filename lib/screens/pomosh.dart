import 'package:flutter/material.dart';

class Pomosh extends StatelessWidget {
  const Pomosh({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1A1446), Color(0xFF6A2CD8)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Помощь",
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 20),

                _buildSection(
                  title: "Добро пожаловать!",
                  text:
                      "Это приложение создано для удобного управления семейным бюджетом. "
                      "Вы можете отслеживать расходы, доходы, создавать отчёты, "
                      "конвертировать валюты и управлять финансами в удобной форме.",
                ),

                const SizedBox(height: 20),

                _buildSection(
                  title: "Как начать?",
                  text:
                      "1. Зарегистрируйтесь или войдите.\n"
                      "2. Создайте свою семью, указав название и стартовый бюджет.\n"
                      "3. Добавляйте доходы и расходы.\n"
                      "4. Приложение автоматически считает баланс.",
                ),

                const SizedBox(height: 20),

                _buildSection(
                  title: "Обновление данных",
                  text:
                      "Перейдите в раздел «Обновить данные», чтобы изменить название семьи, "
                      "добавить или удалить категории расходов и доходов. После сохранения "
                      "главный экран мгновенно обновится.",
                ),

                const SizedBox(height: 20),

                _buildSection(
                  title: "Просмотр отчёта",
                  text:
                      "В разделе отчётов вы увидите:\n"
                      "• Общий бюджет\n"
                      "• Круговые диаграммы расходов и доходов\n"
                      "• Топ-3 категорий с процентами\n"
                      "• Детальный анализ финансов",
                ),

                const SizedBox(height: 20),

                _buildSection(
                  title: "Конверт валют",
                  text:
                      "Для удобства встроен конвертер популярных валют (RUB, USD, EUR, CNY, BYN). "
                      "Курсы обновлены и работают оффлайн.",
                ),

                const SizedBox(height: 20),

                _buildSection(
                  title: "Советы",
                  text:
                      "• Не забывайте сохранять изменения.\n"
                      "• Группируйте расходы по категориям.\n"
                      "• Анализируйте отчёты — это поможет оптимизировать бюджет.",
                ),

                const SizedBox(height: 40),
                const Center(
                  child: Text(
                    "Разработчики:\nЭрнест Шемет и Никита Григорьев\n(Курсовой проект)",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 14,
                    ),
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSection({required String title, required String text}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white12,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 15,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}