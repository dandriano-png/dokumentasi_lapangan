/// Model satu foto dokumentasi lapangan.
class FotoDokumentasi {
  final String id;
  final String pathFoto;
  final String judul;
  final DateTime waktuAmbil;

  const FotoDokumentasi({
    required this.id,
    required this.pathFoto,
    required this.judul,
    required this.waktuAmbil,
  });

  factory FotoDokumentasi.dariPath(String pathFoto) {
    final s = DateTime.now();
    String dua(int n) => n.toString().padLeft(2, '0');
    return FotoDokumentasi(
      id: s.microsecondsSinceEpoch.toString(),
      pathFoto: pathFoto,
      judul: 'Foto ${dua(s.day)}-${dua(s.month)}-${s.year} '
          '${dua(s.hour)}:${dua(s.minute)}',
      waktuAmbil: s,
    );
  }

  FotoDokumentasi copyWith({String? judul}) => FotoDokumentasi(
        id: id,
        pathFoto: pathFoto,
        judul: judul ?? this.judul,
        waktuAmbil: waktuAmbil,
      );
}
