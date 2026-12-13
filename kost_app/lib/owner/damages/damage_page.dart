import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/utils.dart';
import '../../shared/async_list.dart';
import '../../shared/damage_report.dart';
import 'damage_detail_page.dart';
import 'damage_repository.dart';

class OwnerDamagePage extends StatefulWidget {
  final ApiClient api;
  const OwnerDamagePage({super.key, required this.api});

  @override
  State<OwnerDamagePage> createState() => _OwnerDamagePageState();
}

class _OwnerDamagePageState extends State<OwnerDamagePage> {
  late final _repo = OwnerDamageRepository(widget.api);

  String? _status = 'open'; // 'open' = belum selesai/ditolak, null = semua
  List<DamageReport> _items = [];
  bool _loading = true;
  String? _error;

  static const _filters = <String?, String>{
    'open': 'Aktif',
    'submitted': 'Terkirim',
    'in_review': 'Ditinjau',
    'in_progress': 'Dikerjakan',
    'done': 'Selesai',
    'rejected': 'Ditolak',
    null: 'Semua',
  };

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

  Future<void> _open(DamageReport r) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OwnerDamageDetailPage(api: widget.api, repo: _repo, reportId: r.id),
      ),
    );
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Laporan Kerusakan')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                spacing: 8,
                children: [
                  for (final e in _filters.entries)
                    ChoiceChip(
                      label: Text(e.value),
                      selected: _status == e.key,
                      onSelected: (_) {
                        _status = e.key;
                        _load();
                      },
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: AsyncList<DamageReport>(
              loading: _loading,
              error: _error,
              items: _items,
              onRefresh: _load,
              emptyText: _status == 'open'
                  ? 'Tidak ada laporan yang perlu ditindaklanjuti'
                  : 'Belum ada laporan',
              itemBuilder: (ctx, r) => ListTile(
                title: Text(r.title),
                subtitle: Text('Kamar ${r.roomNumber} · ${r.tenantName} · ${dmy(r.createdAt)}'),
                trailing: DamageStatusChip(status: r.status, label: r.statusLabel),
                onTap: () => _open(r),
              ),
            ),
          ),
        ],
      ),
    );
  }
}