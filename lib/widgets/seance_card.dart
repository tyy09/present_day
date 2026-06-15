import 'package:flutter/material.dart';
import '../models/seance.dart';

class SeanceCard extends StatelessWidget {
  final Seance seance;
  final VoidCallback? onTap;

  const SeanceCard({super.key, required this.seance, this.onTap});

  @override
  Widget build(BuildContext context) {
    final verrouille = seance.estVerrouille;
    final date = seance.dateSeance;
    final dateStr = '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: verrouille ? Colors.grey.shade300 : Colors.indigo.shade100,
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: verrouille ? null : onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // Icône statut
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: verrouille
                      ? Colors.grey.shade100
                      : Colors.indigo.shade50,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  verrouille ? Icons.lock_outline : Icons.class_outlined,
                  color: verrouille ? Colors.grey : Colors.indigo,
                ),
              ),
              const SizedBox(width: 12),
              // Infos séance
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      seance.titre,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: verrouille ? Colors.grey : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.calendar_today,
                            size: 13, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(dateStr,
                            style: const TextStyle(
                                fontSize: 12, color: Colors.grey)),
                        const SizedBox(width: 12),
                        const Icon(Icons.access_time,
                            size: 13, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(seance.heureDebut,
                            style: const TextStyle(
                                fontSize: 12, color: Colors.grey)),
                        const SizedBox(width: 12),
                        Text('${seance.nombreHeure}h',
                            style: const TextStyle(
                                fontSize: 12, color: Colors.grey)),
                      ],
                    ),
                  ],
                ),
              ),
              // Badge verrouillé / flèche
              if (verrouille)
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text('Verrouillé',
                      style: TextStyle(fontSize: 11, color: Colors.grey)),
                )
              else
                const Icon(Icons.arrow_forward_ios,
                    size: 14, color: Colors.indigo),
            ],
          ),
        ),
      ),
    );
  }
}