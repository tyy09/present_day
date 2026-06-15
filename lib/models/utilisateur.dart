class Utilisateur {
  final String idUtilisateur;
  final String role; // 'delegue' ou 'responsable'
  final String nom;
  final String prenom;

  Utilisateur({
    required this.idUtilisateur,
    required this.role,
    required this.nom,
    required this.prenom,
  });

  factory Utilisateur.fromMap(Map<String, dynamic> map) {
    return Utilisateur(
      idUtilisateur: map['id_utilisateur'] ?? '',
      role: map['role'] ?? '',
      nom: map['nom'] ?? '',
      prenom: map['prenom'] ?? '',
    );
  }

  bool get isDelegue => role == 'delegue';
  bool get isResponsable => role == 'responsable';
}