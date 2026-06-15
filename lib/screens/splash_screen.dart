import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'home_delegue_screen.dart';
import 'home_responsable_screen.dart';

// ─── SPLASH SCREEN ───────────────────────────────────────────────
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigate();
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(seconds: 10));
    if (!mounted) return;
    final auth = AuthService();
    if (auth.isLoggedIn) {
      // Récupérer le profil pour connaître le rôle
      final utilisateur = await auth.getCurrentUtilisateur();
      if (!mounted) return;
      if (utilisateur != null && utilisateur.isResponsable) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const HomResponsableScreen(idFiliere: ''),
          ),
        );
      } else {
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (_) => const HomeDelegueScreen()));
      }
    } else {
      Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (_) => const LoginScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.indigo,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.school, size: 80, color: Colors.white),
            SizedBox(height: 16),
            Text('Gestion des Présences',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text('Chargement...', style: TextStyle(color: Colors.white70)),
          ],
        ),
      ),
    );
  }
}

// ─── LOGIN SCREEN ────────────────────────────────────────────────
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _loading = false;
  String? _error;

  Future<void> _login() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final auth = AuthService();
      final user = await auth.login(_emailCtrl.text.trim(), _passCtrl.text);
      if (!mounted) return;
      if (user != null) {
        if (user.isResponsable) {
          // Responsable → tableau de bord
          // id_filiere géré directement dans HomResponsableScreen
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => HomResponsableScreen(
                idFiliere: '', // sera chargé dans l'écran
              ),
            ),
          );
        } else {
          // Délégué → écran des séances
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const HomeDelegueScreen()),
          );
        }
      }
    } catch (e) {
      setState(() => _error = 'Email ou mot de passe incorrect');
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.school, size: 60, color: Colors.indigo),
              const SizedBox(height: 24),
              const Text('Connexion',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 32),
              TextField(
                controller: _emailCtrl,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _passCtrl,
                decoration: const InputDecoration(
                  labelText: 'Mot de passe',
                  prefixIcon: Icon(Icons.lock),
                  border: OutlineInputBorder(),
                ),
                obscureText: true,
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(_error!, style: const TextStyle(color: Colors.red)),
              ],
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _loading ? null : _login,
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    padding: const EdgeInsets.symmetric(vertical: 14)),
                child: _loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Se connecter',
                    style: TextStyle(color: Colors.white, fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}