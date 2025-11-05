class FeedbackItem {
  final String name;
  final String nim;
  final String fakultas;
  final List<String> fasilitas;
  final double nilai;
  final String jenis;
  final String pesan;
  final bool setuju;

  FeedbackItem({
    required this.name,
    required this.nim,
    required this.fakultas,
    required this.fasilitas,
    required this.nilai,
    required this.jenis,
    required this.pesan,
    required this.setuju,
  });

  // ✅ Konversi ke JSON Map
  Map<String, dynamic> toJson() => {
    'name': name,
    'nim': nim,
    'fakultas': fakultas,
    'fasilitas': fasilitas,
    'nilai': nilai,
    'jenis': jenis,
    'pesan': pesan,
    'setuju': setuju,
  };

  // ✅ Buat objek dari JSON
  factory FeedbackItem.fromJson(Map<String, dynamic> json) => FeedbackItem(
    name: json['name'],
    nim: json['nim'],
    fakultas: json['fakultas'],
    fasilitas: List<String>.from(json['fasilitas']),
    nilai: (json['nilai'] as num).toDouble(),
    jenis: json['jenis'],
    pesan: json['pesan'],
    setuju: json['setuju'],
  );
}
