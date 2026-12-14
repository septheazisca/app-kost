import 'package:flutter/material.dart';
import '../core/api_client.dart';

class LoadView<T> extends StatefulWidget {
  final Future<T> Function() loader;
  final Widget Function(BuildContext context, T data) builder; // harus mengembalikan widget yang bisa di-scroll

  const LoadView({super.key, required this.loader, required this.builder});

  @override
  State<LoadView<T>> createState() => _LoadViewState<T>();
}

class _LoadViewState<T> extends State<LoadView<T>> {
  T? _data;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_data == null) setState(() => _loading = true);
    setState(() => _error = null);
    try {
      final d = await widget.loader();
      if (mounted) setState(() => _data = d);
    } catch (e) {
      if (mounted) setState(() => _error = errorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading && _data == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_data == null) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(_error ?? 'Terjadi kesalahan'),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: _load, child: const Text('Coba lagi')),
        ]),
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: widget.builder(context, _data as T),
    );
  }
}