
import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/utils.dart';
import '../../shared/snack.dart';
import '../facilities/facility_repository.dart';
import 'room.dart';
import 'room_detail_page.dart';
import 'room_form_page.dart';
import 'room_repository.dart';

class RoomPage extends StatefulWidget {
  final ApiClient api;

  const RoomPage({
    super.key,
    required this.api,
  });

  @override
  State<RoomPage> createState() => _RoomPageState();
}

class _RoomPageState extends State<RoomPage> {
  static const Color primary = Color(0xFFC484F5);
  static const Color primaryDark = Color(0xFFA855E8);
  static const Color primaryXLight = Color(0xFFF8F0FF);
  static const Color textDark = Color(0xFF1A1A2E);
  static const Color textMuted = Color(0xFF6B7280);
  static const Color borderColor = Color(0xFFEDE9F6);
  static const Color bgSoft = Color(0xFFFAFAFC);

  late final _repo = RoomRepository(widget.api);
  late final _facilityRepo = FacilityRepository(widget.api);

  String? _status;
  String _searchQuery = '';

  List<Room> _items = [];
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

      if (mounted) {
        setState(() => _items = data);
      }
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
        builder: (_) => RoomFormPage(
          repo: _repo,
          facilityRepo: _facilityRepo,
        ),
      ),
    );

    if (saved == true && mounted) {
      showSnack(context, 'Kamar ditambahkan');
      _load();
    }
  }

  Future<void> _openDetail(Room room) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RoomDetailPage(
          repo: _repo,
          facilityRepo: _facilityRepo,
          roomId: room.id,
        ),
      ),
    );

    if (mounted) {
      _load();
    }
  }

  void _setStatus(String? status) {
    if (_status == status) return;

    setState(() {
      _status = status;
    });

    _load();
  }

  List<Room> get _filteredItems {
    if (_searchQuery.trim().isEmpty) {
      return _items;
    }

    final query = _searchQuery.toLowerCase().trim();

    return _items.where((room) {
      return room.roomNumber.toString().toLowerCase().contains(query) ||
          room.floor.toString().toLowerCase().contains(query) ||
          (room.tenantName ?? '').toLowerCase().contains(query);
    }).toList();
  }

  int get _occupiedCount =>
      _items.where((room) => room.occupied).length;

  int get _vacantCount =>
      _items.where((room) => !room.occupied).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgSoft,

      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Kamar',
          style: TextStyle(
            color: textDark,
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
        iconTheme: const IconThemeData(color: textDark),
        actions: [
          IconButton(
            onPressed: _load,
            tooltip: 'Muat ulang',
            icon: const Icon(
              Icons.refresh_rounded,
              color: textMuted,
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: _add,
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 3,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Tambah Kamar',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),

      body: RefreshIndicator(
        color: primaryDark,
        onRefresh: _load,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // HEADER
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFFC484F5),
                        Color(0xFFA855E8),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: primary.withOpacity(0.20),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Kelola Kamar Kost',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Pantau ketersediaan dan informasi kamar kost.',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 20),

                      Row(
                        children: [
                          _buildSummary(
                            icon: Icons.meeting_room_outlined,
                            label: 'Total',
                            value: _items.length.toString(),
                          ),
                          const SizedBox(width: 10),
                          _buildSummary(
                            icon: Icons.check_circle_outline_rounded,
                            label: 'Kosong',
                            value: _vacantCount.toString(),
                          ),
                          const SizedBox(width: 10),
                          _buildSummary(
                            icon: Icons.people_outline_rounded,
                            label: 'Terisi',
                            value: _occupiedCount.toString(),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // SEARCH
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  onChanged: (value) {
                    setState(() => _searchQuery = value);
                  },
                  decoration: InputDecoration(
                    hintText: 'Cari nomor kamar atau penyewa...',
                    hintStyle: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFFAAA4B2),
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: primaryDark,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(13),
                      borderSide: const BorderSide(
                        color: borderColor,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(13),
                      borderSide: const BorderSide(
                        color: borderColor,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(13),
                      borderSide: const BorderSide(
                        color: primary,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // FILTER
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Status Kamar',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: textDark,
                      ),
                    ),
                    const SizedBox(height: 12),

                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildFilterChip(
                            label: 'Semua',
                            value: null,
                          ),
                          const SizedBox(width: 9),
                          _buildFilterChip(
                            label: 'Kosong',
                            value: 'vacant',
                          ),
                          const SizedBox(width: 9),
                          _buildFilterChip(
                            label: 'Terisi',
                            value: 'occupied',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // LIST TITLE
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Daftar Kamar',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: textDark,
                      ),
                    ),
                    Text(
                      '${_filteredItems.length} kamar',
                      style: const TextStyle(
                        fontSize: 12,
                        color: textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // LOADING
            if (_loading)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: CircularProgressIndicator(
                    color: primaryDark,
                  ),
                ),
              )

            // ERROR
            else if (_error != null)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline_rounded,
                          color: Colors.red,
                          size: 42,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _error!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: textMuted,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 14),
                        ElevatedButton.icon(
                          onPressed: _load,
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text('Coba Lagi'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primary,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )

            // EMPTY
            else if (_filteredItems.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: primaryXLight,
                            borderRadius: BorderRadius.circular(50),
                          ),
                          child: const Icon(
                            Icons.meeting_room_outlined,
                            color: primaryDark,
                            size: 36,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          _searchQuery.isNotEmpty
                              ? 'Kamar tidak ditemukan'
                              : 'Belum ada kamar',
                          style: const TextStyle(
                            color: textDark,
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Tambahkan kamar untuk mulai mengelola data kost.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: textMuted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )

            // ROOM LIST
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final room = _filteredItems[index];
                      return _buildRoomCard(room);
                    },
                    childCount: _filteredItems.length,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // SUMMARY CARD
  Widget _buildSummary({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.18),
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
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white.withOpacity(0.9),
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // FILTER CHIP
  Widget _buildFilterChip({
    required String label,
    required String? value,
  }) {
    final selected = _status == value;

    return InkWell(
      onTap: () => _setStatus(value),
      borderRadius: BorderRadius.circular(30),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: selected ? primary : Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: selected ? primary : borderColor,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : textMuted,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  // ROOM CARD
  Widget _buildRoomCard(Room room) {
    final occupied = room.occupied;

    final statusColor = occupied
        ? const Color(0xFFFF9829)
        : const Color(0xFF00A94F);

    final statusBackground = occupied
        ? const Color(0xFFFFF4E5)
        : const Color(0xFFE8F8EF);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _openDetail(room),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              children: [
                // ICON KAMAR
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: primaryXLight,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.meeting_room_outlined,
                    color: primaryDark,
                    size: 25,
                  ),
                ),

                const SizedBox(width: 13),

                // INFORMASI KAMAR
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Kamar ${room.roomNumber}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: textDark,
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),

                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: statusBackground,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              occupied ? 'Terisi' : 'Kosong',
                              style: TextStyle(
                                color: statusColor,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      Row(
                        children: [
                          const Icon(
                            Icons.layers_outlined,
                            size: 14,
                            color: textMuted,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'Lantai ${room.floor}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: textMuted,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 5),

                      Row(
                        children: [
                          const Icon(
                            Icons.payments_outlined,
                            size: 14,
                            color: primaryDark,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              rupiah(room.monthlyPrice),
                              style: const TextStyle(
                                color: primaryDark,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),

                      if (occupied &&
                          room.tenantName != null &&
                          room.tenantName!.isNotEmpty) ...[
                        const SizedBox(height: 7),
                        Row(
                          children: [
                            const Icon(
                              Icons.person_outline_rounded,
                              size: 14,
                              color: textMuted,
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                room.tenantName!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: textMuted,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(width: 5),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
