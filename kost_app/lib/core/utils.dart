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