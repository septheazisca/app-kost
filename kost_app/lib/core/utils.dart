// CI4 mengirim angka dari MySQL sebagai string, jadi selalu baca lewat helper ini
int asInt(dynamic v) => int.parse('$v');