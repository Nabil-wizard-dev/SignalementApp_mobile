import 'package:flutter/material.dart';
import '../../models/user.dart';
import '../models/tache.dart';
import '../services/tache_service.dart';
import '../../models/signalement.dart' as model;
import '../../services/signalement_service.dart';

class TachesListScreen extends StatefulWidget {
  final User user;
  const TachesListScreen({required this.user, super.key});

  @override
  State<TachesListScreen> createState() => _TachesListScreenState();
}

class _TachesListScreenState extends State<TachesListScreen> {
  List<model.Signalement> _signalements = [];
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadSignalements();
  }

  Future<void> _loadSignalements() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    final trackingId = widget.user.trackingId;
    if (trackingId == null || trackingId.isEmpty) {
      setState(() {
        _errorMessage = 'Erreur : Impossible de récupérer les signalements, trackingId manquant.';
        _isLoading = false;
      });
      return;
    }

    try {
      final result = await SignalementService.getSignalementsByOuvrier(trackingId);
      if (result['success']) {
        setState(() {
          _signalements = (result['data'] as List).map((json) => model.Signalement.fromJson(json)).toList();
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = result['message'] ?? 'Erreur lors du chargement';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Erreur lors du chargement: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage.isNotEmpty
              ? Center(child: Text(_errorMessage))
              : _signalements.isEmpty
                  ? Center(child: Text('Aucun signalement assigné'))
                  : RefreshIndicator(
                      onRefresh: _loadSignalements,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _signalements.length,
                        itemBuilder: (context, index) {
                          return _buildSignalementCard(_signalements[index]);
                        },
                      ),
                    ),
    );
  }

  Widget _buildSignalementCard(model.Signalement signalement) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              signalement.titre,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              signalement.description,
              style: TextStyle(color: Colors.grey[700], fontSize: 15),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Chip(
                  label: Text('Statut : ${signalement.statut}'),
                  backgroundColor: Colors.blue.shade50,
                ),
                const SizedBox(width: 8),
                if (signalement.priorite != null)
                  Chip(
                    label: Text('Priorité : ${signalement.priorite}'),
                    backgroundColor: Colors.orange.shade50,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.category, size: 18, color: Colors.blueGrey),
                const SizedBox(width: 4),
                Text('Type : ${signalement.typeService}'),
              ],
            ),
            const SizedBox(height: 8),
            if (signalement.latitude != null && signalement.longitude != null)
              Row(
                children: [
                  Icon(Icons.location_on, size: 18, color: Colors.redAccent),
                  const SizedBox(width: 4),
                  Text('Localisation : ${signalement.latitude}, ${signalement.longitude}'),
                ],
              ),
            const SizedBox(height: 8),
            Text('ID : ${signalement.trackingId ?? '-'}'),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                onPressed: () {
                  // TODO: Naviguer vers la page de détail du signalement si tu veux
                  // Navigator.push(context, MaterialPageRoute(builder: (_) => SignalementDetailPage(signalementId: signalement.trackingId!)));
                },
                icon: const Icon(Icons.info_outline),
                label: const Text('Détails'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade700,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
