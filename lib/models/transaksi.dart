class TransaksiModel {
  final String id;
  final double nominal;
  final String kategori;
  final DateTime tanggal;
  final String jenis;

  TransaksiModel({
    required this.id,
    required this.nominal,
    required this.kategori,
    required this.tanggal,
    required this.jenis,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nominal': nominal,
      'kategori': kategori,
      'tanggal': tanggal.toIso8601String(),
      'jenis': jenis,
    };
  }

  factory TransaksiModel.fromJson(Map<String, dynamic> json) {
    return TransaksiModel(
      id: json['id'],
      nominal: json['nominal'],
      kategori: json['kategori'],
      tanggal: DateTime.parse(json['tanggal']),
      jenis: json['jenis'],
    );
  }
}
