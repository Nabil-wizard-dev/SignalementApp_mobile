import 'package:flutter/material.dart';
import 'package:ppe_mobile/ouvrier/screens/taches_list.dart';
import '../../services/auth_service.dart';
import '../../models/user.dart';
import '../ouvrier/screens/notifications.dart';
import '../ouvrier/screens/profil.dart';

class HomeOuvrierScreen extends StatefulWidget {
  final User user;
  const HomeOuvrierScreen({Key? key, required this.user}) : super(key: key);

  @override
  State<HomeOuvrierScreen> createState() => _HomeOuvrierScreenState();
}

class _HomeOuvrierScreenState extends State<HomeOuvrierScreen> {
  int _selectedIndex = 0;

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      TachesListScreen(user: widget.user),
      OuvrierNotificationsScreen(user: widget.user),
      OuvrierProfilScreen(user: widget.user),
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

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
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.assignment),
            label: 'Tâches',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications),
            label: 'Notifications',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}
