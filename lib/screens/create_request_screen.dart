import 'package:flutter/material.dart';
import '../services/api_service.dart';

class CreateRequestScreen extends StatefulWidget {
  @override
  _CreateRequestScreenState createState() => _CreateRequestScreenState();
}

class _CreateRequestScreenState extends State<CreateRequestScreen> {
  final _addressController = TextEditingController();
  final _priceController = TextEditingController(text: '50.00');
  final _scheduledController = TextEditingController();
  bool _isLoading = false;

  Future<void> _pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2027),
    );
    if (picked != null) {
      TimeOfDay? time = await showTimePicker(context: context, initialTime: TimeOfDay.now());
      if (time != null) {
        final dateTime = DateTime(picked.year, picked.month, picked.day, time.hour, time.minute);
        _scheduledController.text = dateTime.toIso8601String().replaceFirst('Z', '');
      }
    }
  }

  Future<void> _submit() async {
    if (_addressController.text.isEmpty) return;
    setState(() => _isLoading = true);
    try {
      await ApiService.createRequest({
        'address': _addressController.text,
        'scheduled_time': _scheduledController.text,
        'total_price': double.parse(_priceController.text),
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Demande créée !')));
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur: $e')));
    }
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Nouvelle demande')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: _addressController, decoration: InputDecoration(labelText: 'Adresse')),
            TextField(controller: _priceController, decoration: InputDecoration(labelText: 'Prix (€)'), keyboardType: TextInputType.number),
            TextField(controller: _scheduledController, decoration: InputDecoration(labelText: 'Date/heure'), readOnly: true, onTap: _pickDate),
            SizedBox(height: 20),
            _isLoading ? CircularProgressIndicator() : ElevatedButton(onPressed: _submit, child: Text('Envoyer')),
          ],
        ),
      ),
    );
  }
}