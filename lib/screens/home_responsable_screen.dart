import 'package:flutter/material.dart';
import '../models/seance.dart';
import '../services/seance_service.dart';
import '../services/presence_service.dart';
import '../services/auth_service.dart';
import 'statistiques_screen.dart';
import 'creation_seance_screen.dart';
import 'import_excel_screen.dart';
import 'splash_screen.dart';

class HomResponsableScreen extends StatefulWidget {
  final String idFiliere;
  const HomResponsableScreen({super.key, required this.idFiliere});

  @override
  State<HomResponsableScreen> createState() => _HomResponsableScreenState();
}

class _HomResponsableScreenState extends State<HomResponsableScreen> {
  final _seanceService = SeanceService();
  final _presenceService = PresenceService();

  List<Seance> _seances = [];
  int _totalEtudiants = 0;
  int _seancesVerrouillees = 0;
  double _tauxMoyen = 0;
  bool _loading = true;
  String _idFiliere = '';

  @override
  void initState() {
    super.initState();
    _idFiliere = widget.idFiliere;
    if (_idFiliere.isEmpty) {
      _loadIdFiliere();
    } else {
      _loadData();
    }
  }

  Future<void> _loadIdFiliere() async {
    final auth = AuthService();
    final idUser = auth.currentUser?.id;
    print('=== RESPONSABLE idUser: $idUser');
    if (idUser == null) return;
    final idFiliere = await auth.getIdFiliereResponsable(idUser);
    print('=== RESPONSABLE idFiliere: $idFiliere');
    if (idFiliere != null) {
      setState(() => _idFiliere = idFiliere);
      _loadData();
    } else {
      print('=== idFiliere NULL — vérifie la table responsable_filiere');
      setState(() => _loading = false);
    }
  }

  Future<void> _loadData() async {
    if (_idFiliere.isEmpty) return;
    setState(() => _loading = true);
    try {
      final seances =
      await _seanceService.getSeancesByFiliere(_idFiliere);
      final etudiants =
      await _presenceService.getEtudiantsByFiliere(_idFiliere);

      // Calculer le taux moyen de présence
      double totalTaux = 0;
      for (var e in etudiants) {
        final stat = await _presenceService.getStatEtudiant(e.idEtudiant);
        totalTaux += (stat['taux'] as int);
      }
      final moyenne =
      etudiants.isNotEmpty ? totalTaux / etudiants.length : 0.0;

      setState(() {
        _seances = seances;
        _totalEtudiants = etudiants.length;
        _seancesVerrouillees =
            seances.where((s) => s.estVerrouille).length;
        _tauxMoyen = moyenne;
      });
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
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('Tableau de bord'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(onPressed: _logout, icon: const Icon(Icons.logout)),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: _loadData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Cartes statistiques
              const Text('Vue d\'ensemble',
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _KpiCard(
                      label: 'Étudiants',
                      value: '$_totalEtudiants',
                      icon: Icons.people,
                      color: Colors.indigo,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _KpiCard(
                      label: 'Séances',
                      value: '${_seances.length}',
                      icon: Icons.class_,
                      color: Colors.blue,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _KpiCard(
                      label: 'Taux moyen',
                      value: '${_tauxMoyen.round()}%',
                      icon: Icons.bar_chart,
                      color: _tauxMoyen >= 75
                          ? Colors.green
                          : Colors.orange,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _KpiCard(
                      label: 'Verrouillées',
                      value: '$_seancesVerrouillees',
                      icon: Icons.lock,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Raccourcis actions
              const Text('Actions rapides',
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _ActionCard(
                      label: 'Nouvelle séance',
                      icon: Icons.add_circle_outline,
                      color: Colors.indigo,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CreationSeanceScreen(
                              idFiliere: _idFiliere),
                        ),
                      ).then((_) => _loadData()),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _ActionCard(
                      label: 'Statistiques',
                      icon: Icons.insert_chart_outlined,
                      color: Colors.teal,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => StatistiquesScreen(
                              idFiliere: _idFiliere),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _ActionCard(
                label: 'Importer des étudiants (Excel)',
                icon: Icons.upload_file,
                color: Colors.green,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ImportExcelScreen(
                        idFiliere: _idFiliere),
                  ),
                ).then((_) => _loadData()),
              ),
              const SizedBox(height: 24),

              // Dernières séances
              const Text('Dernières séances',
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              if (_seances.isEmpty)
                const Center(child: Text('Aucune séance créée'))
              else
                ..._seances.take(5).map((s) => _SeanceResume(seance: s)),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── KPI Card ────────────────────────────────────────────────────
class _KpiCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _KpiCard(
      {required this.label,
        required this.value,
        required this.icon,
        required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value,
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: color)),
              Text(label,
                  style:
                  const TextStyle(fontSize: 11, color: Colors.grey)),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Action Card ─────────────────────────────────────────────────
class _ActionCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard(
      {required this.label,
        required this.icon,
        required this.color,
        required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 10),
            Expanded(
              child: Text(label,
                  style: TextStyle(
                      fontWeight: FontWeight.w600, color: color)),
            ),
            Icon(Icons.arrow_forward_ios, size: 12, color: color),
          ],
        ),
      ),
    );
  }
}

// ─── Séance résumé ───────────────────────────────────────────────
class _SeanceResume extends StatelessWidget {
  final Seance seance;
  const _SeanceResume({required this.seance});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Icon(
            seance.estVerrouille ? Icons.lock : Icons.class_,
            color: seance.estVerrouille ? Colors.grey : Colors.indigo,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(seance.titre,
                style: const TextStyle(fontWeight: FontWeight.w500)),
          ),
          Text(
            '${seance.dateSeance.day}/${seance.dateSeance.month}',
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }
}