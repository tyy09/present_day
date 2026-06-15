class Presence {
  final String idSeance;
  final String idEtudiant;
  bool estPresent;

  Presence({
    required this.idSeance,
    required this.idEtudiant,
    this.estPresent = false,
  });

  factory Presence.fromMap(Map<String, dynamic> map) {
    return Presence(
      idSeance: map['id_seance'] ?? '',
      idEtudiant: map['id_etudiant'] ?? '',
      estPresent: map['est_present'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id_seance': idSeance,
      'id_etudiant': idEtudiant,
      'est_present': estPresent,
    };
  }
}