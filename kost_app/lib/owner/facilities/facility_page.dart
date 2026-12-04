import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../shared/async_list.dart';
import '../../shared/confirm_dialog.dart';
import '../../shared/snack.dart';
import 'facility.dart';
import 'facility_form_dialog.dart';
import 'facility_repository.dart';

class FacilityPage extends StatefulWidget {
  final ApiClient api;
  const FacilityPage({super.key, required this.api});

  @override
  State<FacilityPage> createState() => _FacilityPageState();
}

class _FacilityPageState extends State<FacilityPage> {
  late final _repo = FacilityRepository(widget.api);
  String? _category; // null = semua
  List<Facility> _items = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await _repo.list(category: _category);
      if (mounted) setState(() => _items = data);
    } catch (e) {
      if (mounted) setState(() => _error = errorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openForm([Facility? facility]) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => FacilityFormDialog(repo: _repo, facility: facility),
    );
    if (saved == true) {
      if (mounted) {
        showSnack(context, facility == null ? 'Fasilitas ditambahkan' : 'Fasilitas diperbarui');
      }
      _load();
    }
  }

  Future<void> _delete(Facility f) async {
    final ok = await confirmDialog(
      context,
      title: 'Hapus fasilitas?',
      message: 'Fasilitas "${f.name}" akan dihapus.',
      confirmLabel: 'Hapus',
    );
    if (!ok) return;
    try {
      await _repo.delete(f.id);
      if (mounted) showSnack(context, 'Fasilitas dihapus');
      _load();
    } catch (e) {
      if (mounted) showSnack(context, errorMessage(e));
    }
  }

  void _setCategory(String? c) {
    _category = c;
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Fasilitas')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                ChoiceChip(
                    label: const Text('Semua'),
                    selected: _category == null,
                    onSelected: (_) => _setCategory(null)),
                const SizedBox(width: 8),
                ChoiceChip(
                    label: const Text('Kamar'),
                    selected: _category == 'room',
                    onSelected: (_) => _setCategory('room')),
                const SizedBox(width: 8),
                ChoiceChip(
                    label: const Text('Bersama'),
                    selected: _category == 'common',
                    onSelected: (_) => _setCategory('common')),
              ],
            ),
          ),
          Expanded(
            child: AsyncList<Facility>(
              loading: _loading,
              error: _error,
              items: _items,
              onRefresh: _load,
              emptyText: 'Belum ada fasilitas',
              itemBuilder: (ctx, f) => ListTile(
                title: Text(f.name),
                subtitle: Text(f.category == 'room'
                    ? 'Kamar · dipakai ${f.usedCount} kamar'
                    : 'Bersama'),
                onTap: () => _openForm(f),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _delete(f),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}