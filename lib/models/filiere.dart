class Filiere {
  final String idFiliere;
  final String nomFiliere;

  Filiere({required this.idFiliere, required this.nomFiliere});

  factory Filiere.fromMap(Map<String, dynamic> map) {
    return Filiere(
      idFiliere: map['id_filiere'] ?? '',
      nomFiliere: map['nom_filiere'] ?? '',
    );
  }
}