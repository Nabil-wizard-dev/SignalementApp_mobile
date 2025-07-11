import 'package:flutter/material.dart';

class OuvrierNotificationsScreen extends StatelessWidget {
  final String ouvrierId;
  const OuvrierNotificationsScreen({required this.ouvrierId, super.key});

  @override
  Widget build(BuildContext context) {
    // TODO: Afficher la liste des notifications réelles
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: const Center(child: Text('Aucune notification pour le moment.')),
    );
  }
}
