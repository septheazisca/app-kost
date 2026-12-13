
import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/utils.dart';
import '../../shared/snack.dart';
import '../rooms/room_repository.dart';
import 'tenant.dart';
import 'tenant_detail_page.dart';
import 'tenant_form_page.dart';
import 'tenant_repository.dart';

const Color primaryPurple = Color(0xFFA855E8);
const Color lightPurple = Color(0xFFF3EDFA);
const Color pageBackground = Color(0xFFF8F7FA);

class TenantPage extends StatefulWidget {
  final ApiClient api;

  const TenantPage({super.key, required this.api});

  @override
  State<TenantPage> createState() => _TenantPageState();
}

class _TenantPageState extends State<TenantPage> {
  late final _repo = TenantRepository(widget.api);
  late final _roomRepo = RoomRepository(widget.api);

  final TextEditingController _searchController = TextEditingController();

  String _status = 'active';
  String _search = '';

  List<Tenant> _items = [];
  List<Tenant> _activeItems = [];
  List<Tenant> _inactiveItems = [];

  bool _loading = true;
  String? _error;

  int get _total => _activeItems.length + _inactiveItems.length;

  List<Tenant> get _filteredItems {
    if (_search.trim().isEmpty) return _items;

    final query = _search.toLowerCase().trim();

    return _items.where((t) {
      return t.fullName.toLowerCase().contains(query) ||
          t.phone.toLowerCase().contains(query) ||
          t.roomNumber.toString().toLowerCase().contains(query);
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final results = await Future.wait([
        _repo.list(status: 'active'),
        _repo.list(status: 'inactive'),
      ]);

      if (!mounted) return;

      setState(() {
        _activeItems = results[0];
        _inactiveItems = results[1];
        _items = _status == 'active' ? _activeItems : _inactiveItems;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _error = errorMessage(e));
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _add() async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => TenantFormPage(
          repo: _repo,
          roomRepo: _roomRepo,
        ),
      ),
    );

    if (saved == true) {
      if (mounted) {
        showSnack(
          context,
          'Penyewa ditambahkan. Username dan password awal: nomor telepon',
        );
      }
      _load();
    }
  }

  Future<void> _openDetail(Tenant t) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TenantDetailPage(
          repo: _repo,
          roomRepo: _roomRepo,
          tenantId: t.id,
        ),
      ),
    );

    if (mounted) _load();
  }

  void _setStatus(String s) {
    if (_status == s) return;

    setState(() {
      _status = s;
      _items = s == 'active' ? _activeItems : _inactiveItems;
    });
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredItems;

    return Scaffold(
      backgroundColor: pageBackground,

      appBar: AppBar(
        title: const Text(
          'Penyewa',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Color(0xFF333333),
          ),
        ),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF333333)),
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: _add,
        backgroundColor: primaryPurple,
        foregroundColor: Colors.white,
        elevation: 2,
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text(
          'Tambah',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),

      body: RefreshIndicator(
        color: primaryPurple,
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 100),
          children: [
            // HEADER KELOLA PENYEWA
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFFC16BEA),
                      Color(0xFFA855E8),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: primaryPurple.withOpacity(0.18),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Kelola Penyewa Kost',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Kelola data penghuni dan status penyewa kost.',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 18),

                    Row(
                      children: [
                        Expanded(
                          child: _statCard(
                            Icons.check_circle_outline,
                            _loading ? '-' : '${_activeItems.length}',
                            'Aktif',
                          ),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: _statCard(
                            Icons.person_off_outlined,
                            _loading ? '-' : '${_inactiveItems.length}',
                            'Nonaktif',
                          ),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: _statCard(
                            Icons.people_outline,
                            _loading ? '-' : '$_total',
                            'Total',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // SEARCH BAR
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                height: 46,
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    setState(() => _search = value);
                  },
                  style: const TextStyle(fontSize: 12),
                  decoration: InputDecoration(
                    hintText: 'Cari nama penyewa...',
                    hintStyle: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: primaryPurple,
                      size: 20,
                    ),
                    suffixIcon: _search.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _search = '');
                            },
                            icon: const Icon(
                              Icons.close,
                              size: 18,
                            ),
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 13,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // FILTER STATUS
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Status Penyewa',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF333333),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _statusChip(
                        label: 'Aktif',
                        count: _activeItems.length,
                        selected: _status == 'active',
                        onTap: () => _setStatus('active'),
                      ),
                      const SizedBox(width: 9),
                      _statusChip(
                        label: 'Nonaktif',
                        count: _inactiveItems.length,
                        selected: _status == 'inactive',
                        onTap: () => _setStatus('inactive'),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // JUDUL DAFTAR
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Daftar Penyewa',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF333333),
                      ),
                    ),
                  ),
                  Text(
                    '${filtered.length} penyewa',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // LOADING
            if (_loading)
              const Padding(
                padding: EdgeInsets.only(top: 45),
                child: Center(
                  child: CircularProgressIndicator(
                    color: primaryPurple,
                  ),
                ),
              )

            // ERROR
            else if (_error != null)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 40,
                      color: Colors.grey,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: _load,
                      child: const Text('Coba lagi'),
                    ),
                  ],
                ),
              )

            // DATA KOSONG
            else if (filtered.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 40,
                ),
                child: Column(
                  children: [
                    Icon(
                      _search.isNotEmpty
                          ? Icons.search_off
                          : Icons.people_outline,
                      size: 45,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _search.isNotEmpty
                          ? 'Penyewa tidak ditemukan'
                          : _status == 'active'
                              ? 'Belum ada penyewa aktif'
                              : 'Belum ada penyewa nonaktif',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              )

            // DAFTAR CARD PENYEWA
            else
              ...filtered.map(
                (t) => Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 5,
                  ),
                  child: Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => _openDetail(t),
                      borderRadius: BorderRadius.circular(14),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            // AVATAR
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: lightPurple,
                                borderRadius: BorderRadius.circular(13),
                              ),
                              child: const Icon(
                                Icons.person_outline,
                                color: primaryPurple,
                                size: 27,
                              ),
                            ),

                            const SizedBox(width: 13),

                            // INFORMASI PENYEWA
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    t.fullName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF333333),
                                    ),
                                  ),
                                  const SizedBox(height: 6),

                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.meeting_room_outlined,
                                        size: 14,
                                        color: Colors.grey,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Kamar ${t.roomNumber}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 4),

                                  Row(
                                    children: [
                                      Icon(
                                        t.isActive
                                            ? Icons.phone_outlined
                                            : Icons.calendar_today_outlined,
                                        size: 13,
                                        color: Colors.grey,
                                      ),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          t.isActive
                                              ? t.phone
                                              : 'Keluar ${dmy(t.moveOutDate)}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(width: 8),

                            // HARGA DAN PANAH
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  rupiah(t.monthlyPrice),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: primaryPurple,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                const Icon(
                                  Icons.chevron_right,
                                  color: Colors.grey,
                                  size: 20,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // CARD STATISTIK HEADER
  Widget _statCard(
    IconData icon,
    String value,
    String label,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.20),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: Colors.white.withOpacity(0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: Colors.white,
            size: 19,
          ),
          const SizedBox(height: 9),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  // FILTER STATUS
  Widget _statusChip({
    required String label,
    required int count,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 17,
          vertical: 9,
        ),
        decoration: BoxDecoration(
          color: selected ? primaryPurple : Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: selected ? Colors.white : Colors.grey.shade700,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '$count',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: selected
                    ? Colors.white.withOpacity(0.85)
                    : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
