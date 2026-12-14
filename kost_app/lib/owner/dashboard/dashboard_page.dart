import 'package:flutter/material.dart';

import '../../core/api_client.dart';
import 'finance_tab.dart';
import 'occupancy_tab.dart';
import 'punctuality_tab.dart';
import 'summary_tab.dart';
import '../../shared/owner_management_sheet.dart';
import '../../shared/owner_bottom_nav.dart';

import 'package:go_router/go_router.dart';

const Color primaryPurple = Color(0xFFA855E8);

class DashboardPage extends StatelessWidget {
  final ApiClient api;

  const DashboardPage({super.key, required this.api});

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
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        bottomNavigationBar: OwnerBottomNav(
          currentIndex: 3, // Sesuaikan dengan halaman
          onTap: (index) => _onNavigationTap(context, index),
        ),
        backgroundColor: const Color(0xFFF8F7FA),
        appBar: AppBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          elevation: 0,
          iconTheme: const IconThemeData(color: Color(0xFF333333)),
          title: const Text(
            'Dashboard',
            style: TextStyle(
              color: Color(0xFF333333),
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(52),
            child: Container(
              color: Colors.white,
              alignment: Alignment.centerLeft,
              child: const TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                indicatorColor: primaryPurple,
                indicatorWeight: 3,
                indicatorSize: TabBarIndicatorSize.label,
                labelColor: primaryPurple,
                unselectedLabelColor: Colors.grey,
                labelStyle: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
                unselectedLabelStyle: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
                dividerColor: Colors.transparent,
                tabs: [
                  Tab(text: 'Ringkasan'),
                  Tab(text: 'Keuangan'),
                  Tab(text: 'Kamar'),
                  Tab(text: 'Penyewa'),
                ],
              ),
            ),
          ),
        ),
        body: TabBarView(
          children: [
            SummaryTab(api: api),
            FinanceTab(api: api),
            OccupancyTab(api: api),
            PunctualityTab(api: api),
          ],
        ),
      ),
    );
  }
}
