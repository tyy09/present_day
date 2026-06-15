class Etudiant {
  final String idEtudiant;
  final String nom;
  final String prenom;
  final String nCarteEtudiant;
  final String idFiliere;

  Etudiant({
    required this.idEtudiant,
    required this.nom,
    required this.prenom,
    required this.nCarteEtudiant,
    required this.idFiliere,
  });

  factory Etudiant.fromMap(Map<String, dynamic> map) {
    return Etudiant(
      idEtudiant: map['id_etudiant'] ?? '',
      nom: map['nom'] ?? '',
      prenom: map['prenom'] ?? '',
      nCarteEtudiant: map['n_carte_etudiant'] ?? '',
      idFiliere: map['id_filiere'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'nom': nom,
      'prenom': prenom,
      'n_carte_etudiant': nCarteEtudiant,
      'id_filiere': idFiliere,
    };
    // On n'inclut id_etudiant que s'il est non vide
    // Supabase le génère automatiquement sinon
    if (idEtudiant.isNotEmpty) {
      map['id_etudiant'] = idEtudiant;
    }
    return map;
  }

  String get nomComplet => '$prenom $nom';
}