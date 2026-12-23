import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/foto_dokumentasi.dart';
import '../providers/dokumentasi_provider.dart';
import '../utils/izin_perangkat.dart';

class KameraPreviewScreen extends StatefulWidget {
  const KameraPreviewScreen({super.key});

  @override
  State<KameraPreviewScreen> createState() => _KameraPreviewScreenState();
}

class _KameraPreviewScreenState extends State<KameraPreviewScreen> {
  CameraController? _controller;
  String? _pesan;
  bool _memotret = false;

  @override
  void initState() {
    super.initState();
    _siapkan();
  }

  Future<void> _siapkan() async {
    final status = await mintaIzinKamera();
    if (!mounted) return;
    if (status != StatusIzin.diizinkan) {
      setState(() => _pesan =
          'Izin kamera ditolak. Aktifkan izin kamera di Pengaturan.');
      return;
    }
    try {
      final kamera = await availableCameras();
      if (!mounted) return;
      final belakang = kamera.firstWhere(
        (k) => k.lensDirection == CameraLensDirection.back,
        orElse: () => kamera.first,
      );
      final c = CameraController(belakang, ResolutionPreset.high,
          enableAudio: false);
      _controller = c;
      await c.initialize();
      if (mounted) setState(() {});
    } catch (e) {
      if (mounted) setState(() => _pesan = 'Kamera tidak dapat dibuka: $e');
    }
  }

  Future<void> _ambil() async {
    if (_memotret) return;
    _memotret = true;
    try {
      final hasil = await _controller!.takePicture();
      if (!mounted) return;
      context
          .read<DokumentasiProvider>()
          .tambahFoto(FotoDokumentasi.dariPath(hasil.path));
      Navigator.pop(context);
    } on CameraException catch (e) {
      _memotret = false;
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mengambil foto: ${e.description}')));
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final siap = _controller?.value.isInitialized ?? false;
    return Scaffold(
      appBar: AppBar(title: const Text('Pratinjau Kamera')),
      body: Center(
        child: _pesan != null
            ? Text(_pesan!, textAlign: TextAlign.center)
            : siap
                ? CameraPreview(_controller!)
                : const CircularProgressIndicator(),
      ),
      floatingActionButton: siap
          ? FloatingActionButton(
              onPressed: _ambil, child: const Icon(Icons.camera))
          : null,
    );
  }
}
