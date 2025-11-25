import 'package:flutter/material.dart';

class EditProfil extends StatefulWidget {
  final String username;
  final String phone;
  final String email;
  final String country;

  const EditProfil({
    super.key,
    required this.username,
    required this.phone,
    required this.email,
    required this.country,
  });

  @override
  State<EditProfil> createState() => _EditProfilState();
}

class _EditProfilState extends State<EditProfil> {
  late TextEditingController usernameC;
  late TextEditingController phoneC;
  late TextEditingController emailC;
  late TextEditingController countryC;

  @override
  void initState() {
    super.initState();
    usernameC = TextEditingController(text: widget.username);
    phoneC = TextEditingController(text: widget.phone);
    emailC = TextEditingController(text: widget.email);
    countryC = TextEditingController(text: widget.country);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Редактирование")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(controller: usernameC, decoration: const InputDecoration(labelText: "Имя")),
            TextField(controller: phoneC, decoration: const InputDecoration(labelText: "Телефон")),
            TextField(controller: emailC, decoration: const InputDecoration(labelText: "E-mail")),
            TextField(controller: countryC, decoration: const InputDecoration(labelText: "Страна")),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, {
                  "username": usernameC.text,
                  "phone": phoneC.text,
                  "email": emailC.text,
                  "country": countryC.text,
                });
              },
              child: const Text("Сохранить"),
            )
          ],
        ),
      ),
    );
  }
}