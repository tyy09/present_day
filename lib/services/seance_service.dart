import 'supabase_service.dart';
import '../models/seance.dart';

class SeanceService {
  final _client = SupabaseService.client;

  // Récupérer les séances d'une filière
  Future<List<Seance>> getSeancesByFiliere(String idFiliere) async {
    try {
      final data = await _client
          .from('seance')
          .select()
          .eq('id_filiere', idFiliere)
          .order('date_seance', ascending: false);

      return (data as List).map((e) => Seance.fromMap(e)).toList();
    } catch (e) {
      throw Exception('Erreur chargement séances: $e');
    }
  }

  // Créer une nouvelle séance
  Future<void> creerSeance(Seance seance) async {
    try {
      await _client.from('seance').insert(seance.toMap());
    } catch (e) {
      throw Exception('Erreur création séance: $e');
    }
  }

  // Verrouiller une séance après appel
  Future<void> verrouillerSeance(String idSeance) async {
    try {
      await _client
          .from('seance')
          .update({'est_verrouille': true})
          .eq('id_seance', idSeance);
    } catch (e) {
      throw Exception('Erreur verrouillage: $e');
    }
  }
}