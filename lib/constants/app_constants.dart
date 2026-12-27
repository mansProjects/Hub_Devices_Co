import 'package:material_ui/material_ui.dart';

class AppConstants {
  static const String appName = "Hub & Devices Co.";
  static const String whatsappNumber = "+243840513896";

  // Couleurs : Design épuré Bleu & Blanc
  static const Color primaryBlue = Color(0xFF0077B5);
  static const Color scaffoldBg = Color(0xFFF3F6F8);
  static const Color textBlack = Color(0xFF191919);
  static const Color cardWhite = Colors.white;
  // Une seule liste, pour que les entrées et les sorties utilisent les mêmes noms
  static const listeArticles = [
    'Soundcore P20i',
    'Soundcore R50i',
    'Soundcore P31i',
    'Soundcore P30i',
    'Soundcore K20i',
    'Redmi',
    'CMF',
    'JBL',
    'Sony',
    'Select 4Go',
  ];

  // Styles de texte
  static const TextStyle titleStyle = TextStyle(
    color: textBlack,
    fontSize: 18,
    fontWeight: FontWeight.bold,
  );
}
