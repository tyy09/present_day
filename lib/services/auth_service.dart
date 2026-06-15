import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_service.dart';
import '../models/utilisateur.dart';

class AuthService {
  final _client = SupabaseService.client;

  // Connexion avec email/mot de passe
  Future<Utilisateur?> login(String email, String password) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user == null) return null;

      // Récupérer les infos de l'utilisateur depuis la table 'utilisateur'
      final data = await _client
          .from('utilisateur')
          .select()
          .eq('id_utilisateur', response.user!.id)
          .single();

      return Utilisateur.fromMap(data);
    } catch (e) {
      throw Exception('Erreur de connexion: $e');
    }
  }

  // Récupérer l'id_filiere du responsable connecté (via table responsable_filiere)
  Future<String?> getIdFiliereResponsable(String idUtilisateur) async {
    try {
      print('=== getIdFiliereResponsable appelé avec: $idUtilisateur');
      final data = await _client
          .from('responsable_filiere')
          .select('id_filiere')
          .eq('id_utilisateur', idUtilisateur)
          .single();
      print('=== résultat: $data');
      return data['id_filiere'] as String?;
    } catch (e) {
      print('=== ERREUR getIdFiliereResponsable: $e');
      return null;
    }
  }

  // Récupérer l'id_filiere du délégué connecté (via la table etudiant)
  Future<String?> getIdFiliereDelege(String idUtilisateur) async {
    try {
      final data = await _client
          .from('etudiant')
          .select('id_filiere')
          .eq('id_utilisateur', idUtilisateur)
          .single();
      return data['id_filiere'] as String?;
    } catch (e) {
      return null;
    }
  }

  // Récupérer le profil complet de l'utilisateur connecté
  Future<Utilisateur?> getCurrentUtilisateur() async {
    if (currentUser == null) return null;
    try {
      final data = await _client
          .from('utilisateur')
          .select()
          .eq('id_utilisateur', currentUser!.id)
          .single();
      return Utilisateur.fromMap(data);
    } catch (e) {
      return null;
    }
  }

  // Déconnexion
  Future<void> logout() async {
    await _client.auth.signOut();
  }

  // Vérifier si l'utilisateur est connecté
  User? get currentUser => _client.auth.currentUser;
  bool get isLoggedIn => currentUser != null;
}