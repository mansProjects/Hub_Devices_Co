import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hub_devices_co/constants/app_constants.dart';
import 'stock_details.dart';

class VoirStockPage extends StatelessWidget {
  const VoirStockPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.scaffoldBg,
      // La flèche retour apparaît automatiquement
      appBar: AppBar(
        centerTitle: true,
        // Icône maison au centre : retour à l'accueil admin
        title: Column(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.black, width: 2),
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              "Hub & Devices Co.",
              style: TextStyle(
                color: Colors.black,
                fontSize: 12,
                fontWeight: FontWeight.w300,
              ),
            ),
          ],
        ),
      ),
      // StreamBuilder redessine la page dès que la base change
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collection('stocks').snapshots(),
        builder: (context, resultat) {
          // Cas 1 : erreur (droits, réseau...)
          if (resultat.hasError) {
            return Center(child: Text('Erreur : ${resultat.error}'));
          }
          // Cas 2 : données pas encore arrivées
          if (!resultat.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final produits = resultat.data!.docs;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Articles',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              if (produits.isEmpty) const Text('Aucun article en stock'),

              // ICI : la ligne modifiée
              for (final produit in produits) _carte(context, produit.data()),
            ],
          );
        },
      ),
    );
  }

  // La carte d'un article
 // context d'abord, puis les données : le même ordre que dans l'appel
Widget _carte(BuildContext context, Map<String, dynamic> donnees) {
    // "?? 0" : utilise 0 si le champ n'existe pas
    final int entrees = (donnees['quantite'] ?? 0).toInt();
    final int sorties = (donnees['sorties'] ?? 0).toInt();
    final reste = entrees - sorties;

return Card(
  color: Colors.white,
  margin: const EdgeInsets.only(bottom: 12),
  // Garde l'effet du clic dans les coins arrondis
  clipBehavior: Clip.antiAlias,
  // InkWell rend toute la carte cliquable
  child: InkWell(
    onTap: () => afficherDetail(context, donnees['article']),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Le nom prend toute la place restante
          Expanded(
            child: Text(
              donnees['article'] ?? '',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          _colonne('IN', entrees, Colors.green),
          _colonne('RESTE', reste, AppConstants.primaryBlue),
          _colonne('OUT', sorties, Colors.red),
        ],
      ),
    ),
  ),
);
  }

  // Un titre avec son nombre en dessous
  Widget _colonne(String titre, int valeur, Color couleur) {
    return SizedBox(
      width: 64,
      child: Column(
        children: [
          Text(titre, style: TextStyle(color: couleur, fontSize: 12)),
          const SizedBox(height: 4),
          // padLeft ajoute un zéro devant : 7 devient 07
          Text(
            '$valeur'.padLeft(2, '0'),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
