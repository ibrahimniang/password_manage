import 'package:flutter/material.dart';
import '../models/password_service.dart';

class AddServiceScreen extends StatefulWidget {
  final String categoryId;
  final String categoryName;
  final PasswordService? serviceToEdit; // 🔹 optionnel pour édition

  const AddServiceScreen({
    super.key,
    required this.categoryId,
    required this.categoryName,
    this.serviceToEdit,
  });

  @override
  State<AddServiceScreen> createState() => _AddServiceScreenState();
}

class _AddServiceScreenState extends State<AddServiceScreen> {
  final identifierController = TextEditingController();
  final passwordController = TextEditingController();
  final noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.serviceToEdit != null) {
      identifierController.text = widget.serviceToEdit!.identifier;
      passwordController.text = widget.serviceToEdit!.password;
      noteController.text = widget.serviceToEdit!.note ?? '';
    }
  }

  void _save() {
    if (identifierController.text.trim().isEmpty ||
        passwordController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Veuillez remplir les champs obligatoires"),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final service = PasswordService(
      id:
          widget.serviceToEdit?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      categoryId: widget.categoryId,
      serviceName: widget.categoryName,
      identifier: identifierController.text.trim(),
      password: passwordController.text,
      note:
          noteController.text.trim().isEmpty
              ? null
              : noteController.text.trim(),
    );

    Navigator.pop(context, service);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.serviceToEdit != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        title: Text(
          isEditing
              ? "Modifier ${widget.categoryName}"
              : "Ajouter ${widget.categoryName}",
        ),
        centerTitle: true,
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _field("Identifiant", Icons.person, identifierController),
            const SizedBox(height: 16),
            _field(
              "Mot de passe",
              Icons.lock,
              passwordController,
              obscure: true,
            ),
            const SizedBox(height: 16),
            _field("Note (optionnelle)", Icons.note, noteController),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  isEditing ? "Mettre à jour" : "Enregistrer",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    String hint,
    IconData icon,
    TextEditingController controller, {
    bool obscure = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
