import 'package:flutter/material.dart';
import '../models/seance.dart';
import '../services/seance_service.dart';

class CreationSeanceScreen extends StatefulWidget {
  final String idFiliere;
  const CreationSeanceScreen({super.key, required this.idFiliere});

  @override
  State<CreationSeanceScreen> createState() => _CreationSeanceScreenState();
}

class _CreationSeanceScreenState extends State<CreationSeanceScreen> {
  final _titreCtrl = TextEditingController();
  final _heureCtrl = TextEditingController();
  final _nbHeureCtrl = TextEditingController(text: '2');
  DateTime _date = DateTime.now();
  bool _loading = false;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now().subtract(const Duration(days: 7)),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _sauvegarder() async {
    if (_titreCtrl.text.isEmpty || _heureCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Remplis tous les champs')));
      return;
    }
    setState(() => _loading = true);
    try {
      final seance = Seance(
        idSeance: '',
        titre: _titreCtrl.text.trim(),
        dateSeance: _date,
        idFiliere: widget.idFiliere,
        heureDebut: _heureCtrl.text.trim(),
        nombreHeure: int.tryParse(_nbHeureCtrl.text) ?? 2,
      );
      await SeanceService().creerSeance(seance);
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Erreur: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouvelle séance'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _titreCtrl,
              decoration: const InputDecoration(
                labelText: 'Titre de la séance',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              title: Text('${_date.day}/${_date.month}/${_date.year}'),
              subtitle: const Text('Date de la séance'),
              trailing: const Icon(Icons.calendar_today),
              onTap: _pickDate,
              tileColor: Colors.grey[100],
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _heureCtrl,
              decoration: const InputDecoration(
                labelText: 'Heure de début (ex: 08:00)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nbHeureCtrl,
              decoration: const InputDecoration(
                labelText: 'Nombre d\'heures',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : _sauvegarder,
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    padding: const EdgeInsets.symmetric(vertical: 14)),
                child: _loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Créer la séance',
                    style: TextStyle(color: Colors.white, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}