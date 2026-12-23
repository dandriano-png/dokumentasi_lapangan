import 'package:image_picker/image_picker.dart';

/// Akses kamera dan galeri dengan kompresi gambar.
class KameraService {
  final ImagePicker _picker = ImagePicker();

  Future<String?> ambilDariKamera() => _ambil(ImageSource.camera);

  Future<String?> pilihDariGaleri() => _ambil(ImageSource.gallery);

  Future<String?> _ambil(ImageSource sumber) async {
    final hasil = await _picker.pickImage(
      source: sumber,
      maxWidth: 1600,
      imageQuality: 85,
    );
    return hasil?.path;
  }
}
