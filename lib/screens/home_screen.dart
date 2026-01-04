import 'package:flutter/material.dart';
import '../data/default_categories.dart';
import '../models/category.dart';
import 'accounts_screen.dart';
import 'add_category_screen.dart'; // 🔜 à créer juste après

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController searchController = TextEditingController();

  late List<Category> allCategories;
  late List<Category> filteredCategories;

  @override
  void initState() {
    super.initState();

    allCategories = List.from(defaultCategories);
    filteredCategories = List.from(allCategories);

    searchController.addListener(() {
      _filterCategories(searchController.text);
    });
  }

  void _filterCategories(String query) {
    if (query.trim().isEmpty) {
      filteredCategories = List.from(allCategories);
    } else {
      filteredCategories =
          allCategories.where((category) {
            return category.name.toLowerCase().contains(
                  query.toLowerCase(),
                );
          }).toList();
    }
    setState(() {});
  }

  Future<void> _addCategory() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddCategoryScreen()),
    );

    if (result != null && result is Category) {
      setState(() {
        allCategories.add(result);
        filteredCategories = List.from(allCategories);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),

      appBar: AppBar(
        title: const Text(
          "Mes services",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        backgroundColor: Colors.blue,
        elevation: 0,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // 🔍 Recherche
            TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: "Rechercher un service",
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

            // 🧱 Grille des catégories
            Expanded(
              child:
                  filteredCategories.isEmpty
                      ? const Center(
                        child: Text(
                          "Aucun service trouvé",
                          style: TextStyle(fontSize: 16),
                        ),
                      )
                      : GridView.builder(
                        itemCount: filteredCategories.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 14,
                              mainAxisSpacing: 14,
                              childAspectRatio: 1,
                            ),
                        itemBuilder: (context, index) {
                          final category = filteredCategories[index];

                          return InkWell(
                            borderRadius: BorderRadius.circular(18),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (_) => AccountsScreen(
                                        categoryId: category.id,
                                        categoryName: category.name,
                                        categoryIcon: category.iconPath,
                                      ),
                                ),
                              );
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(18),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.06),
                                    blurRadius: 10,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Image.asset(
                                    category.iconPath,
                                    width: 50,
                                    height: 50,
                                    errorBuilder: (_, __, ___) {
                                      return const Icon(
                                        Icons.apps,
                                        size: 40,
                                        color: Colors.blue,
                                      );
                                    },
                                  ),
                                  const SizedBox(height: 14),
                                  Text(
                                    category.name,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black87,
                                    ),
                                    textAlign: TextAlign.center,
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

      // ➕ Ajouter catégorie
      floatingActionButton: FloatingActionButton(
        onPressed: _addCategory,
        backgroundColor: Colors.blue,
        elevation: 6,
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }
}
