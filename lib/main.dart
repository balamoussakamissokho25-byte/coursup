import 'package:material_ui/material_ui.dart';

import 'screens/accueil/accueil_screen.dart';
import 'screens/calendrier/calendrier_screen.dart';
import 'screens/formulaire/formulaire_screen.dart';
import 'screens/parametres/parametres_screen.dart';
import 'screens/supprimes/supprimes_screen.dart';
import 'screens/termines/termines_screen.dart';
import 'theme/couleurs.dart';
import 'models/evaluation.dart';
import 'screens/detail/detail_screen.dart';

void main() => runApp(const CoursupApp());

class CoursupApp extends StatelessWidget {
  const CoursupApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Coursup',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Couleurs.bleu),
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Couleurs.bleu,
          foregroundColor: Colors.white,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Couleurs.bleu,
          foregroundColor: Colors.white,
        ),
      ),

      //Créer une autre page pour les routes
      routes: {
        '/': (_) => const AccueilScreen(),
        '/calendrier': (_) => const CalendrierScreen(),
        '/formulaire': (_) => const FormulaireScreen(),
        '/parametres': (_) => const ParametresScreen(),
        '/supprimes': (_) => const SupprimesScreen(),
        '/termines': (_) => const TerminesScreen(),
        '/detail': (context) {
          final evaluation =
              ModalRoute.of(context)!.settings.arguments as Evaluation;

          return DetailScreen(evaluation: evaluation);
        },
      },
    );
  }
}
