import 'dart:io';
import 'package:flutter/material.dart';

import '../models/foto_dokumentasi.dart';

class DetailFotoScreen extends StatefulWidget {
  const DetailFotoScreen(
      {super.key, required this.foto, required this.pathFoto});

  final FotoDokumentasi foto;
  final String pathFoto;

  @override
  State<DetailFotoScreen> createState() => _DetailFotoScreenState();
}

class _DetailFotoScreenState extends State<DetailFotoScreen> {
  final _controller = TransformationController();
  bool _tampilOverlay = true;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _alihZoom() {
    _controller.value = _controller.value.isIdentity()
        ? Matrix4.diagonal3Values(2.5, 2.5, 1)
        : Matrix4.identity();
  }

  String get _waktu {
    final w = widget.foto.waktuAmbil;
    String dua(int n) => n.toString().padLeft(2, '0');
    return '${dua(w.day)}-${dua(w.month)}-${w.year} '
        '${dua(w.hour)}:${dua(w.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.foto.judul),
        actions: [
          IconButton(
            tooltip: 'Tampilkan/sembunyikan keterangan',
            icon: Icon(
                _tampilOverlay ? Icons.visibility : Icons.visibility_off),
            onPressed: () => setState(() => _tampilOverlay = !_tampilOverlay),
          ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            onDoubleTap: _alihZoom,
            child: InteractiveViewer(
              transformationController: _controller,
              minScale: 1,
              maxScale: 4,
              child: Image.file(
                File(widget.pathFoto),
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.broken_image, size: 64),
              ),
            ),
          ),
          if (_tampilOverlay)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                color: Colors.black54,
                padding: const EdgeInsets.all(16),
                child: SafeArea(
                  top: false,
                  child: Text(
                    '${widget.foto.judul}\nDiambil pada $_waktu',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
