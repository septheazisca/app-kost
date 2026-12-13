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