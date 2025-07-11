import 'package:flutter/material.dart';
import '../models/ouvrier.dart';
import '../services/ouvrier_service.dart';
import '../../services/auth_service.dart';

class OuvrierProfilScreen extends StatefulWidget {
  final String ouvrierId;
  const OuvrierProfilScreen({required this.ouvrierId, super.key});

  @override
  State<OuvrierProfilScreen> createState() => _OuvrierProfilScreenState();
}

class _OuvrierProfilScreenState extends State<OuvrierProfilScreen> {
  Ouvrier? ouvrier;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadOuvrierData();
  }

  Future<void> _loadOuvrierData() async {
    try {
      final ouvrierData = await OuvrierService.getOuvrierById(widget.ouvrierId);
      if (ouvrierData != null) {
        setState(() {
          ouvrier = ouvrierData;
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors du chargement: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon Profil'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body:
          isLoading
              ? const Center(child: CircularProgressIndicator())
              : Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Photo de profil
                    Center(
                      child: CircleAvatar(
                        radius: 50,
                        backgroundColor: Colors.grey[300],
                        child: const Icon(
                          Icons.person,
                          size: 50,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Informations de l'ouvrier
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Informations Personnelles',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            _buildInfoRow(
                              'Nom',
                              ouvrier?.nom ?? 'Non disponible',
                            ),
                            _buildInfoRow(
                              'Prénom',
                              ouvrier?.prenom ?? 'Non disponible',
                            ),
                            _buildInfoRow(
                              'Email',
                              ouvrier?.email ?? 'Non disponible',
                            ),
                            _buildInfoRow(
                              'Téléphone',
                              ouvrier?.telephone ?? 'Non disponible',
                            ),
                            _buildInfoRow(
                              'Spécialité',
                              ouvrier?.specialite ?? 'Non disponible',
                            ),
                            _buildInfoRow(
                              'Service',
                              ouvrier?.service ?? 'Non disponible',
                            ),
                          ],
                        ),
                      ),
                    ),

                    const Spacer(),

                    // Bouton de déconnexion
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async {
                          // Déconnexion : retour à la page de login
                          await AuthService.logout();
                          if (mounted) {
                            Navigator.of(
                              context,
                            ).popUntil((route) => route.isFirst);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: const Text(
                          'Se déconnecter',
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label :',
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 16))),
        ],
      ),
    );
  }
}
