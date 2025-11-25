import 'package:flutter/material.dart';

class KonvertValut extends StatefulWidget {
  const KonvertValut({super.key});

  @override
  State<KonvertValut> createState() => _KonvertValutState();
}

class _KonvertValutState extends State<KonvertValut> {
  final TextEditingController _fromController = TextEditingController(text: "200");
  final TextEditingController _toController = TextEditingController();

  String fromCurrency = "RUB";
  String toCurrency = "BYN";

  /// ❗ Статичные курсы (2025)
  final Map<String, double> rubRate = {
    "RUB": 1,
    "USD": 1 / 100,
    "EUR": 1 / 106,
    "CNY": 1 / 13.5,
    "BYN": 1 / 33.3,
  };

  final Map<String, double> toRub = {
    "RUB": 1,
    "USD": 100,
    "EUR": 106,
    "CNY": 13.5,
    "BYN": 33.3,
  };

 void convert() {
  final value = double.tryParse(_fromController.text) ?? 0;

  double result = value * toRub[fromCurrency]! / toRub[toCurrency]!;

  _toController.text = result.toStringAsFixed(2);
}

  void swap() {
    setState(() {
      final t = fromCurrency;
      fromCurrency = toCurrency;
      toCurrency = t;

      final v = _fromController.text;
      _fromController.text = _toController.text;
      _toController.text = v;
    });

    convert();
  }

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
          child: Column(
            children: [
              const SizedBox(height: 20),
              const Text(
                "Конверт валют",
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 40),

              _buildConverterCard(),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildConverterCard() {
    return Container(
      padding: const EdgeInsets.all(25),
      margin: const EdgeInsets.symmetric(horizontal: 25),
      decoration: BoxDecoration(
        color: const Color(0xFF120A3A),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Column(
        children: [
          _buildCurrencyRow(
            icon: _getCurrencySymbol(fromCurrency),
            controller: _fromController,
            currency: fromCurrency,
            onChangedCurrency: (v) {
              setState(() => fromCurrency = v!);
              convert();
            },
            onChangedText: (_) => convert(),
          ),

          const SizedBox(height: 25),

          GestureDetector(
            onTap: swap,
            child: const Icon(Icons.swap_vert, color: Colors.white, size: 32),
          ),

          const SizedBox(height: 25),

          _buildCurrencyRow(
            icon: _getCurrencySymbol(toCurrency),
            controller: _toController,
            currency: toCurrency,
            onChangedCurrency: (v) {
              setState(() => toCurrency = v!);
              convert();
            },
            readOnly: true,
          ),
        ],
      ),
    );
  }

  Widget _buildCurrencyRow({
    required String icon,
    required TextEditingController controller,
    required String currency,
    required ValueChanged<String?> onChangedCurrency,
    ValueChanged<String>? onChangedText,
    bool readOnly = false,
  }) {
    return Row(
      children: [
        CircleAvatar(
          radius: 24,
          backgroundColor: Colors.white24,
          child: Text(icon, style: const TextStyle(fontSize: 22, color: Colors.white)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TextField(
            controller: controller,
            readOnly: readOnly,
            onChanged: onChangedText,
            style: const TextStyle(color: Colors.white, fontSize: 18),
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white12,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: Colors.white12,
            borderRadius: BorderRadius.circular(15),
          ),
          child: DropdownButton<String>(
            value: currency,
            dropdownColor: const Color(0xFF1D164B),
            underline: const SizedBox(),
            iconEnabledColor: Colors.white,
            style: const TextStyle(color: Colors.white),
            items: ["RUB", "USD", "EUR", "CNY", "BYN"]
                .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                .toList(),
            onChanged: onChangedCurrency,
          ),
        )
      ],
    );
  }

  String _getCurrencySymbol(String c) {
    switch (c) {
      case "USD": return "\$";
      case "EUR": return "€";
      case "CNY": return "¥";
      case "BYN": return "Br";
      case "RUB": return "₽";
      default: return "?";
    }
  }
}