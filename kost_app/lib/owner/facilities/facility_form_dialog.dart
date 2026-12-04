import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import 'facility.dart';
import 'facility_repository.dart';

class FacilityFormDialog extends StatefulWidget {
  final FacilityRepository repo;
  final Facility? facility; // null = tambah baru

  const FacilityFormDialog({super.key, required this.repo, this.facility});

  @override
  State<FacilityFormDialog> createState() => _FacilityFormDialogState();
}

class _FacilityFormDialogState extends State<FacilityFormDialog> {
  late final _name = TextEditingController(text: widget.facility?.name ?? '');
  late String _category = widget.facility?.category ?? 'room';
  bool _saving = false;
  String? _error;

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Nama fasilitas wajib diisi');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      if (widget.facility == null) {
        await widget.repo.create(name, _category);
      } else {
        await widget.repo.update(widget.facility!.id, name, _category);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = errorMessage(e);
          _saving = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.facility == null ? 'Tambah Fasilitas' : 'Edit Fasilitas'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _name,
            autofocus: true,
            decoration: const InputDecoration(
                labelText: 'Nama fasilitas', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _category,
            decoration: const InputDecoration(
                labelText: 'Kategori', border: OutlineInputBorder()),
            items: const [
              DropdownMenuItem(value: 'room', child: Text('Kamar')),
              DropdownMenuItem(value: 'common', child: Text('Bersama')),
            ],
            onChanged: (v) => setState(() => _category = v!),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: Colors.red)),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Simpan'),
        ),
      ],
    );
  }
}