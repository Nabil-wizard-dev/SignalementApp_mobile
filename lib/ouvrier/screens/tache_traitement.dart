import 'package:flutter/material.dart';

class TacheTraitementScreen extends StatefulWidget {
  final int tacheId;
  const TacheTraitementScreen({required this.tacheId, super.key});

  @override
  State<TacheTraitementScreen> createState() => _TacheTraitementScreenState();
}

class _TacheTraitementScreenState extends State<TacheTraitementScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _isLoading = false;

  void _validerTraitement() async {
    setState(() => _isLoading = true);
    // TODO: Appeler le service pour valider le traitement
    await Future.delayed(const Duration(seconds: 1));
    setState(() => _isLoading = false);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Traitement de la Tâche')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Comment comptez-vous traiter cette tâche ?',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _validerTraitement,
                child:
                    _isLoading
                        ? const CircularProgressIndicator()
                        : const Text('Valider'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
