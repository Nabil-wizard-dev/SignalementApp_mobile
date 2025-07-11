import 'package:flutter/material.dart';
import 'package:ppe_mobile/ouvrier/screens/taches_list.dart';
import '../../services/auth_service.dart';
import '../../models/user.dart';

class HomeOuvrierScreen extends StatelessWidget {
  final User user;
  const HomeOuvrierScreen({Key? key, required this.user}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Accueil Ouvrier'),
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
            const Text('Bienvenue, Ouvrier !'),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TachesListScreen(user: user, ouvrierId: '',),
                  ),
                );
              },
              child: const Text('Voir mes tâches'),
            ),
          ],
        ),
      ),
    );
  }
}
