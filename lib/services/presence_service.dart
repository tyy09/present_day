import 'supabase_service.dart';
import '../models/presence.dart';
import '../models/etudiant.dart';

class PresenceService {
  final _client = SupabaseService.client;

  // Récupérer les étudiants d'une filière
  Future<List<Etudiant>> getEtudiantsByFiliere(String idFiliere) async {
    try {
      final data = await _client
          .from('etudiant')
          .select()
          .eq('id_filiere', idFiliere)
          .order('nom');

      return (data as List).map((e) => Etudiant.fromMap(e)).toList();
    } catch (e) {
      throw Exception('Erreur chargement étudiants: $e');
    }
  }

  // Enregistrer la liste des présences d'une séance
  Future<void> enregistrerPresences(List<Presence> presences) async {
    try {
      final data = presences.map((p) => p.toMap()).toList();
      // upsert = insère ou met à jour si ça existe déjà
      await _client.from('presence').upsert(data);
    } catch (e) {
      throw Exception('Erreur enregistrement présences: $e');
    }
  }

  // Récupérer les présences d'une séance
  Future<List<Presence>> getPresencesBySeance(String idSeance) async {
    try {
      final data = await _client
          .from('presence')
          .select()
          .eq('id_seance', idSeance);

      return (data as List).map((e) => Presence.fromMap(e)).toList();
    } catch (e) {
      throw Exception('Erreur chargement présences: $e');
    }
  }

  // Importer une liste d'étudiants depuis Excel
  Future<void> importerEtudiants(List<Etudiant> etudiants) async {
    try {
      final data = etudiants.map((e) => e.toMap()).toList();
      // upsert sur n_carte_etudiant pour éviter les doublons
      await _client.from('etudiant').upsert(
        data,
        onConflict: 'n_carte_etudiant',
      );
    } catch (e) {
      throw Exception('Erreur import étudiants: $e');
    }
  }

  // Calculer les statistiques de présence d'un étudiant
  Future<Map<String, dynamic>> getStatEtudiant(String idEtudiant) async {
    try {
      final data = await _client
          .from('presence')
          .select()
          .eq('id_etudiant', idEtudiant);

      final total = data.length;
      final presents = data.where((p) => p['est_present'] == true).length;
      final taux = total > 0 ? (presents / total * 100).round() : 0;

      return {'total': total, 'presents': presents, 'taux': taux};
    } catch (e) {
      throw Exception('Erreur statistiques: $e');
    }
  }
}