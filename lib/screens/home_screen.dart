import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../models/service_request.dart';
import 'create_request_screen.dart';
import 'request_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<ServiceRequest> _requests = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRequests();
  }

  Future<void> _loadRequests() async {
    setState(() => _isLoading = true);
    try {
      final data = await ApiService.getRequests();
      setState(() {
        _requests = data.map((json) => ServiceRequest.fromJson(json)).toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur de chargement: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final isClient = (auth.user?.role == 'client') ?? false;
    final isProvider = (auth.user?.role == 'provider') ?? false;
    final isAdmin = (auth.user?.role == 'admin') ?? false;

    // Pour le debug, on peut afficher le rôle
    print('👤 Rôle de l\'utilisateur: ${auth.user?.role}');

    return Scaffold(
      appBar: AppBar(
        title: Text('Accueil - ${auth.user?.role ?? 'inconnu'}'),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _loadRequests,
          ),
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () async {
              await auth.logout();
              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _requests.isEmpty
          ? Center(child: Text('Aucune demande pour le moment'))
          : ListView.builder(
        itemCount: _requests.length,
        itemBuilder: (ctx, index) {
          final req = _requests[index];
          return Card(
            margin: EdgeInsets.all(8),
            child: ListTile(
              title: Text('Demande #${req.id} - ${req.status}'),
              subtitle: Text('${req.address} - ${req.totalPrice}€'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => RequestDetailScreen(requestId: req.id),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: isClient // Seulement pour les clients
          ? FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => CreateRequestScreen()),
          );
          _loadRequests();
        },
      )
          : null,
    );
  }
}