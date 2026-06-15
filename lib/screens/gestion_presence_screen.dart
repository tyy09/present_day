import 'package:flutter/material.dart';
import '../models/seance.dart';
import '../models/etudiant.dart';
import '../models/presence.dart';
import '../services/presence_service.dart';
import '../services/seance_service.dart';

class GestionPresenceScreen extends StatefulWidget {
  final Seance seance;
  const GestionPresenceScreen({super.key, required this.seance});

  @override
  State<GestionPresenceScreen> createState() => _GestionPresenceScreenState();
}

class _GestionPresenceScreenState extends State<GestionPresenceScreen> {
  final _presenceService = PresenceService();
  final _seanceService = SeanceService();
  List<Etudiant> _etudiants = [];
  Map<String, bool> _presences = {}; // idEtudiant -> présent/absent
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final etudiants = await _presenceService
          .getEtudiantsByFiliere(widget.seance.idFiliere);
      final presencesExistantes = await _presenceService
          .getPresencesBySeance(widget.seance.idSeance);

      // Initialiser toutes les présences à "absent"
      final Map<String, bool> presenceMap = {
        for (var e in etudiants) e.idEtudiant: false
      };
      // Appliquer les présences déjà enregistrées
      for (var p in presencesExistantes) {
        presenceMap[p.idEtudiant] = p.estPresent;
      }

      setState(() {
        _etudiants = etudiants;
        _presences = presenceMap;
      });
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Erreur: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _enregistrer() async {
    setState(() => _saving = true);
    try {
      final presences = _presences.entries
          .map((e) => Presence(
        idSeance: widget.seance.idSeance,
        idEtudiant: e.key,
        estPresent: e.value,
      ))
          .toList();

      await _presenceService.enregistrerPresences(presences);
      // Verrouiller la séance après enregistrement
      await _seanceService.verrouillerSeance(widget.seance.idSeance);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Présences enregistrées ✓')));
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Erreur: $e')));
    } finally {
      setState(() => _saving = false);
    }
  }

  int get _nombrePresents => _presences.values.where((v) => v).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.seance.titre),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          // Résumé présents/total
          Container(
            color: Colors.indigo.shade50,
            padding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 12),
            child: Row(
              children: [
                const Icon(Icons.people, color: Colors.indigo),
                const SizedBox(width: 8),
                Text(
                  '$_nombrePresents / ${_etudiants.length} présents',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => setState(() {
                    for (var k in _presences.keys) {
                      _presences[k] = true;
                    }
                  }),
                  child: const Text('Tout cocher'),
                ),
              ],
            ),
          ),
          // Liste des étudiants
          Expanded(
            child: ListView.builder(
              itemCount: _etudiants.length,
              itemBuilder: (ctx, i) {
                final etudiant = _etudiants[i];
                final present = _presences[etudiant.idEtudiant] ?? false;
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor:
                    present ? Colors.green : Colors.grey.shade300,
                    child: Text(
                      etudiant.prenom[0].toUpperCase(),
                      style: TextStyle(
                        color: present ? Colors.white : Colors.grey,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(etudiant.nomComplet),
                  subtitle: Text(etudiant.nCarteEtudiant),
                  trailing: Switch(
                    value: present,
                    onChanged: (val) => setState(
                            () => _presences[etudiant.idEtudiant] = val),
                    activeColor: Colors.green,
                  ),
                  onTap: () => setState(() =>
                  _presences[etudiant.idEtudiant] = !present),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton.icon(
          onPressed: _saving ? null : _enregistrer,
          style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              padding: const EdgeInsets.symmetric(vertical: 14)),
          icon: _saving
              ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                  color: Colors.white, strokeWidth: 2))
              : const Icon(Icons.check, color: Colors.white),
          label: Text(
            _saving ? 'Enregistrement...' : 'Enregistrer et verrouiller',
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
        ),
      ),
    );
  }
}