import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hub_devices_co/constants/app_constants.dart';

class HistoriquePage extends StatelessWidget {
  // Ces trois valeurs changent selon le bouton choisi
  final String titre;
  final String collection; // 'entrees' ou 'sorties'
  final String champPrix; // 'prixAchat' ou 'prixVente'

  const HistoriquePage({
    super.key,
    required this.titre,
    required this.collection,
    required this.champPrix,
  });

  // Transforme la date Firebase en texte : 27/12/2026 à 17:05
  String _date(dynamic valeur) {
    // La date peut être vide un court instant après l'envoi
    if (valeur is! Timestamp) return 'En cours...';
    final d = valeur.toDate();
    String deux(int n) => n.toString().padLeft(2, '0');
    return '${deux(d.day)}/${deux(d.month)}/${d.year} '
        'à ${deux(d.hour)}:${deux(d.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.scaffoldBg,
      appBar: AppBar(title: Text(titre)),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        // Les opérations les plus récentes en premier
        stream: FirebaseFirestore.instance
            .collection(collection)
            .orderBy('date', descending: true)
            .snapshots(),
        builder: (context, resultat) {
          if (resultat.hasError) {
            return Center(child: Text('Erreur : ${resultat.error}'));
          }
          // Chargement
          if (!resultat.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final lignes = resultat.data!.docs;
          if (lignes.isEmpty) {
            return const Center(child: Text('Aucune opération'));
          }
          // ListView.builder ne construit que les lignes visibles
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: lignes.length,
            itemBuilder: (context, index) {
              final d = lignes[index].data();
              return Card(
                color: Colors.white,
                child: ListTile(
                  title: Text('${d['article']}  ×  ${d['quantite']}'),
                  // \$ affiche le signe dollar ; \n passe à la ligne
                  subtitle: Text(
                    '${d[champPrix]} \$ la pièce\n${_date(d['date'])}',
                  ),
                  // Le total à droite
                  trailing: Text(
                    '${d['prixTotal']} \$',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}