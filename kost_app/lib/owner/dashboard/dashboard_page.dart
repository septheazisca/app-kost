import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import 'finance_tab.dart';
import 'occupancy_tab.dart';
import 'punctuality_tab.dart';
import 'summary_tab.dart';

class DashboardPage extends StatelessWidget {
  final ApiClient api;
  const DashboardPage({super.key, required this.api});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Dashboard'),
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Ringkasan'),
              Tab(text: 'Keuangan'),
              Tab(text: 'Kamar'),
              Tab(text: 'Penyewa'),
            ],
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