import 'package:material_ui/material_ui.dart';
import 'package:coursup/models/evaluation.dart';
import 'package:coursup/services/fake_evaluation_service.dart';
import 'package:coursup/services/planning_services.dart';

class DetailScreen extends StatefulWidget {
  const DetailScreen({super.key, required this.evaluation});
  final Evaluation evaluation;

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  Evaluation get evaluation => widget.evaluation;

  TimeOfDay get heureDebut => TimeOfDay.fromDateTime(evaluation.date);

  TimeOfDay? get heureFin => PlanningService.heuresFin[evaluation.id];

  Future<void> modifierEcheance() async {
    DateTime date = evaluation.date;
    TimeOfDay? debut = heureDebut;
    TimeOfDay? fin = heureFin;
    String? erreur;

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text("Modifier l'échéance"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    leading: const Icon(Icons.calendar_today),
                    title: const Text("Date de démarrage"),
                    subtitle: Text("${date.day}/${date.month}/${date.year}"),
                    onTap: () async {
                      final nouvelleDate = await showDatePicker(
                        context: context,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                      );

                      if (nouvelleDate != null && context.mounted) {
                        setDialogState(() {
                          date = nouvelleDate;
                        });
                      }
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.calendar_today),
                    title: const Text("Heure de début"),
                    subtitle: Text(debut?.format(context) ?? "Non définie"),
                    onTap: () async {
                      final heure = await showTimePicker(
                        context: context,
                        initialTime: debut ?? TimeOfDay.now(),
                      );

                      if (heure != null && context.mounted) {
                        setDialogState(() {
                          debut = heure;
                        });
                      }
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.access_time),
                    title: const Text("heure de fin"),
                    subtitle: Text(fin?.format(context) ?? "Non définie"),
                    onTap: () async {
                      final heure = await showTimePicker(
                        context: context,
                        initialTime: fin ?? TimeOfDay.now(),
                      );

                      if (heure != null && context.mounted) {
                        setDialogState(() {
                          fin = heure;
                        });
                      }
                    },
                  ),
                  if (erreur != null)
                    Text(erreur!, style: const TextStyle(color: Colors.red)),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text("Annuler"),
                ),
                TextButton(
                  onPressed: () async {
                    if (debut == null || fin == null) {
                      setDialogState(() {
                        erreur = "Veuillez renseigner les deux horaires.";
                      });
                      return;
                    }

                    final minutesDebut = debut!.hour * 60 + debut!.minute;
                    final minutesFin = fin!.hour * 60 + fin!.minute;

                    if (minutesFin <= minutesDebut) {
                      setDialogState(() {
                        erreur =
                            "L'heure de fin doit être après l'heure de début.";
                      });
                      return;
                    }
                    setState(() {
                      evaluation.date = DateTime(
                        date.year,
                        date.month,
                        date.day,
                        debut!.hour,
                        debut!.minute,
                      );

                      PlanningService.heuresFin[evaluation.id] = fin!;
                    });

                    await evaluationService.modifier(evaluation);

                    if (!dialogContext.mounted) return;

                    Navigator.pop(dialogContext);
                  },
                  child: const Text("Enregistrer"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> marquerTermine() async {
    evaluation.rendu = true;

    await evaluationService.modifier(evaluation);

    if (!mounted) return;

    setState(() {});
  }

  Future<void> supprimerEvaluation() async {
    final confirmation = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Supprimer l'évaluation"),
        content: const Text(
          "Voulez-vous déplacer cette évaluation vers la corbeille?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text("Annuler"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text("Oui"),
          ),
        ],
      ),
    );

    if (!mounted || confirmation != true) return;

    evaluation.supprime = true;

    await evaluationService.modifier(evaluation);

    if (!mounted) return;

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(evaluation.titre)),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 15,
            children: [
              Text(
                evaluation.type == TypeEvaluation.devoir ? "Devoir" : "Projet",
              ),
              Text("Titre: ${evaluation.titre}"),
              Text("Matière: ${evaluation.matiere}"),
              Text("Description: ${evaluation.description}"),
              Text(
                "Echéance: ${evaluation.date.day}/${evaluation.date.month}/${evaluation.date.year}",
              ),
              if (evaluation.type == TypeEvaluation.devoir)
                Text("Salle : ${evaluation.salle}"),

              Text("Heure de début : ${heureDebut.format(context)}"),
              Text(
                "Heure de fin : ${heureFin?.format(context) ?? 'Non définie'}",
              ),

              ElevatedButton.icon(
                onPressed: modifierEcheance,
                icon: const Icon(Icons.edit),
                label: const Text("Modifier l'échéance"),
              ),
              ElevatedButton.icon(
                onPressed: evaluation.rendu ? null : marquerTermine,
                icon: const Icon(Icons.check_circle_outline),
                label: Text(
                  evaluation.rendu ? "Terminé" : "Marquer comme terminé",
                ),
              ),

              ElevatedButton.icon(
                onPressed: supprimerEvaluation,
                icon: const Icon(Icons.delete_outline),
                label: const Text("Supprimer"),
                style: ElevatedButton.styleFrom(foregroundColor: Colors.red),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
