import 'package:flutter/material.dart';
import '../models/etudiant.dart';
import '../services/presence_service.dart';

class StatistiquesScreen extends StatefulWidget {
  final String idFiliere;
  const StatistiquesScreen({super.key, required this.idFiliere});

  @override
  State<StatistiquesScreen> createState() => _StatistiquesScreenState();
}

class _StatistiquesScreenState extends State<StatistiquesScreen> {
  final _presenceService = PresenceService();
  List<Etudiant> _etudiants = [];
  Map<String, Map<String, dynamic>> _stats = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() => _loading = true);
    try {
      final etudiants =
      await _presenceService.getEtudiantsByFiliere(widget.idFiliere);

      final Map<String, Map<String, dynamic>> statsMap = {};
      for (var e in etudiants) {
        final stat = await _presenceService.getStatEtudiant(e.idEtudiant);
        statsMap[e.idEtudiant] = stat;
      }

      setState(() {
        _etudiants = etudiants;
        _stats = statsMap;
      });
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Erreur: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  Color _couleurTaux(int taux) {
    if (taux >= 75) return Colors.green;
    if (taux >= 50) return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistiques & Rapports'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _etudiants.isEmpty
          ? const Center(child: Text('Aucun étudiant trouvé'))
          : Column(
        children: [
          // En-tête résumé global
          _buildResume(),
          const Divider(height: 1),
          // Liste des étudiants avec leur taux
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _etudiants.length,
              itemBuilder: (ctx, i) {
                final e = _etudiants[i];
                final stat = _stats[e.idEtudiant] ??
                    {'total': 0, 'presents': 0, 'taux': 0};
                final taux = stat['taux'] as int;
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor:
                          _couleurTaux(taux).withOpacity(0.15),
                          child: Text(
                            e.prenom[0].toUpperCase(),
                            style: TextStyle(
                                color: _couleurTaux(taux),
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text(e.nomComplet,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              ClipRRect(
                                borderRadius:
                                BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: taux / 100,
                                  backgroundColor:
                                  Colors.grey.shade200,
                                  color: _couleurTaux(taux),
                                  minHeight: 6,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.end,
                          children: [
                            Text('$taux%',
                                style: TextStyle(
                                    color: _couleurTaux(taux),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16)),
                            Text(
                                '${stat['presents']}/${stat['total']}',
                                style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey)),
                          ],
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
    );
  }

  Widget _buildResume() {
    if (_stats.isEmpty) return const SizedBox.shrink();

    final taux = _stats.values.map((s) => s['taux'] as int).toList();
    final moyenne = taux.isEmpty
        ? 0
        : (taux.reduce((a, b) => a + b) / taux.length).round();
    final enDanger = taux.where((t) => t < 75).length;

    return Container(
      color: Colors.indigo.shade50,
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _StatCard(
              label: 'Présence moy.',
              value: '$moyenne%',
              color: _couleurTaux(moyenne)),
          _StatCard(
              label: 'Étudiants',
              value: '${_etudiants.length}',
              color: Colors.indigo),
          _StatCard(
              label: '< 75%',
              value: '$enDanger',
              color: enDanger > 0 ? Colors.red : Colors.green),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatCard(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: TextStyle(
                fontSize: 22, fontWeight: FontWeight.bold, color: color)),
        const SizedBox(height: 4),
        Text(label,
            style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}