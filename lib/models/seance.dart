class Seance {
  final String idSeance;
  final String titre;
  final DateTime dateSeance;
  final String idFiliere;
  final String heureDebut;
  final int nombreHeure;
  final bool estVerrouille;

  Seance({
    required this.idSeance,
    required this.titre,
    required this.dateSeance,
    required this.idFiliere,
    required this.heureDebut,
    required this.nombreHeure,
    this.estVerrouille = false,
  });

  factory Seance.fromMap(Map<String, dynamic> map) {
    return Seance(
      idSeance: map['id_seance'] ?? '',
      titre: map['titre'] ?? '',
      dateSeance: DateTime.parse(map['date_seance']),
      idFiliere: map['id_filiere'] ?? '',
      heureDebut: map['heure_debut'] ?? '',
      nombreHeure: map['nombre_heure'] ?? 0,
      estVerrouille: map['est_verrouille'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'titre': titre,
      'date_seance': dateSeance.toIso8601String(),
      'id_filiere': idFiliere,
      'heure_debut': heureDebut,
      'nombre_heure': nombreHeure,
      'est_verrouille': estVerrouille,
    };
  }
}