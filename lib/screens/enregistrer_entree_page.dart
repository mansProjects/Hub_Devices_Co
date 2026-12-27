import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hub_devices_co/constants/app_constants.dart';

class EnregistrerEntreePage extends StatefulWidget {
  const EnregistrerEntreePage({super.key});

  @override
  State<EnregistrerEntreePage> createState() => _EnregistrerEntreePageState();
}

class _EnregistrerEntreePageState extends State<EnregistrerEntreePage> {
  final _articles = AppConstants.listeArticles;

  String? _article; // l'article choisi (null au départ)
  final _quantite = TextEditingController(text: '1');
  final _prix = TextEditingController(text: '0');
  bool _envoi = false; // évite un double enregistrement

  // Convertit le texte en nombres (0 si la saisie est invalide)
  int get _nombre => int.tryParse(_quantite.text) ?? 0;
  double get _prixUnitaire =>
      double.tryParse(_prix.text.replaceAll(',', '.')) ?? 0;
  double get _total => _nombre * _prixUnitaire;

  @override
  void dispose() {
    _quantite.dispose();
    _prix.dispose();
    super.dispose();
  }

  // Affiche un message en bas de l'écran
  void _message(String texte) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texte)));
  }

  Future<void> _enregistrer() async {
    if (_article == null || _nombre <= 0 || _prixUnitaire <= 0) {
      _message('Choisissez un article, une quantité et un prix');
      return;
    }
    setState(() => _envoi = true);

    final base = FirebaseFirestore.instance;
    // batch : les deux écritures réussissent ensemble, ou aucune
    final lot = base.batch();

    // 1. La ligne d'historique (doc() crée un ID automatique)
    lot.set(base.collection('entrees').doc(), {
      'article': _article,
      'quantite': _nombre,
      'prixAchat': _prixUnitaire,
      'prixTotal': _total,
      'date': FieldValue.serverTimestamp(),
    });

    // 2. Le stock de l'article ; increment additionne à l'existant
    lot.set(base.collection('stocks').doc(_article), {
      'article': _article,
      'quantite': FieldValue.increment(_nombre),
      'totalAchat': FieldValue.increment(_total),
      'dernierPrixAchat': _prixUnitaire,
    }, SetOptions(merge: true)); // merge : garde les autres champs

    try {
      await lot.commit(); // envoie tout à Firebase
      if (!mounted) return;
      _message('Entrée enregistrée');
      _quantite.text = '1'; // prêt pour la saisie suivante
      _prix.text = '0';
    } on FirebaseException catch (e) {
      if (mounted) _message('Erreur : ${e.code}');
    } finally {
      if (mounted) setState(() => _envoi = false);
    }
  }

  // Champ avec boutons − et + ; on peut aussi taper la valeur
  Widget _compteur(String titre, TextEditingController champ) {
    void changer(int pas) {
      final actuel = double.tryParse(champ.text.replaceAll(',', '.')) ?? 0;
      final nouveau = actuel + pas;
      if (nouveau < 0) return; // pas de valeur négative
      // Retire le ".0" des nombres entiers
      setState(() => champ.text = nouveau.toString().replaceAll('.0', ''));
    }

    return TextField(
      controller: champ,
      textAlign: TextAlign.center,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      // Recalcule le total à chaque frappe
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        labelText: titre,
        filled: true,
        fillColor: Colors.white,
        border: const OutlineInputBorder(),
        prefixIcon: IconButton(
          icon: const Icon(Icons.remove),
          onPressed: () => changer(-1),
        ),
        suffixIcon: IconButton(
          icon: const Icon(Icons.add),
          onPressed: () => changer(1),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.scaffoldBg,
      appBar: AppBar(
         centerTitle: true,
        title: 
        Column(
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
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
            const Text(
            'Enregistrer les entrées',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 32),
          // La liste déroulante
          DropdownButtonFormField<String>(
            initialValue: _article,
            hint: const Text('Choisir'),
            decoration: const InputDecoration(
              labelText: 'Article',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(),
            ),
            // Transforme chaque nom en élément de la liste
            items: _articles
                .map((a) => DropdownMenuItem(value: a, child: Text(a)))
                .toList(),
            onChanged: (valeur) => setState(() => _article = valeur),
          ),
          const SizedBox(height: 20),
          _compteur('Nombre de pièces', _quantite),
          const SizedBox(height: 20),
          _compteur('Prix d’achat unitaire (\$)', _prix),
          const SizedBox(height: 20),
          // Total calculé en direct, avec 2 décimales
          Text(
            'Total : ${_total.toStringAsFixed(2)} \$',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          FilledButton(
            // null désactive le bouton pendant l'envoi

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
                borderRadius: BorderRadius.circular(
                  12,
                ), // Coins arrondis (StadiumBorder pour un effet pilule)
              ),
            ),
            child: Text(_envoi ? 'Enregistrement...' : 'Enregistrer'),
          ),
        ],
      ),
    );
  }
}
