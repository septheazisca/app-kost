import 'package:flutter/material.dart';

import '../../core/api_client.dart';
import '../../core/utils.dart';
import '../../shared/load_view.dart';
import '../../shared/star_rating.dart';
import '../../shared/owner_management_sheet.dart';
import '../../shared/owner_bottom_nav.dart';

import 'package:go_router/go_router.dart';

const Color primaryPurple = Color(0xFFA855E8);
const Color lightPurple = Color(0xFFF3EDFA);
const Color pageBackground = Color(0xFFF8F7FA);

class OwnerRatingPage extends StatelessWidget {
  final ApiClient api;

  const OwnerRatingPage({super.key, required this.api});

  Future<Map<String, dynamic>> _load() async {
    final res = await api.dio.get('/api/owner/ratings');
    return res.data['data'] as Map<String, dynamic>;
  }

  void _onNavigationTap(BuildContext context, int index) {
    if (index == 3) {
      OwnerManagementSheet.show(context);
      return;
    }

    switch (index) {
      case 0:
        context.go('/owner');
        break;
      case 1:
        context.go('/owner/invoices');
        break;
      case 2:
        context.go('/owner/payments');
        break;
      case 4:
        context.go('/owner/settings');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: OwnerBottomNav(
        currentIndex: 3, // Sesuaikan dengan halaman
        onTap: (index) => _onNavigationTap(context, index),
      ),
      backgroundColor: pageBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Rating Penyewa',
          style: TextStyle(
            color: Color(0xFF333333),
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        iconTheme: const IconThemeData(color: Color(0xFF333333)),
      ),
      body: LoadView<Map<String, dynamic>>(
        loader: _load,
        builder: (ctx, d) {
          final count = asInt(d['count']);
          final average = d['average'] == null
              ? 0.0
              : double.parse('${d['average']}');

          final ratings = (d['ratings'] as List).cast<Map<String, dynamic>>();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Ringkasan rating
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFC16BEA), Color(0xFFA855E8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    const Text(
                      'Penilaian Penyewa',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      average.toStringAsFixed(1),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 42,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    StarDisplay(value: average, size: 27),
                    const SizedBox(height: 10),
                    Text(
                      count == 0
                          ? 'Belum ada ulasan'
                          : 'Berdasarkan $count ulasan penyewa',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              // Judul daftar ulasan
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Ulasan Penyewa',
                      style: TextStyle(
                        color: Color(0xFF333333),
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: lightPurple,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '$count ulasan',
                      style: const TextStyle(
                        color: primaryPurple,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Daftar ulasan
              if (ratings.isEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 30,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Column(
                    children: [
                      Icon(
                        Icons.rate_review_outlined,
                        color: primaryPurple,
                        size: 42,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Belum Ada Ulasan',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF333333),
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Ulasan dari penyewa akan muncul di sini.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey, fontSize: 13),
                      ),
                    ],
                  ),
                )
              else
                for (final r in ratings) _ratingCard(r),

              const SizedBox(height: 16),
            ],
          );
        },
      ),
    );
  }

  Widget _ratingCard(Map<String, dynamic> r) {
    final score = asInt(r['score']).toDouble();
    final comment = r['comment']?.toString();

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Nama penyewa dan kamar
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: lightPurple,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.person_outline,
                  color: primaryPurple,
                  size: 23,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      r['tenant_name']?.toString() ?? '-',
                      style: const TextStyle(
                        color: Color(0xFF333333),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Kamar ${r['room_number'] ?? '-'}',
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.star_rounded,
                color: Color(0xFFFFB300),
                size: 18,
              ),
              const SizedBox(width: 3),
              Text(
                score.toStringAsFixed(0),
                style: const TextStyle(
                  color: Color(0xFF333333),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Periode dan bintang
          Row(
            children: [
              Expanded(
                child: Text(
                  periodLabel(r['period']),
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ),
              StarDisplay(value: score, size: 18),
            ],
          ),

          if (comment != null && comment.trim().isNotEmpty) ...[
            const SizedBox(height: 13),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: pageBackground,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                comment,
                style: const TextStyle(
                  color: Color(0xFF555555),
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
