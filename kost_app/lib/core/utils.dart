// CI4 mengirim angka dari MySQL sebagai string, jadi selalu baca lewat helper ini
int asInt(dynamic v) => int.parse('$v');

// 1200000 -> "Rp 1.200.000"
String rupiah(int v) {
  final s = v.abs().toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
    buf.write(s[i]);
  }
  return 'Rp ${v < 0 ? '-' : ''}$buf';
}

// DateTime -> "2026-12-04" (format yang dipakai API)
String ymd(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

// "2026-12-04" -> "04/12/2026"
String dmy(String? s) {
  if (s == null || s.length < 10) return '-';
  return '${s.substring(8, 10)}/${s.substring(5, 7)}/${s.substring(0, 4)}';
}

const _monthNames = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
];

// "2026-12" -> "Desember 2026"
String periodLabel(String p) {
  if (p.length != 7) return p;
  final m = int.tryParse(p.substring(5, 7)) ?? 0;
  if (m < 1 || m > 12) return p;
  return '${_monthNames[m - 1]} ${p.substring(0, 4)}';
}

// Bulan depan, bulan ini, lalu mundur: ["2027-01", "2026-12", "2026-11", ...]
List<String> recentPeriods({int back = 12}) {
  final now = DateTime.now();
  final out = <String>[];
  for (var i = -1; i < back; i++) {
    final d = DateTime(now.year, now.month - i);
    out.add('${d.year}-${d.month.toString().padLeft(2, '0')}');
  }
  return out;
}