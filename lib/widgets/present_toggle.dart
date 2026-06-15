import 'package:flutter/material.dart';
import '../models/etudiant.dart';

class PresenceToggle extends StatelessWidget {
  final Etudiant etudiant;
  final bool estPresent;
  final ValueChanged<bool> onChanged;

  const PresenceToggle({
    super.key,
    required this.etudiant,
    required this.estPresent,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!estPresent),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: estPresent ? Colors.green.shade50 : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: estPresent ? Colors.green.shade200 : Colors.grey.shade200,
          ),
        ),
        child: Row(
          children: [
            // Avatar initial
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: estPresent
                    ? Colors.green.shade100
                    : Colors.grey.shade200,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: Text(
                  etudiant.prenom[0].toUpperCase(),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: estPresent ? Colors.green.shade700 : Colors.grey,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Nom + carte
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    etudiant.nomComplet,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: estPresent ? Colors.black87 : Colors.grey,
                    ),
                  ),
                  Text(
                    etudiant.nCarteEtudiant,
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ),
            ),
            // Statut texte + switch
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  estPresent ? 'Présent' : 'Absent',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color:
                    estPresent ? Colors.green.shade700 : Colors.grey,
                  ),
                ),
                Switch(
                  value: estPresent,
                  onChanged: onChanged,
                  activeColor: Colors.green,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}