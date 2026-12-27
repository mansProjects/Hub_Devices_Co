import 'package:hub_devices_co/constants/app_constants.dart';
import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'stock_board.dart';


class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  final _passwordController = TextEditingController();
  final _emailController = TextEditingController();
  String? _erreurEmail;
  String? _erreurMotDePasse;
  bool _masquerMotDePasse = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _seConnecter() async {
    debugPrint('1. Bouton cliqué');

    // trim() enlève les espaces au début et à la fin
    final email = _emailController.text.trim();
    // Forme attendue : texte@texte.texte
    final formatEmail = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

    // Un seul setState, pour afficher ou effacer les erreurs
    setState(() {
      _erreurEmail = formatEmail.hasMatch(email)
          ? null
          : 'Adresse e-mail invalide';
      _erreurMotDePasse = _passwordController.text.length < 6
          ? 'Au moins 6 caractères'
          : null;
    });

    // On s'arrête si un champ est incorrect
    if (_erreurEmail != null || _erreurMotDePasse != null) return;

    debugPrint('2. Saisies valides');

    try {
      // Firebase vérifie les identifiants
      final resultat = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: _passwordController.text,
      );
      debugPrint('3. Connexion réussie');

      // Lit la fiche admin qui porte l'UID du compte
      final fiche = await FirebaseFirestore.instance
          .collection('admins')
          .doc(resultat.user!.uid)
          .get();
      debugPrint('4. Fiche admin trouvée : ${fiche.exists}');

      // La page a pu être fermée pendant l'attente
      if (!mounted) return;

      if (fiche.exists) {
        // Ouvre le tableau de bord à la place de la connexion
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const StockBoard()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ce compte n’est pas administrateur')),
        );
      }
    } on FirebaseException catch (e) {
      debugPrint('Erreur Firebase : ${e.code}');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Échec de la connexion (${e.code})')),
      );
    } catch (e) {
      debugPrint('Erreur : $e');
    }
  }

  // Évite de répéter le même style pour les deux champs
  InputDecoration _styleChamp(String texte, IconData icone) {
    OutlineInputBorder bordure(Color couleur, double epaisseur) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: BorderSide(color: couleur, width: epaisseur),
      );
    }

    return InputDecoration(
      //place holder(hintText)
      hintText: texte,
      prefixIcon: Icon(icone),
      filled: true,
      fillColor: Colors.white,
      enabledBorder: bordure(const Color(0xFFCFDBE6), 1),
      focusedBorder: bordure(const Color(0xFF1F6FC4), 2),
      errorBorder: bordure(Colors.red, 1),
      focusedErrorBorder: bordure(Colors.red, 2),
    );
  }

  Widget _buildBoutonConnexion() {
    // Le Container dessine le dégradé derrière le bouton
    return Container(
      // Hauteur du bouton
      height: 54,
      decoration: BoxDecoration(
        color: AppConstants.primaryBlue,
        borderRadius: BorderRadius.circular(30),
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.black12,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        onPressed: _seConnecter,
        child: const Text(
          'Se connecter',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.scaffoldBg,
      appBar: AppBar(
        backgroundColor: AppConstants.primaryBlue,
        // Couleur de la flèche et du titre
        foregroundColor: Colors.white,
        title: const Text('Connexion'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(),

            const SizedBox(height: 24),

            // Champ numéro de téléphone
            // Champ adresse e-mail
            TextField(
              controller: _emailController,
              // Clavier avec le symbole @
              keyboardType: TextInputType.emailAddress,
              // La touche du clavier passe au mot de passe
              textInputAction: TextInputAction.next,
              // Pas de correction automatique sur une adresse
              autocorrect: false,
              decoration: _styleChamp(
                'Adresse e-mail',
                Icons.mail_outline,
              ).copyWith(errorText: _erreurEmail),
            ),
            const SizedBox(height: 16),

            // Champ mot de passe
            TextField(
              controller: _passwordController,
              obscureText: _masquerMotDePasse,
              textInputAction: TextInputAction.done,
              decoration: _styleChamp('Mot de passe', Icons.lock_outline)
                  .copyWith(
                    errorText: _erreurMotDePasse,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _masquerMotDePasse
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),

                      onPressed: () {
                        setState(() {
                          _masquerMotDePasse = !_masquerMotDePasse;
                        });
                      },
                    ),
                  ),
            ),
            const SizedBox(height: 24),

            // Notre bouton en dégradé (partie B)
            _buildBoutonConnexion(),

            const SizedBox(height: 8),

            // Lien discret, sous forme de texte cliquable
            TextButton(
              onPressed: () {
                // À compléter quand la page de récupération existera
              },
              child: const Text('Mot de passe oublié ?'),
            ),

            // Row place les éléments côte à côte
            Row(
              // Centre la ligne horizontalement
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Pas encore de compte ?'),
                TextButton(
                  onPressed: () {
                    // À compléter avec la page d'inscription
                  },
                  child: const Text('Créer un compte'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Container(
        height: 190,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0D3B7A), Color(0xFF45B1F2)],
          ),
        ),
        child: Stack(
          children: [
            Positioned(top: -40, right: -30, child: _buildCircle(150)),
            Positioned(bottom: -30, left: 90, child: _buildCircle(80)),
            const Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Bienvenue',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Connectez-vous pour plus de fonctionnalités ',
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // les boules transparentes derrieres
  Widget _buildCircle(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.12),
      ),
    );
  }
}
