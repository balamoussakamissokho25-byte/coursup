import 'package:material_ui/material_ui.dart';
import '../models/evaluation.dart';
import '../theme/couleurs.dart';

class EvaluationCarte extends StatelessWidget {
  final Evaluation evaluation;
  final VoidCallback? onTap;

  const EvaluationCarte({super.key, required this.evaluation, this.onTap});

  @override
  Widget build(BuildContext context) {
    Color fond = Colors.white;
    Color bordure = Colors.grey;

    if (evaluation.estTermine) {
      fond = Couleurs.vertClair;
      bordure = Couleurs.vert;
    } else if (evaluation.estUrgent) {
      fond = Couleurs.rougeClair;
      bordure = Couleurs.rouge;
    }

    return Card(
      color: fond,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: bordure),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        title: Text(evaluation.titre),
        subtitle: Text(evaluation.matiere),
        onTap: onTap,
      ),
    );
  }
}