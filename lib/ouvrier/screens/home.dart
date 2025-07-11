import 'package:flutter/material.dart';
import 'taches_list.dart';
import 'notifications.dart';
import 'profil.dart';

class OuvrierHomeScreen extends StatefulWidget {
  final String ouvrierId;
  const OuvrierHomeScreen({required this.ouvrierId, super.key});

  @override
  State<OuvrierHomeScreen> createState() => _OuvrierHomeScreenState();
}

class _OuvrierHomeScreenState extends State<OuvrierHomeScreen> {
  int _selectedIndex = 0;

  late final List<Widget> _pages;

  get user => null;

  @override
  void initState() {
    super.initState();
    _pages = [
      TachesListScreen(ouvrierId: widget.ouvrierId, user: user,),
      OuvrierNotificationsScreen(ouvrierId: widget.ouvrierId),
      OuvrierProfilScreen(ouvrierId: widget.ouvrierId),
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
