
import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/utils.dart';
import '../../shared/load_view.dart';

const Color _punctualPurple = Color(0xFFA855E8);
const Color _punctualBackground = Color(0xFFF7F5FA);

class PunctualityTab extends StatelessWidget {
  final ApiClient api;
  const PunctualityTab({super.key, required this.api});

  Future<List<Map<String, dynamic>>> _load() async {
    final res = await api.dio.get('/api/owner/dashboard/punctuality');
    return (res.data['data'] as List).cast<Map<String, dynamic>>();
  }

  @override
  Widget build(BuildContext context) {
    return LoadView<List<Map<String, dynamic>>>(
      loader: _load,
      builder: (ctx, rows) {
        final totalOnTime = rows.fold<int>(
          0,
          (sum, r) => sum + asInt(r['on_time']),
        );
        final totalLate = rows.fold<int>(
          0,
          (sum, r) => sum + asInt(r['late']),
        );
        final totalOverdue = rows.fold<int>(
          0,
          (sum, r) => sum + asInt(r['overdue']),
        );
        final activeCount =
            rows.where((r) => asInt(r['is_active']) == 1).length;

        final totalHistory = totalOnTime + totalLate;
        final punctuality = totalHistory == 0
            ? 0.0
            : totalOnTime / totalHistory;

        return Container(
          color: _punctualBackground,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
            children: [
              _buildOverview(
                totalOnTime: totalOnTime,
                totalLate: totalLate,
                totalOverdue: totalOverdue,
                punctuality: punctuality,
                totalHistory: totalHistory,
              ),
              const SizedBox(height: 14),

              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.people_alt_rounded,
                      title: 'Penyewa Aktif',
                      value: '$activeCount',
                      color: _punctualPurple,
                      background: const Color(0xFFF3EDFA),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.access_time_filled_rounded,
                      title: 'Tepat Waktu',
                      value: '$totalOnTime',
                      color: const Color(0xFF16A36A),
                      background: const Color(0xFFE7F7EF),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.warning_amber_rounded,
                      title: 'Menunggak',
                      value: '$totalOverdue',
                      color: const Color(0xFFE05252),
                      background: const Color(0xFFFFEEEE),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 25),

              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Riwayat Ketepatan Penyewa',
                      style: TextStyle(
                        fontSize: 17,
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
                      color: const Color(0xFFF0E5FA),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${rows.length} penyewa',
                      style: const TextStyle(
                        color: _punctualPurple,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              if (rows.isEmpty)
                _buildEmpty()
              else
                ...rows.map((r) {
                  return _buildTenantCard(r);
                }),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOverview({
    required int totalOnTime,
    required int totalLate,
    required int totalOverdue,
    required double punctuality,
    required int totalHistory,
  }) {
    final percentage = (punctuality * 100).round();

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
            color: _punctualPurple.withOpacity(0.2),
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
                  'Ketepatan Pembayaran',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.insights_rounded,
                      color: Colors.white,
                      size: 14,
                    ),
                    SizedBox(width: 5),
                    Text(
                      'Statistik',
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
                '$percentage%',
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
                  'pembayaran tepat waktu',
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
              value: punctuality,
              minHeight: 11,
              backgroundColor: Colors.white.withOpacity(0.25),
              valueColor: const AlwaysStoppedAnimation<Color>(
                Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              _overviewLabel(
                color: const Color(0xFFB9F2D1),
                label: 'Tepat waktu',
                value: totalOnTime,
              ),
              const Spacer(),
              _overviewLabel(
                color: const Color(0xFFFFD2A8),
                label: 'Terlambat',
                value: totalLate,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.13),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.receipt_long_rounded,
                  color: Colors.white,
                  size: 17,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '$totalHistory riwayat pembayaran tercatat',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (totalOverdue > 0)
                  Text(
                    '$totalOverdue tunggakan',
                    style: const TextStyle(
                      color: Color(0xFFFFD2D2),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _overviewLabel({
    required Color color,
    required String label,
    required int value,
  }) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          '$label ($value)',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
    required Color background,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 14,
      ),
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
          const SizedBox(height: 4),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: Color(0xFF625B6C),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTenantCard(Map<String, dynamic> r) {
    final onTime = asInt(r['on_time']);
    final late = asInt(r['late']);
    final overdue = asInt(r['overdue']);
    final active = asInt(r['is_active']) == 1;

    final total = onTime + late;
    final percentage = total == 0 ? 0.0 : onTime / total;

    final hasHistory = total > 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFF0EDF3)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 43,
                height: 43,
                decoration: BoxDecoration(
                  color: active
                      ? const Color(0xFFF3EDFA)
                      : const Color(0xFFF0EFF2),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  Icons.person_rounded,
                  color: active
                      ? _punctualPurple
                      : const Color(0xFF9992A1),
                  size: 23,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${r['full_name']}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF292333),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Kamar ${r['room_number']}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF898291),
                      ),
                    ),
                  ],
                ),
              ),
              if (!active)
                _statusChip(
                  label: 'Nonaktif',
                  color: const Color(0xFF77717F),
                  background: const Color(0xFFF0EFF2),
                )
              else if (overdue > 0)
                _statusChip(
                  label: 'Menunggak $overdue',
                  color: const Color(0xFFD94343),
                  background: const Color(0xFFFFEEEE),
                )
              else if (hasHistory)
                _statusChip(
                  label: 'Aman',
                  color: const Color(0xFF16A36A),
                  background: const Color(0xFFE7F7EF),
                ),
            ],
          ),
          const SizedBox(height: 17),
          Row(
            children: [
              _paymentInfo(
                label: 'Tepat waktu',
                value: '$onTime',
                color: const Color(0xFF16A36A),
              ),
              const SizedBox(width: 18),
              _paymentInfo(
                label: 'Terlambat',
                value: '$late',
                color: const Color(0xFFE69A27),
              ),
              const Spacer(),
              if (!hasHistory)
                const Text(
                  'Belum ada riwayat',
                  style: TextStyle(
                    color: Color(0xFF9992A1),
                    fontSize: 10,
                    fontStyle: FontStyle.italic,
                  ),
                ),
            ],
          ),
          if (hasHistory) ...[
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: percentage,
                minHeight: 7,
                backgroundColor: const Color(0xFFFFEBCB),
                valueColor: const AlwaysStoppedAnimation<Color>(
                  Color(0xFF16A36A),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                '${(percentage * 100).round()}% tepat waktu',
                style: const TextStyle(
                  color: Color(0xFF898291),
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _paymentInfo({
    required String label,
    required String value,
    required Color color,
  }) {
    return Row(
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 5),
        Text(
          '$label ',
          style: const TextStyle(
            color: Color(0xFF898291),
            fontSize: 10,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  Widget _statusChip({
    required String label,
    required Color color,
    required Color background,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 35,
        horizontal: 20,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.people_outline_rounded,
            size: 43,
            color: Color(0xFFB9AFC4),
          ),
          SizedBox(height: 12),
          Text(
            'Belum ada data penyewa',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Color(0xFF514A5D),
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Riwayat pembayaran penyewa akan ditampilkan di sini.',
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
