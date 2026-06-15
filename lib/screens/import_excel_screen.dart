import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:excel/excel.dart' hide Border;
import '../models/etudiant.dart';
import '../services/presence_service.dart';

class ImportExcelScreen extends StatefulWidget {
  final String idFiliere;
  const ImportExcelScreen({super.key, required this.idFiliere});

  @override
  State<ImportExcelScreen> createState() => _ImportExcelScreenState();
}

class _ImportExcelScreenState extends State<ImportExcelScreen> {
  List<Etudiant> _etudiants = [];
  bool _loading = false;
  bool _saving = false;
  String? _nomFichier;
  String? _erreur;

  Future<void> _choisirFichier() async {
    setState(() {
      _erreur = null;
      _etudiants = [];
    });

    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xlsx', 'xls'],
      withData: true, // charge les bytes directement, fonctionne sur tous les OS
    );

    if (result == null || result.files.isEmpty) return;

    setState(() => _loading = true);

    try {
      final bytes = result.files.single.bytes;
      if (bytes == null) {
        setState(() => _erreur = 'Impossible de lire le fichier.');
        return;
      }

      final excel = Excel.decodeBytes(bytes);
      final sheet = excel.tables[excel.tables.keys.first]!;
      final List<Etudiant> etudiants = [];

      // Ignorer la ligne 0 (en-têtes), lire à partir de la ligne 1
      for (int i = 1; i < sheet.rows.length; i++) {
        final row = sheet.rows[i];
        if (row.length < 3) continue;

        final nom    = row[0]?.value?.toString().trim() ?? '';
        final prenom = row[1]?.value?.toString().trim() ?? '';
        final nCarte = row[2]?.value?.toString().trim() ?? '';

        if (nom.isEmpty || prenom.isEmpty || nCarte.isEmpty) continue;

        etudiants.add(Etudiant(
          idEtudiant: '',
          nom: nom,
          prenom: prenom,
          nCarteEtudiant: nCarte,
          idFiliere: widget.idFiliere,
        ));
      }

      setState(() {
        _etudiants = etudiants;
        _nomFichier = result.files.single.name;
      });

      if (etudiants.isEmpty) {
        setState(() => _erreur = 'Aucun étudiant trouvé. Vérifie le format du fichier.');
      }
    } catch (e) {
      setState(() => _erreur = 'Erreur de lecture : vérifie que le fichier est bien .xlsx');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _importer() async {
    if (_etudiants.isEmpty) return;
    setState(() => _saving = true);
    try {
      print('=== Début import, nb étudiants: ${_etudiants.length}');
      print('=== id_filiere: ${widget.idFiliere}');
      print('=== Premier étudiant: ${_etudiants.first.toMap()}');

      final service = PresenceService();
      await service.importerEtudiants(_etudiants);
      print('=== Import réussi !');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${_etudiants.length} étudiants importés avec succès ✓'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Erreur: $e')));
    } finally {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Importer des étudiants'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Instructions
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.shade100),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.blue, size: 18),
                      SizedBox(width: 8),
                      Text('Format attendu du fichier Excel',
                          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text('Colonne A : Nom'),
                  Text('Colonne B : Prénom'),
                  Text('Colonne C : N° carte étudiant'),
                  SizedBox(height: 4),
                  Text('La première ligne (en-têtes) est ignorée.',
                      style: TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Bouton choisir fichier
            OutlinedButton.icon(
              onPressed: _loading ? null : _choisirFichier,
              icon: _loading
                  ? const SizedBox(
                  width: 16, height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.folder_open),
              label: Text(_nomFichier ?? 'Choisir un fichier Excel'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                side: const BorderSide(color: Colors.indigo),
                foregroundColor: Colors.indigo,
              ),
            ),

            // Erreur
            if (_erreur != null) ...[
              const SizedBox(height: 12),
              Text(_erreur!, style: const TextStyle(color: Colors.red, fontSize: 13)),
            ],

            const SizedBox(height: 16),

            // Aperçu liste
            if (_etudiants.isNotEmpty) ...[
              Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.green, size: 18),
                  const SizedBox(width: 6),
                  Text('${_etudiants.length} étudiants détectés',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, color: Colors.green)),
                ],
              ),
              const SizedBox(height: 10),
              Expanded(
                child: ListView.builder(
                  itemCount: _etudiants.length,
                  itemBuilder: (ctx, i) {
                    final e = _etudiants[i];
                    return ListTile(
                      dense: true,
                      leading: CircleAvatar(
                        radius: 16,
                        backgroundColor: Colors.indigo.shade50,
                        child: Text(e.prenom[0].toUpperCase(),
                            style: const TextStyle(fontSize: 13, color: Colors.indigo)),
                      ),
                      title: Text(e.nomComplet),
                      subtitle: Text(e.nCarteEtudiant,
                          style: const TextStyle(fontSize: 11)),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: _saving ? null : _importer,
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(vertical: 14)),
                icon: _saving
                    ? const SizedBox(
                    width: 18, height: 18,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Icon(Icons.upload, color: Colors.white),
                label: Text(
                  _saving ? 'Importation...' : 'Importer ${_etudiants.length} étudiants',
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}