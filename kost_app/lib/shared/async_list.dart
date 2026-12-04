import 'package:flutter/material.dart';

class AsyncList<T> extends StatelessWidget {
  final bool loading;
  final String? error;
  final List<T> items;
  final Future<void> Function() onRefresh;
  final Widget Function(BuildContext, T) itemBuilder;
  final String emptyText;

  const AsyncList({
    super.key,
    required this.loading,
    required this.error,
    required this.items,
    required this.onRefresh,
    required this.itemBuilder,
    this.emptyText = 'Belum ada data',
  });

  @override
  Widget build(BuildContext context) {
    if (loading && items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (error != null && items.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(error!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onRefresh, child: const Text('Coba lagi')),
          ],
        ),
      );
    }
    if (items.isEmpty) {
      return RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(children: [
          const SizedBox(height: 120),
          Center(child: Text(emptyText)),
        ]),
      );
    }
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.separated(
        padding: const EdgeInsets.only(bottom: 88),
        itemCount: items.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (ctx, i) => itemBuilder(ctx, items[i]),
      ),
    );
  }
}