import 'package:flutter/material.dart';

/// Bintang hanya untuk ditampilkan (mendukung setengah bintang untuk rata-rata).
class StarDisplay extends StatelessWidget {
  final double value; // 0-5
  final double size;
  const StarDisplay({super.key, required this.value, this.size = 20});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          Icon(
            value >= i
                ? Icons.star
                : (value >= i - 0.5 ? Icons.star_half : Icons.star_border),
            color: Colors.amber.shade700,
            size: size,
          ),
      ],
    );
  }
}

/// Bintang yang bisa diketuk untuk memilih skor 1-5.
class StarInput extends StatelessWidget {
  final int value; // 0 = belum dipilih
  final ValueChanged<int> onChanged;
  const StarInput({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 1; i <= 5; i++)
          IconButton(
            tooltip: '$i bintang',
            iconSize: 40,
            onPressed: () => onChanged(i),
            icon: Icon(
              value >= i ? Icons.star : Icons.star_border,
              color: Colors.amber.shade700,
            ),
          ),
      ],
    );
  }
}