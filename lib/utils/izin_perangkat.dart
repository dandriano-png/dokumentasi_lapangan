import 'package:permission_handler/permission_handler.dart';

enum StatusIzin { diizinkan, ditolak, ditolakPermanen }

Future<StatusIzin> mintaIzinKamera() async =>
    _petakan(await Permission.camera.request());

Future<StatusIzin> mintaIzinGaleri() async =>
    _petakan(await Permission.photos.request());

StatusIzin _petakan(PermissionStatus s) {
  if (s.isGranted || s.isLimited) return StatusIzin.diizinkan;
  if (s.isPermanentlyDenied || s.isRestricted) {
    return StatusIzin.ditolakPermanen;
  }
  return StatusIzin.ditolak;
}

Future<void> bukaPengaturanAplikasi() async {
  await openAppSettings();
}
