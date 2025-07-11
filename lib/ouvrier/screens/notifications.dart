import 'package:flutter/material.dart';

import '../../models/user.dart';

class OuvrierNotificationsScreen extends StatelessWidget {
  final User user;
  const OuvrierNotificationsScreen({required this.user, super.key});

  @override
  Widget build(BuildContext context) {
    // TODO: Afficher la liste des notifications réelles
    return Scaffold(
      body: const Center(child: Text('Aucune notification pour le moment.')),
    );
  }
}
