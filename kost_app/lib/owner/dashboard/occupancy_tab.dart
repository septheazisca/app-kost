
import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/utils.dart';
import '../../shared/load_view.dart';

const Color _primaryPurple = Color(0xFFA855E8);
const Color _lightPurple = Color(0xFFF3EDFA);
const Color _pageBackground = Color(0xFFF7F5FA);

class OccupancyTab extends StatelessWidget {
  final ApiClient api;
  const OccupancyTab({super.key, required this.api});

  Future<Map<String, dynamic>> _load() async {
    final res = await api.dio.get('/api/owner/dashboard/occupancy');
    return res.data['data'] as Map<String, dynamic>;
  }

  @override
  Widget build(BuildContext context) {
    return LoadView<Map<String, dynamic>>(
      loader: _load,
      builder: (ctx, d) {
        final total = asInt(d['total']);
        final occupied = asInt(d['occupied']);
        final vacant = asInt(d['vacant']);
        final rooms = (d['rooms'] as List).cast<Map<String, dynamic>>();

        final percentage =
            total == 0 ? 0.0 : (occupied / total).clamp(0.0, 1.0);
        final percentText = (percentage * 100).round();

        return Container(
          color: _pageBackground,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
            children: [
              _buildOverview(
                occupied: occupied,
                total: total,
                vacant: vacant,
                percentage: percentage,
                percentText: percentText,
              ),
              const SizedBox(height: 20),

              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.meeting_room_rounded,
                      title: 'Total Kamar',
                      value: '$total',
                      subtitle: 'Seluruh kamar',
                      color: _primaryPurple,
                      background: _lightPurple,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.check_circle_rounded,
                      title: 'Kamar Terisi',
                      value: '$occupied',
                      subtitle: 'Sedang ditempati',
                      color: const Color(0xFF16A36A),
                      background: const Color(0xFFE7F7EF),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.door_front_door_rounded,
                      title: 'Kamar Kosong',
                      value: '$vacant',
                      subtitle: 'Siap disewakan',
                      color: const Color(0xFFE69A27),
                      background: const Color(0xFFFFF4DF),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 26),

              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Daftar Kamar',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF292333),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _lightPurple,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${rooms.length} kamar',
                      style: const TextStyle(
                        color: _primaryPurple,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              if (rooms.isEmpty)
                _buildEmpty()
              else
                ...rooms.map((r) {
                  final isOccupied = r['status'] == 'occupied';

                  return _buildRoomCard(
                    room: r,
                    isOccupied: isOccupied,
                  );
                }),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOverview({
    required int occupied,
    required int total,
    required int vacant,
    required double percentage,
    required int percentText,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFBB69E8),
            Color(0xFFA855E8),
            Color(0xFF7738B9),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: _primaryPurple.withOpacity(0.22),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Tingkat Hunian',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.analytics_rounded,
                      color: Colors.white,
                      size: 14,
                    ),
                    SizedBox(width: 5),
                    Text(
                      'Okupansi',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$percentText%',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 42,
                  fontWeight: FontWeight.w800,
                  height: 1,
                ),
              ),
              const SizedBox(width: 10),
              Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Text(
                  '$occupied dari $total kamar terisi',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.85),
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: percentage,
              minHeight: 11,
              backgroundColor: Colors.white.withOpacity(0.25),
              valueColor: const AlwaysStoppedAnimation<Color>(
                Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(
                Icons.check_circle_outline_rounded,
                color: Colors.white,
                size: 16,
              ),
              const SizedBox(width: 6),
              Text(
                '$occupied kamar terisi',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              const Icon(
                Icons.meeting_room_outlined,
                color: Colors.white,
                size: 16,
              ),
              const SizedBox(width: 6),
              Text(
                '$vacant kamar kosong',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
    required String subtitle,
    required Color color,
    required Color background,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 14, 10, 13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFF0EDF3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: color, size: 19),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w800,
              color: Color(0xFF292333),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Color(0xFF514A5D),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 9,
              color: Color(0xFF9992A1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoomCard({
    required Map<String, dynamic> room,
    required bool isOccupied,
  }) {
    final color = isOccupied
        ? const Color(0xFF16A36A)
        : const Color(0xFFE69A27);

    final background = isOccupied
        ? const Color(0xFFE7F7EF)
        : const Color(0xFFFFF4DF);

    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFF0EDF3)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isOccupied ? _lightPurple : background,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              Icons.meeting_room_rounded,
              color: isOccupied ? _primaryPurple : color,
              size: 24,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kamar ${room['room_number']}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF292333),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Lantai ${room['floor']}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF898291),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  isOccupied
                      ? '${room['tenant_name']}'
                      : '${rupiah(asInt(room['monthly_price']))} / bulan',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isOccupied
                        ? const Color(0xFF514A5D)
                        : _primaryPurple,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              isOccupied ? 'Terisi' : 'Kosong',
              style: TextStyle(
                color: color,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 35, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.meeting_room_outlined,
            size: 42,
            color: Color(0xFFB9AFC4),
          ),
          SizedBox(height: 12),
          Text(
            'Belum ada kamar',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Color(0xFF514A5D),
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Data kamar akan ditampilkan di sini.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFF9992A1),
            ),
          ),
        ],
      ),
    );
  }
}
