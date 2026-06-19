import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ReviewScreen extends StatefulWidget {
  final int requestId;
  const ReviewScreen({required this.requestId});

  @override
  _ReviewScreenState createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  int _rating = 3;
  final _commentCtrl = TextEditingController();
  bool _isLoading = false;

  Future<void> _submit() async {
    setState(() => _isLoading = true);
    try {
      await ApiService.postReview(widget.requestId, _rating, _commentCtrl.text);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Merci pour votre avis !')));
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur: $e')));
    }
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Noter le service')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Text('Note: $_rating', style: TextStyle(fontSize: 24)),
            Slider(
              min: 1,
              max: 5,
              divisions: 4,
              value: _rating.toDouble(),
              onChanged: (v) => setState(() => _rating = v.round()),
            ),
            TextField(controller: _commentCtrl, decoration: InputDecoration(labelText: 'Commentaire')),
            SizedBox(height: 20),
            _isLoading ? CircularProgressIndicator() : ElevatedButton(onPressed: _submit, child: Text('Envoyer')),
          ],
        ),
      ),
    );
  }
}