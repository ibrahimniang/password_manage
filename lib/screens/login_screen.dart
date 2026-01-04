import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _passwordController = TextEditingController();

  late Box masterBox;
  late Box servicesBox;

  bool isHiveReady = false;
  bool isFirstLaunch = false;

  @override
  void initState() {
    super.initState();
    _initHive();
  }

  Future<void> _initHive() async {
    // Initialise Hive pour Flutter
    await Hive.initFlutter();

    // Ouvre les boxes
    masterBox = await Hive.openBox('masterBox');
    servicesBox = await Hive.openBox('servicesBox');

    // Vérifie si mot de passe maître existe
    isFirstLaunch = !masterBox.containsKey('masterPassword');

    // Indique que Hive est prêt
    setState(() {
      isHiveReady = true;
    });
  }

  void _login() {
    final enteredPassword = _passwordController.text.trim();

    if (enteredPassword.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez entrer un mot de passe")),
      );
      return;
    }

    if (isFirstLaunch) {
      // Première utilisation → créer le mot de passe maître
      masterBox.put('masterPassword', enteredPassword);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    } else {
      // Vérification mot de passe existant
      final storedPassword = masterBox.get('masterPassword');
      if (enteredPassword == storedPassword) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Mot de passe incorrect")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Si Hive n'est pas encore prêt, affiche loader
    if (!isHiveReady) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // Interface LoginScreen (design intact)
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock_outline, size: 80, color: Colors.blue),
              const SizedBox(height: 20),
              const Text(
                "Password Manager",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 40),

              // Champ mot de passe maître
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText:
                      isFirstLaunch
                          ? "Créer votre mot de passe maître"
                          : "Mot de passe maître",
                  prefixIcon: const Icon(Icons.lock),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Colors.blue, width: 2),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Bouton connexion
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _login,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    isFirstLaunch ? "Créer et continuer" : "Se connecter",
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
