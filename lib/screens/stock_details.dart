import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

// Ouvre la fiche d'un article par-dessus la page
void afficherDetail(BuildContext context, String article) {
  showDialog(
    context: context,
    builder: (context) => _FicheArticle(article: article),
  );
}

class _FicheArticle extends StatefulWidget {
  final String article;
  const _FicheArticle({required this.article});

  @override
  State<_FicheArticle> createState() => _FicheArticleState();
}

class _FicheArticleState extends State<_FicheArticle> {
  // late final : la lecture n'est lancée qu'une seule fois
  late final _donnees = Future.wait([_lire('entrees'), _lire('sorties')]);

  // Lit toutes les opérations de cet article dans une collection
  Future<QuerySnapshot<Map<String, dynamic>>> _lire(String collection) {
    return FirebaseFirestore.instance
        .collection(collection)
        .where('article', isEqualTo: widget.article)
        .get();
  }

  // Un bloc "Entrées" ou "Sorties"
  // Un bloc "Entrées" ou "Sorties"
  Widget _bloc(
    String titre,
    String libellePrix,
    Color couleur,
    QuerySnapshot<Map<String, dynamic>> resultat,
  ) {
    var pieces = 0;
    var total = 0.0;
    // Pour chaque prix, le nombre de pièces : {prix: pièces}
    final parPrix = <double, int>{};

    for (final ligne in resultat.docs) {
      final nombre = (ligne['quantite'] as num).toInt();
      final montant = (ligne['prixTotal'] as num).toDouble();
      pieces += nombre;
      total += montant;
      // Prix exact d'une pièce pour cette opération
      final prix = montant / nombre;
      parPrix[prix] = (parPrix[prix] ?? 0) + nombre;
    }

    // Évite la division par zéro
    final moyenne = pieces == 0 ? 0.0 : total / pieces;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          titre,
          style: TextStyle(
            color: couleur,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text('Pièces : $pieces'),
        const SizedBox(height: 8),
        // 1. Les prix exacts
        Text('$libellePrix (exact) :'),
        for (final e in parPrix.entries)
          Text('   ${e.value} pièce(s) à ${e.key.toStringAsFixed(2)} \$'),
        const SizedBox(height: 8),
        // 2. La moyenne
        Text('$libellePrix moyen : ${moyenne.toStringAsFixed(2)} \$'),
        Text(
          'Total : ${total.toStringAsFixed(2)} \$',
          textAlign: TextAlign.right,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      title: Text(widget.article),
      content: SizedBox(
        width: 320,
        // FutureBuilder attend la réponse de Firestore
        child: FutureBuilder(
          future: _donnees,
          builder: (context, resultat) {
            if (resultat.hasError) return const Text('Lecture impossible');
            if (!resultat.hasData) {
              return const LinearProgressIndicator();
            }
            return Column(
              // La fiche prend seulement la hauteur nécessaire
              mainAxisSize: MainAxisSize.min,
              children: [
                _bloc(
                  'Entrées',
                  'Prix unitaire',
                  Colors.green,
                  resultat.data![0],
                ),
                const Divider(height: 32), // la ligne de séparation
                _bloc(
                  'Sorties',
                  'Prix de vente',
                  Colors.red,
                  resultat.data![1],
                ),
              ],
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Fermer'),
        ),
      ],
    );
  }
}
