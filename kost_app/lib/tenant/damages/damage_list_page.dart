import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/utils.dart';
import '../../shared/async_list.dart';
import '../../shared/damage_report.dart';
import '../../shared/snack.dart';
import 'damage_detail_page.dart';
import 'damage_form_page.dart';

class DamageListPage extends StatefulWidget {
  final ApiClient api;
  const DamageListPage({super.key, required this.api});

  @override
  State<DamageListPage> createState() => _DamageListPageState();
}

class _DamageListPageState extends State<DamageListPage> {
  List<DamageReport> _items = [];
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
      final res = await widget.api.dio.get('/api/tenant/damage-reports');
      final data = (res.data['data'] as List)
          .map((e) => DamageReport.fromJson(e as Map<String, dynamic>))
          .toList();
      if (mounted) setState(() => _items = data);
    } catch (e) {
      if (mounted) setState(() => _error = errorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _add() async {
    final sent = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => DamageFormPage(api: widget.api)),
    );
    if (sent == true) {
      if (mounted) showSnack(context, 'Laporan terkirim');
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Laporan Kerusakan')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _add,
        icon: const Icon(Icons.add_a_photo),
        label: const Text('Lapor'),
      ),
      body: AsyncList<DamageReport>(
        loading: _loading,
        error: _error,
        items: _items,
        onRefresh: _load,
        emptyText: 'Belum ada laporan. Tekan "Lapor" bila ada yang rusak.',
        itemBuilder: (ctx, r) => ListTile(
          title: Text(r.title),
          subtitle: Text('${dmy(r.createdAt)} · Kamar ${r.roomNumber}'),
          trailing: DamageStatusChip(status: r.status, label: r.statusLabel),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => DamageDetailPage(api: widget.api, report: r),
            ),
          ),
        ),
      ),
    );
  }
}