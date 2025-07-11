import 'package:flutter/material.dart';
import '../../services/auth_service.dart';

class HomeCitoyenScreen extends StatelessWidget {
  const HomeCitoyenScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Accueil Citoyen'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await AuthService.logout();
              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Bienvenue, Citoyen !'),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, '/signalement_list');
              },
              child: const Text('Voir mes signalements'),
            ),
          ],
        ),
      ),
    );
  }
}
