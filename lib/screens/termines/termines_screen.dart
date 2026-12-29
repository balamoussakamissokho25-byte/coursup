import 'package:material_ui/material_ui.dart';
import 'package:coursup/models/evaluation.dart';
import 'package:coursup/services/fake_evaluation_service.dart';
import 'package:coursup/widgets/evaluation_carte.dart';
import 'package:coursup/widgets/menu_lateral.dart';
class TerminesScreen extends StatefulWidget {
  const TerminesScreen({super.key});

  @override
  State<TerminesScreen> createState() => _TerminesScreenState();
}

class _TerminesScreenState extends State<TerminesScreen> {
  List<Evaluation> travaux = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _charger();
    }
    void _charger() {
    evaluationService.lister().then((data) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
       
        travaux = data.where((e) => (e.estTermine || e.rendu) && !e.supprime).toList();
      }
      );
    }
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Terminés')),
      drawer: const MenuLateral(),
      body:Center(
        child: _isLoading
            ? const CircularProgressIndicator()
            : travaux.isEmpty
              ? const Text('Aucun travail terminé')
              : ListView.builder(
                itemCount: travaux.length,
                itemBuilder: (context, index) {
                  final travail = travaux[index];
                  return EvaluationCarte(
                    evaluation: travail,
                    onTap: () async {
                      await Navigator.pushNamed(
                        context,
                        '/detail',
                        arguments: travail,
                      );
                      _charger();
                    },
                  );
                },
              ),
      ),
    );
  }
}
