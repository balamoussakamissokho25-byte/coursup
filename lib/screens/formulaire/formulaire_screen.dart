import 'package:coursup/models/evaluation.dart';
import 'package:coursup/services/fake_evaluation_service.dart';
import 'package:material_ui/material_ui.dart';

class FormulaireScreen extends StatefulWidget {
  const FormulaireScreen({super.key});

  @override
  State<FormulaireScreen> createState() => _FormulaireScreenState();
}
// ce qu'on doit taper 
class _FormulaireScreenState extends State<FormulaireScreen> {
  final _nom = TextEditingController();
  final _matiere = TextEditingController();
  final _description = TextEditingController();
  final _salle = TextEditingController();

  TypeEvaluation _type = TypeEvaluation.devoir;
  DateTime? _date;
  TimeOfDay? _heure;

  @override
  void dispose() {
   _nom.dispose();
   super.dispose();
  }
  // choix de la date et de l'heure
  Future<void> _choisirDate() async {
    final d = await showDatePicker(context: context, firstDate: DateTime.now(),
     lastDate: DateTime(2040),
     );
     if (d != null) setState(() => _date = d);
  }
  Future<void> _choisirHeure() async {
    final h = await showTimePicker(context: context,
     initialTime: _heure ?? TimeOfDay.now(),
     );
     if (h != null) setState(() => _heure = h);
  }
  // verifier puis enregistrer
  Future<void> _enregistrer() async {
    if (_nom.text.trim().isEmpty || _date == null || _heure== null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Il faut remplir le nom, la date et l heure')),
      );
      return;
    }
    await evaluationService.ajouter(Evaluation(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: _type,
      titre: _nom.text.trim(),
      matiere: _matiere.text.trim(),
      description: _description.text.trim(),
      salle: _type == TypeEvaluation.devoir ? _salle.text.trim() : '',
      date: DateTime(_date!.year, _date!.month, _date!.day, _heure!.hour, _heure!.minute),
    )
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ajouter')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<TypeEvaluation>(
            segments: const [
               ButtonSegment(
                  value: TypeEvaluation.devoir, label: Text('Devoir')
                  ),
              ButtonSegment(
                  value: TypeEvaluation.projet, label: Text('Projet')
                  ),
            ],
            selected: {_type},
            onSelectionChanged: (s) => setState(() => _type = s.first),
          ),
          TextField(
            controller: _nom,
            decoration: const InputDecoration(labelText: 'Nom'),
          ),
          TextField(
            controller: _matiere,
            decoration: const InputDecoration(labelText: 'Matière'),
          ),TextField(
            controller: _description,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Description'),
          ),
          if (_type == TypeEvaluation.devoir)
          TextField(
            controller: _salle,
            decoration: const InputDecoration(labelText: 'Salle'),
          ),
          ListTile(
            leading: const Icon(Icons.calendar_today),
            title: Text(_date == null
                ? 'Choisir la date'
                : '${_date!.day}/${_date!.month}/${_date!.year}'
                ),
            onTap: _choisirDate,
          ),
          ListTile(
            leading: const Icon(Icons.access_time),
            title: Text(_heure == null
                ? 'Choisir l\'heure'
                : _heure!.format(context)),
            onTap: _choisirHeure,
          ),
          ElevatedButton(
            onPressed: _enregistrer,
            child: const Text('Enregistrer'),
          )
        ],
      )
    );
  }
}
