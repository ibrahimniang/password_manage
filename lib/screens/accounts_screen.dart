import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

import '../models/password_service.dart';
import 'add_service_screen.dart';
import 'account_detail_screen.dart';

class AccountsScreen extends StatefulWidget {
  final String categoryId;
  final String categoryName;
  final String categoryIcon;

  const AccountsScreen({
    super.key,
    required this.categoryId,
    required this.categoryName,
    required this.categoryIcon,
  });

  @override
  State<AccountsScreen> createState() => _AccountsScreenState();
}

class _AccountsScreenState extends State<AccountsScreen> {
  late Box servicesBox;

  final searchController = TextEditingController();
  List<PasswordService> allAccounts = [];
  List<PasswordService> filteredAccounts = [];

  @override
  void initState() {
    super.initState();
    servicesBox = Hive.box('servicesBox');
    _loadAccounts();

    searchController.addListener(() {
      _filter(searchController.text);
    });
  }

  void _loadAccounts() {
    final data =
        servicesBox.values
            .map((e) => PasswordService.fromMap(Map<String, dynamic>.from(e)))
            .where((s) => s.categoryId == widget.categoryId)
            .toList();

    allAccounts = data;
    filteredAccounts = List.from(data);
    setState(() {});
  }

  void _filter(String query) {
    if (query.isEmpty) {
      filteredAccounts = List.from(allAccounts);
    } else {
      filteredAccounts =
          allAccounts
              .where(
                (a) => a.identifier.toLowerCase().contains(query.toLowerCase()),
              )
              .toList();
    }
    setState(() {});
  }

  Future<void> _addAccount() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (_) => AddServiceScreen(
              categoryId: widget.categoryId,
              categoryName: widget.categoryName,
            ),
      ),
    );

    if (result != null && result is PasswordService) {
      await servicesBox.add(result.toMap());
      _loadAccounts();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        title: Text(widget.categoryName),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: "Rechercher un compte...",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child:
                  filteredAccounts.isEmpty
                      ? const Center(
                        child: Text(
                          "Aucun mot de passe enregistré, cliquez sur + pour en ajouter",
                          style: TextStyle(fontSize: 16),
                          textAlign: TextAlign.center,
                        ),
                      )
                      : ListView.separated(
                        itemCount: filteredAccounts.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final account = filteredAccounts[index];

                          return InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () async {
                              final hiveIndex = servicesBox.values
                                  .toList()
                                  .indexWhere(
                                    (e) =>
                                        Map<String, dynamic>.from(
                                              e,
                                            )['identifier'] ==
                                            account.identifier &&
                                        Map<String, dynamic>.from(
                                              e,
                                            )['categoryId'] ==
                                            widget.categoryId,
                                  );

                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (_) => AccountDetailScreen(
                                        service: account,
                                        serviceIndex: hiveIndex,
                                      ),
                                ),
                              );

                              if (result == 'deleted' || result == 'updated') {
                                _loadAccounts();
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                children: [
                                  Image.asset(
                                    widget.categoryIcon,
                                    width: 36,
                                    height: 36,
                                    errorBuilder:
                                        (_, __, ___) => const Icon(
                                          Icons.lock,
                                          color: Colors.blue,
                                        ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          account.identifier,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          "••••••••",
                                          style: TextStyle(
                                            color: Colors.grey.shade600,
                                          ),
                                        ),
                                      ],
                                    ),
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
      floatingActionButton: FloatingActionButton(
        onPressed: _addAccount,
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add),
      ),
    );
  }
}
