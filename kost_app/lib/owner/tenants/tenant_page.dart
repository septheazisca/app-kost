import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/utils.dart';
import '../../shared/async_list.dart';
import '../../shared/snack.dart';
import '../rooms/room_repository.dart';
import 'tenant.dart';
import 'tenant_detail_page.dart';
import 'tenant_form_page.dart';
import 'tenant_repository.dart';

class TenantPage extends StatefulWidget {
  final ApiClient api;
  const TenantPage({super.key, required this.api});

  @override
  State<TenantPage> createState() => _TenantPageState();
}

class _TenantPageState extends State<TenantPage> {
  late final _repo = TenantRepository(widget.api);
  late final _roomRepo = RoomRepository(widget.api);

  String _status = 'active'; // 'active' | 'inactive'
  List<Tenant> _items = [];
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
      final data = await _repo.list(status: _status);
      if (mounted) setState(() => _items = data);
    } catch (e) {
      if (mounted) setState(() => _error = errorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _add() async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => TenantFormPage(repo: _repo, roomRepo: _roomRepo),
      ),
    );
    if (saved == true) {
      if (mounted) {
        showSnack(context, 'Penyewa ditambahkan. Username dan password awal: nomor telepon');
      }
      _load();
    }
  }

  Future<void> _openDetail(Tenant t) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TenantDetailPage(repo: _repo, roomRepo: _roomRepo, tenantId: t.id),
      ),
    );
    _load();
  }

  void _setStatus(String s) {
    _status = s;
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Penyewa')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _add,
        icon: const Icon(Icons.person_add),
        label: const Text('Tambah'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                ChoiceChip(
                    label: const Text('Aktif'),
                    selected: _status == 'active',
                    onSelected: (_) => _setStatus('active')),
                const SizedBox(width: 8),
                ChoiceChip(
                    label: const Text('Nonaktif'),
                    selected: _status == 'inactive',
                    onSelected: (_) => _setStatus('inactive')),
              ],
            ),
          ),
          Expanded(
            child: AsyncList<Tenant>(
              loading: _loading,
              error: _error,
              items: _items,
              onRefresh: _load,
              emptyText: _status == 'active' ? 'Belum ada penyewa aktif' : 'Belum ada penyewa nonaktif',
              itemBuilder: (ctx, t) => ListTile(
                leading: const CircleAvatar(child: Icon(Icons.person)),
                title: Text(t.fullName),
                subtitle: Text(
                  t.isActive
                      ? 'Kamar ${t.roomNumber} · ${t.phone}'
                      : 'Kamar ${t.roomNumber} · keluar ${dmy(t.moveOutDate)}',
                ),
                trailing: Text(rupiah(t.monthlyPrice)),
                onTap: () => _openDetail(t),
              ),
            ),
          ),
        ],
      ),
    );
  }
}