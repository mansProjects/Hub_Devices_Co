import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hub_devices_co/constants/app_constants.dart';
import 'enregistrer_entree_page.dart';
import 'voir_stock.dart';
import 'enregistrer_sorties_page.dart';
import 'historiques_page.dart';

class StockBoard extends StatelessWidget {
  const StockBoard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.scaffoldBg,
      // Barre du haut : retour et déconnexion
      appBar: AppBar(
        centerTitle: true,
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
            // const SizedBox(height: 5),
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
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Se déconnecter',
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (!context.mounted) return;
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // Le titre
          const Text(
            'Gestion de Stock',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 32),
          // Les quatre boutons ; () {} sera remplacé par la navigation
          _bouton('Enregistrer les entrées', Icons.add_box_outlined, () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const EnregistrerEntreePage(),
              ),
            );
          }),
          _bouton('Enregistrer les sorties', Icons.outbox_outlined, () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const EnregistrerSortiePage(),
              ),
            );
          }),
          _bouton('Voir le stock', Icons.inventory_outlined, () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const VoirStockPage()),
            );
          }),

          _bouton('Historique des entrées', Icons.history, () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const HistoriquePage(
                  titre: 'Historique des entrées',
                  collection: 'entrees',
                  champPrix: 'prixAchat',
                ),
              ),
            );
          }),
          _bouton('Historique des sorties', Icons.history, () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const HistoriquePage(
                  titre: 'Historique des sorties',
                  collection: 'sorties',
                  champPrix: 'prixVente',
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  // Un seul modèle de bouton, réutilisé quatre fois
  Widget _bouton(String texte, IconData icone, VoidCallback action) {
    return Padding(
      // Espace sous chaque bouton
      padding: const EdgeInsets.only(bottom: 16),
      child: Card(
        color: Colors.white,
        // ListTile : icône, texte et flèche sur une ligne
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 14,
          ),
          leading: Icon(icone, color: AppConstants.primaryBlue),
          title: Text(texte),
          trailing: const Icon(Icons.chevron_right),
          onTap: action,
        ),
      ),
    );
  }
}
