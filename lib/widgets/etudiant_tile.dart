import 'package:flutter/material.dart';
import '../models/etudiant.dart';

class EtudiantTile extends StatelessWidget {
  final Etudiant etudiant;
  final VoidCallback? onTap;
  final Widget? trailing;

  const EtudiantTile({
    super.key,
    required this.etudiant,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: Colors.indigo.shade100,
        child: Text(
          etudiant.prenom[0].toUpperCase(),
          style: const TextStyle(
            color: Colors.indigo,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      title: Text(
        etudiant.nomComplet,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        etudiant.nCarteEtudiant,
        style: const TextStyle(fontSize: 12, color: Colors.grey),
      ),
      trailing: trailing,
    );
  }
}