import 'package:flutter/foundation.dart';

import '../models/foto_dokumentasi.dart';
import '../services/kamera_service.dart';

class DokumentasiProvider extends ChangeNotifier {
  DokumentasiProvider({KameraService? kameraService})
      : _service = kameraService ?? KameraService();

  final KameraService _service;
  final List<FotoDokumentasi> _daftar = [];
  bool _memuat = false;

  List<FotoDokumentasi> get daftarFoto => List.unmodifiable(_daftar);
  bool get sedangMemuat => _memuat;
  bool get kosong => _daftar.isEmpty;

  Future<bool> tambahDariKamera() => _ambil(_service.ambilDariKamera);
  Future<bool> tambahDariGaleri() => _ambil(_service.pilihDariGaleri);

  Future<bool> _ambil(Future<String?> Function() aksi) async {
    _memuat = true;
    notifyListeners();
    try {
      final path = await aksi();
      if (path == null) return false;
      _daftar.insert(0, FotoDokumentasi.dariPath(path));
      return true;
    } finally {
      _memuat = false;
      notifyListeners();
    }
  }

  void tambahFoto(FotoDokumentasi foto) {
    _daftar.insert(0, foto);
    notifyListeners();
  }

  void hapusFoto(String id) => hapusBanyak({id});

  void hapusBanyak(Set<String> ids) {
    _daftar.removeWhere((f) => ids.contains(f.id));
    notifyListeners();
  }

  void ubahJudul(String id, String judulBaru) {
    final i = _daftar.indexWhere((f) => f.id == id);
    if (i == -1) return;
    _daftar[i] = _daftar[i].copyWith(judul: judulBaru);
    notifyListeners();
  }
}
