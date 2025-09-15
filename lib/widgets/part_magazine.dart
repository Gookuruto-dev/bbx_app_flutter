import 'package:flutter/material.dart';
import '../db/database_helper.dart';

class PartMagazine extends StatefulWidget {
  const PartMagazine({super.key});

  @override
  State<PartMagazine> createState() => _PartMagazineState();
}

class _PartMagazineState extends State<PartMagazine> {
  List<Map<String, dynamic>> _allParts = [];
  List<Map<String, dynamic>> _magazine = [];
  int? _selectedPartId;
  final TextEditingController _quantityController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadParts();
    _loadMagazine();
  }

  Future<void> _loadParts() async {
    final parts = await DatabaseHelper.instance.getParts();
    setState(() {
      _allParts = parts;
      if (_allParts.isNotEmpty && _selectedPartId == null) {
        _selectedPartId = _allParts.first['id'];
      }
    });
  }

  Future<void> _loadMagazine() async {
    final magazine = await DatabaseHelper.instance.getMagazineParts();
    setState(() {
      _magazine = magazine;
    });
  }

  Future<void> _addToMagazine() async {
    if (_selectedPartId != null && _quantityController.text.isNotEmpty) {
      final quantity = int.tryParse(_quantityController.text) ?? 1;
      await DatabaseHelper.instance.addToMagazine(_selectedPartId!, quantity);
      _quantityController.clear();
      _loadMagazine();
    }
  }

  Future<void> _removeFromMagazine(int magazineId) async {
    await DatabaseHelper.instance.removeFromMagazine(magazineId);
    _loadMagazine();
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
                child: DropdownButton<int>(
                  value: _selectedPartId,
                  isExpanded: true,
                  items: _allParts
                      .map<DropdownMenuItem<int>>((part) => DropdownMenuItem<int>(
                            value: part['id'] as int,
                            child: Text('${part['name']} (${part['type']})'),
                          ))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedPartId = value;
                    });
                  },
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 80,
                child: TextField(
                  controller: _quantityController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Qty'),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.add),
                onPressed: _addToMagazine,
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'Your Magazine',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          const Divider(),
          Expanded(
            child: _magazine.isEmpty
                ? const Center(child: Text('No parts in your magazine.'))
                : ListView.builder(
                    itemCount: _magazine.length,
                    itemBuilder: (context, index) {
                      final item = _magazine[index];
                      return ListTile(
                        title: Text('${item['name']} (${item['type']})'),
                        subtitle: Text('Quantity: ${item['quantity']}'),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _removeFromMagazine(item['id']),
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