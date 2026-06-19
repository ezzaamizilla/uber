import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/service_request.dart';
import 'review_screen.dart';

class RequestDetailScreen extends StatefulWidget {
  final int requestId;
  const RequestDetailScreen({required this.requestId, super.key});

  @override
  State<RequestDetailScreen> createState() => _RequestDetailScreenState();
}

class _RequestDetailScreenState extends State<RequestDetailScreen> {
  ServiceRequest? _request;
  bool _isLoading = true;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() => _isLoading = true);
    try {
      final data = await ApiService.getRequests();
      final found = data.firstWhere(
            (item) => item['id'] == widget.requestId,
        orElse: () => null,
      );
      if (found != null) {
        setState(() {
          _request = ServiceRequest.fromJson(found);
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Demande introuvable')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    }
    setState(() => _isLoading = false);
  }

  Future<void> _performAction(String action) async {
    setState(() => _isProcessing = true);
    try {
      await ApiService.actionOnRequest(widget.requestId, action);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Action effectuée !')),
        );
        await _loadDetail(); // Recharge la demande après l'action
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
        );
      }
    }
    if (mounted) setState(() => _isProcessing = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_request == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Détail')),
        body: const Center(child: Text('Demande introuvable')),
      );
    }

    final req = _request!;

    return Scaffold(
      appBar: AppBar(title: Text('Demande #${req.id}')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Statut: ${req.status}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Divider(),
            Text('Adresse: ${req.address}'),
            Text('Prix: ${req.totalPrice} €'),
            Text('Client: ${req.clientEmail}'),
            if (req.providerEmail != null) Text('Prestataire: ${req.providerEmail}'),
            const Spacer(),

            if (req.status == 'pending') ...[
              ElevatedButton.icon(
                onPressed: _isProcessing ? null : () => _performAction('accept'),
                icon: const Icon(Icons.check_circle),
                label: const Text('Accepter la demande'),
                style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
              ),
            ],
            if (req.status == 'accepted') ...[
              ElevatedButton.icon(
                onPressed: _isProcessing ? null : () => _performAction('complete'),
                icon: const Icon(Icons.work),
                label: const Text('Déclarer terminé'),
                style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
              ),
            ],
            if (req.status == 'completed') ...[
              ElevatedButton.icon(
                onPressed: _isProcessing ? null : () => _performAction('confirm'),
                icon: const Icon(Icons.thumb_up),
                label: const Text('Confirmer la réalisation'),
                style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
              ),
            ],
            if (req.status == 'accepted' || req.status == 'completed') ...[
              ElevatedButton.icon(
                onPressed: _isProcessing ? null : () => _performAction('pay'),
                icon: const Icon(Icons.payment),
                label: const Text('💰 Payer (Simulé)'),
                style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
              ),
            ],
            if (req.status == 'completed' || req.status == 'confirmed') ...[
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ReviewScreen(requestId: req.id),
                    ),
                  ).then((_) => _loadDetail());
                },
                icon: const Icon(Icons.star),
                label: const Text('⭐ Noter le service'),
                style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
              ),
            ],
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}