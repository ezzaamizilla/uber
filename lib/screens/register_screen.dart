import 'package:flutter/material.dart';
import '../services/api_service.dart';

class RegisterScreen extends StatefulWidget {
  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _pass2Ctrl = TextEditingController();
  String _role = 'client';
  bool _isLoading = false;

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      await ApiService.register({
        'email': _emailCtrl.text,
        'username': _usernameCtrl.text,
        'password': _passCtrl.text,
        'password2': _pass2Ctrl.text,
        'role': _role,
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Inscription réussie ! Connectez-vous')));
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur: $e')));
    }
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Inscription')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(controller: _emailCtrl, decoration: InputDecoration(labelText: 'Email'), validator: (v) => v!.contains('@') ? null : 'Email invalide'),
              TextFormField(controller: _usernameCtrl, decoration: InputDecoration(labelText: 'Nom d\'utilisateur')),
              TextFormField(controller: _passCtrl, obscureText: true, decoration: InputDecoration(labelText: 'Mot de passe'), validator: (v) => v!.length >= 6 ? null : 'Min 6'),
              TextFormField(controller: _pass2Ctrl, obscureText: true, decoration: InputDecoration(labelText: 'Confirmation')),
              DropdownButtonFormField(
                value: _role,
                items: ['client', 'provider'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (v) => setState(() => _role = v!),
              ),
              SizedBox(height: 20),
              _isLoading ? CircularProgressIndicator() : ElevatedButton(onPressed: _register, child: Text('S\'inscrire')),
            ],
          ),
        ),
      ),
    );
  }
}