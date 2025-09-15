import 'package:flutter/material.dart';
import '../db/database_helper.dart';

class AdminPanel extends StatefulWidget {
  const AdminPanel({super.key});

  @override
  State<AdminPanel> createState() => _AdminPanelState();
}

class _AdminPanelState extends State<AdminPanel> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  String _selectedType = 'ratchet';
  List<Map<String, dynamic>> _parts = [];

  final List<String> _partTypes = [
    'ratchet',
    'blade',
    'bit',
    'lock chip',
    'assist blade',
  ];

  @override
  void initState() {
    super.initState();
    _loadParts();
  }

  Future<void> _loadParts() async {
    final parts = await DatabaseHelper.instance.getParts();
    setState(() {
      _parts = parts;
    });
  }

  Future<void> _addPart() async {
    if (_nameController.text.isNotEmpty) {
      double? weight;
      if (_weightController.text.isNotEmpty) {
        weight = double.tryParse(_weightController.text);
      }
      await DatabaseHelper.instance.insertPart(
        _nameController.text,
        _selectedType,
        weight,
      );
      _nameController.clear();
      _weightController.clear();
      _loadParts();
    }
  }

  Future<void> _deletePart(int id) async {
    await DatabaseHelper.instance.deletePart(id);
    _loadParts();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Part Name'),
                ),
              ),
              const SizedBox(width: 8),
              DropdownButton<String>(
                value: _selectedType,
                items: _partTypes
                    .map((type) => DropdownMenuItem(
                          value: type,
                          child: Text(type),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedType = value!;
                  });
                },
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 80,
                child: TextField(
                  controller: _weightController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Weight'),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.add),
                onPressed: _addPart,
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'All Available Parts',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: _loadParts,
                tooltip: 'Refresh',
              ),
            ],
          ),
          const Divider(),
          Expanded(
            child: _parts.isEmpty
                ? const Center(child: Text('No parts available.'))
                : ListView.builder(
                    itemCount: _parts.length,
                    itemBuilder: (context, index) {
                      final part = _parts[index];
                      return ListTile(
                        title: Text(part['name']),
                        subtitle: Text(
                          '${part['type']}${part['weight'] != null ? ' | Weight: ${part['weight']}' : ''}',
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deletePart(part['id']),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

