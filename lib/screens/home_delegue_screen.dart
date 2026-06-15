import 'package:flutter/material.dart';
import '../models/seance.dart';
import '../services/seance_service.dart';
import '../services/auth_service.dart';
import 'creation_seance_screen.dart';
import 'gestion_presence_screen.dart';
import 'splash_screen.dart';

// ─── HOME DÉLÉGUÉ ────────────────────────────────────────────────
class HomeDelegueScreen extends StatefulWidget {
  const HomeDelegueScreen({super.key});

  @override
  State<HomeDelegueScreen> createState() => _HomeDelegueScreenState();
}

class _HomeDelegueScreenState extends State<HomeDelegueScreen> {
  final _seanceService = SeanceService();
  List<Seance> _seances = [];
  bool _loading = true;

  String? _idFiliere;

  @override
  void initState() {
    super.initState();
    _loadIdFiliere();
  }

  Future<void> _loadIdFiliere() async {
    final auth = AuthService();
    final idUser = auth.currentUser?.id;
    if (idUser == null) return;
    final idFiliere = await auth.getIdFiliereDelege(idUser);
    setState(() => _idFiliere = idFiliere);
    if (idFiliere != null) _loadSeances();
  }

  Future<void> _loadSeances() async {
    if (_idFiliere == null) return;
    setState(() => _loading = true);
    try {
      final seances = await _seanceService.getSeancesByFiliere(_idFiliere!);
      setState(() => _seances = seances);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Erreur: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _logout() async {
    await AuthService().logout();
    if (!mounted) return;
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes séances'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(onPressed: _logout, icon: const Icon(Icons.logout)),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _seances.isEmpty
          ? const Center(child: Text('Aucune séance pour l\'instant'))
          : RefreshIndicator(
        onRefresh: _loadSeances,
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: _seances.length,
          itemBuilder: (ctx, i) => _SeanceCard(
            seance: _seances[i],
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    GestionPresenceScreen(seance: _seances[i]),
              ),
            ).then((_) => _loadSeances()),
          ),
        ),
      ),
      floatingActionButton: _idFiliere == null
          ? null
          : FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) =>
                  CreationSeanceScreen(idFiliere: _idFiliere!)),
        ).then((_) => _loadSeances()),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Nouvelle séance'),
      ),
    );
  }
}

class _SeanceCard extends StatelessWidget {
  final Seance seance;
  final VoidCallback onTap;
  const _SeanceCard({required this.seance, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor:
          seance.estVerrouille ? Colors.grey : Colors.indigo,
          child: Icon(
            seance.estVerrouille ? Icons.lock : Icons.class_,
            color: Colors.white,
          ),
        ),
        title: Text(seance.titre,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(
            '${seance.dateSeance.day}/${seance.dateSeance.month}/${seance.dateSeance.year} - ${seance.heureDebut}'),
        trailing: seance.estVerrouille
            ? const Chip(label: Text('Verrouillé'))
            : const Icon(Icons.arrow_forward_ios),
        onTap: seance.estVerrouille ? null : onTap,
      ),
    );
  }
}