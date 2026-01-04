import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/password_service.dart';
import 'add_service_screen.dart';

class AccountDetailScreen extends StatefulWidget {
  final PasswordService service;
  final int serviceIndex; // pour supprimer ou mettre à jour dans Hive

  const AccountDetailScreen({
    super.key,
    required this.service,
    required this.serviceIndex,
  });

  @override
  State<AccountDetailScreen> createState() => _AccountDetailScreenState();
}

class _AccountDetailScreenState extends State<AccountDetailScreen> {
  bool showPassword = false;
  late Box servicesBox;

  @override
  void initState() {
    super.initState();
    servicesBox = Hive.box('servicesBox');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        title: const Text("Détails du compte"),
        backgroundColor: Colors.blue,
        actions: [
          Tooltip(
            message: "Supprimer ce compte",
            waitDuration: const Duration(milliseconds: 400),
            child: IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _confirmDelete,
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _infoCard(
              icon: Icons.person,
              label: "Identifiant",
              value: widget.service.identifier,
              copy: true,
            ),
            const SizedBox(height: 16),
            _infoCard(
              icon: Icons.lock,
              label: "Mot de passe",
              value: showPassword ? widget.service.password : "••••••••••",
              trailing: IconButton(
                icon: Icon(
                  showPassword ? Icons.visibility_off : Icons.visibility,
                ),
                onPressed: () {
                  setState(() {
                    showPassword = !showPassword;
                  });
                },
              ),
              copy: true,
            ),
            if (widget.service.note != null) ...[
              const SizedBox(height: 16),
              _infoCard(
                icon: Icons.note,
                label: "Note",
                value: widget.service.note!,
              ),
            ],
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.edit),
                label: const Text("Modifier", style: TextStyle(fontSize: 18)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: _editAccount,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoCard({
    required IconData icon,
    required String label,
    required String value,
    Widget? trailing,
    bool copy = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.blue),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          if (copy)
            IconButton(
              tooltip: "Copier",
              icon: const Icon(Icons.copy, size: 20),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("$label copié"),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ),
          if (trailing != null) trailing,
        ],
      ),
    );
  }

  void _editAccount() async {
    final updatedService = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddServiceScreen(
          categoryId: widget.service.categoryId,
          categoryName: widget.service.serviceName,
          serviceToEdit: widget.service, // 🔹 pré-remplissage
        ),
      ),
    );

    if (updatedService != null && updatedService is PasswordService) {
      await servicesBox.putAt(widget.serviceIndex, updatedService.toMap());
      Navigator.pop(context, 'updated');
    }
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Supprimer"),
        content: const Text(
          "Voulez-vous vraiment supprimer ce mot de passe ?",
        ),
        actions: [
          TextButton(
            child: const Text("Annuler"),
            onPressed: () => Navigator.pop(context),
          ),
          TextButton(
            child: const Text(
              "Supprimer",
              style: TextStyle(color: Colors.red),
            ),
            onPressed: () {
              Navigator.pop(context);
              servicesBox.deleteAt(widget.serviceIndex);
              Navigator.pop(context, 'deleted');
            },
          ),
        ],
      ),
    );
  }
}
