import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hub_devices_co/constants/app_constants.dart';

class EnregistrerSortiePage extends StatefulWidget {
  const EnregistrerSortiePage({super.key});

  @override
  State<EnregistrerSortiePage> createState() => _EnregistrerSortiePageState();
}

class _EnregistrerSortiePageState extends State<EnregistrerSortiePage> {
  String? _article;
  final _quantite = TextEditingController(text: '1');
  final _prix = TextEditingController();
  bool _envoi = false;

  @override
  void dispose() {
    _quantite.dispose();
    _prix.dispose();
    super.dispose();
  }

  void _message(String texte) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texte)));
  }

  Future<void> _enregistrer() async {
    // On fige les valeurs au moment du clic
    final article = _article;
    final nombre = int.tryParse(_quantite.text) ?? 0;
    final prix = double.tryParse(_prix.text.replaceAll(',', '.')) ?? 0;

    if (article == null || nombre <= 0 || prix <= 0) {
      _message('Choisissez un article, une quantité et un prix');
      return;
    }
    setState(() => _envoi = true);

    final base = FirebaseFirestore.instance;
    final stock = base.collection('stocks').doc(article);

    try {
      // Transaction : lit le stock puis écrit, sans conflit entre deux ventes
      final refus = await base.runTransaction<int?>((t) async {
        final donnees = (await t.get(stock)).data() ?? {};
        final int reste =
            ((donnees['quantite'] ?? 0) - (donnees['sorties'] ?? 0)).toInt();

        // Pas assez de stock : on renvoie le reste sans rien écrire
        if (nombre > reste) return reste;

        // 1. La ligne d'historique
        t.set(base.collection('sorties').doc(), {
          'article': article,
          'quantite': nombre,
          'prixVente': prix,
          'prixTotal': nombre * prix,
          'date': FieldValue.serverTimestamp(),
        });
        // 2. Le compteur OUT de l'article
        t.update(stock, {'sorties': FieldValue.increment(nombre)});
        // Si l'article n'existe pas, reste vaut 0 : on n'arrive pas ici
        return null;
      });

      if (!mounted) return;
      if (refus != null) {
        _message('Stock insuffisant : il reste $refus');
      } else {
        _message('Sortie enregistrée');
        _quantite.text = '1';
        _prix.clear();
      }
    } on FirebaseException catch (e) {
      if (mounted) _message('Erreur : ${e.code}');
    } finally {
      if (mounted) setState(() => _envoi = false);
    }
  }

  // Style commun aux champs
  InputDecoration _style(String titre) {
    return InputDecoration(
      labelText: titre,
      filled: true,
      fillColor: Colors.white,
      border: const OutlineInputBorder(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.scaffoldBg,
      appBar: AppBar(title: const Text('Enregistrer les sorties')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // Liste déroulante des articles
          DropdownButtonFormField<String>(
            initialValue: _article,
            decoration: _style('Article'),
            items: AppConstants.listeArticles
                .map((a) => DropdownMenuItem(value: a, child: Text(a)))
                .toList(),
            onChanged: (valeur) => setState(() => _article = valeur),
          ),
          const SizedBox(height: 20),
          // Prix de vente d'une pièce
          TextField(
            controller: _prix,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: _style('Prix de vente unitaire (\$)'),
          ),
          const SizedBox(height: 20),
          // Nombre de pièces vendues
          TextField(
            controller: _quantite,
            keyboardType: TextInputType.number,
            decoration: _style('Nombre de pièces'),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _envoi ? null : _enregistrer,
            style: FilledButton.styleFrom(
              backgroundColor: AppConstants.primaryBlue, // Couleur de fond
              foregroundColor: Colors.white, // Couleur du texte et de l'icône
              disabledBackgroundColor:
                  Colors.grey.shade300, // Fond si onPressed est null
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              minimumSize: const Size(
                150,
                48,
              ), // Taille minimale (largeur, hauteur)
              textStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(_envoi ? 'Enregistrement...' : 'Enregistrer'),
          ),
        ],
      ),
    );
  }
}
