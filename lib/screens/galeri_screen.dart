import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/foto_dokumentasi.dart';
import '../providers/dokumentasi_provider.dart';
import '../utils/izin_perangkat.dart';
import '../widgets/empty_state.dart';
import '../widgets/foto_card.dart';
import 'detail_foto_screen.dart';
import 'kamera_preview_screen.dart';

enum Urutan { terbaru, terlama, judulAz, judulZa }

class GaleriScreen extends StatefulWidget {
  const GaleriScreen({super.key});

  @override
  State<GaleriScreen> createState() => _GaleriScreenState();
}

class _GaleriScreenState extends State<GaleriScreen> {
  final _cari = TextEditingController();
  final Set<String> _terpilih = {};
  Urutan _urutan = Urutan.terbaru;

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
  }

  List<FotoDokumentasi> _saring(List<FotoDokumentasi> asli) {
    final kata = _cari.text.trim().toLowerCase();
    final hasil =
        asli.where((f) => f.judul.toLowerCase().contains(kata)).toList();
    int judul(FotoDokumentasi a, FotoDokumentasi b) =>
        a.judul.toLowerCase().compareTo(b.judul.toLowerCase());
    hasil.sort((a, b) => switch (_urutan) {
          Urutan.terbaru => b.waktuAmbil.compareTo(a.waktuAmbil),
          Urutan.terlama => a.waktuAmbil.compareTo(b.waktuAmbil),
          Urutan.judulAz => judul(a, b),
          Urutan.judulZa => judul(b, a),
        });
    return hasil;
  }

  void _pilih(String id) => setState(() {
        if (!_terpilih.remove(id)) _terpilih.add(id);
      });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DokumentasiProvider>();
    final daftar = _saring(provider.daftarFoto);
    final seleksi = _terpilih.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        leading: seleksi
            ? IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => setState(_terpilih.clear),
              )
            : null,
        title: Text(seleksi
            ? '${_terpilih.length} terpilih'
            : 'Dokumentasi Lapangan'),
        actions: [
          if (_terpilih.length == 1)
            IconButton(
              tooltip: 'Ubah Judul',
              icon: const Icon(Icons.edit),
              onPressed: _ubahJudul,
            ),
          if (seleksi)
            IconButton(
              tooltip: 'Hapus',
              icon: const Icon(Icons.delete),
              onPressed: _hapusTerpilih,
            )
          else ...[
            IconButton(
              tooltip: 'Pratinjau kamera',
              icon: const Icon(Icons.videocam),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const KameraPreviewScreen()),
              ),
            ),
            PopupMenuButton<Urutan>(
              icon: const Icon(Icons.sort),
              initialValue: _urutan,
              onSelected: (u) => setState(() => _urutan = u),
              itemBuilder: (_) => const [
                PopupMenuItem(value: Urutan.terbaru, child: Text('Terbaru')),
                PopupMenuItem(value: Urutan.terlama, child: Text('Terlama')),
                PopupMenuItem(value: Urutan.judulAz, child: Text('Judul A–Z')),
                PopupMenuItem(value: Urutan.judulZa, child: Text('Judul Z–A')),
              ],
            ),
          ],
        ],
      ),
      body: provider.kosong
          ? const EmptyState()
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    controller: _cari,
                    enabled: !seleksi,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      hintText: 'Cari judul foto',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                Expanded(
                  child: daftar.isEmpty
                      ? const Center(child: Text('Foto tidak ditemukan'))
                      : GridView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 0.85,
                          ),
                          itemCount: daftar.length,
                          itemBuilder: (_, i) => _item(daftar[i]),
                        ),
                ),
              ],
            ),
      floatingActionButton: seleksi
          ? null
          : FloatingActionButton(
              onPressed: provider.sedangMemuat ? null : _pilihSumber,
              child: provider.sedangMemuat
                  ? const CircularProgressIndicator()
                  : const Icon(Icons.add_a_photo),
            ),
    );
  }

  Widget _item(FotoDokumentasi foto) {
    return Dismissible(
      key: ValueKey(foto.id),
      direction: _terpilih.isEmpty
          ? DismissDirection.endToStart
          : DismissDirection.none,
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (_) => _konfirmasi('Hapus foto "${foto.judul}"?'),
      onDismissed: (_) {
        context.read<DokumentasiProvider>().hapusFoto(foto.id);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Foto "${foto.judul}" dihapus')),
        );
      },
      child: FotoCard(
        foto: foto,
        terpilih: _terpilih.contains(foto.id),
        onTap: () {
          if (_terpilih.isNotEmpty) {
            _pilih(foto.id);
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    DetailFotoScreen(foto: foto, pathFoto: foto.pathFoto),
              ),
            );
          }
        },
        onLongPress: () => _pilih(foto.id),
      ),
    );
  }

  Future<bool> _konfirmasi(String pesan,
      {String judul = 'Konfirmasi Hapus', String ya = 'Hapus'}) async {
    final hasil = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(judul),
        content: Text(pesan),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Batal')),
          TextButton(
              onPressed: () => Navigator.pop(c, true), child: Text(ya)),
        ],
      ),
    );
    return hasil ?? false;
  }

  Future<void> _hapusTerpilih() async {
    final ya = await _konfirmasi('Hapus ${_terpilih.length} foto terpilih?');
    if (!ya || !mounted) return;
    context.read<DokumentasiProvider>().hapusBanyak({..._terpilih});
    setState(_terpilih.clear);
  }

  Future<void> _ubahJudul() async {
    final provider = context.read<DokumentasiProvider>();
    final foto =
        provider.daftarFoto.firstWhere((f) => f.id == _terpilih.first);
    var teks = foto.judul;
    final kunci = GlobalKey<FormState>();
    final baru = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Ubah Judul'),
        content: Form(
          key: kunci,
          child: TextFormField(
            initialValue: foto.judul,
            autofocus: true,
            onChanged: (v) => teks = v,
            validator: (v) => (v ?? '').trim().isEmpty
                ? 'Judul tidak boleh kosong'
                : null,
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c), child: const Text('Batal')),
          TextButton(
            onPressed: () {
              if (kunci.currentState!.validate()) {
                Navigator.pop(c, teks.trim());
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (baru == null || !mounted) return;
    provider.ubahJudul(foto.id, baru);
    setState(_terpilih.clear);
  }

  void _pilihSumber() {
    showModalBottomSheet<void>(
      context: context,
      builder: (c) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Ambil dari Kamera'),
              onTap: () {
                Navigator.pop(c);
                _tambah(true);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Pilih dari Galeri'),
              onTap: () {
                Navigator.pop(c);
                _tambah(false);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _tambah(bool kamera) async {
    final status = kamera ? await mintaIzinKamera() : await mintaIzinGaleri();
    if (!mounted) return;
    if (status == StatusIzin.ditolak) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Izin ditolak. Aktifkan izin untuk melanjutkan.')));
      return;
    }
    if (status == StatusIzin.ditolakPermanen) {
      final buka = await _konfirmasi(
          'Aktifkan izin melalui Pengaturan aplikasi.',
          judul: 'Izin Diperlukan',
          ya: 'Buka Pengaturan');
      if (buka) await bukaPengaturanAplikasi();
      return;
    }
    final provider = context.read<DokumentasiProvider>();
    kamera
        ? await provider.tambahDariKamera()
        : await provider.tambahDariGaleri();
  }
}
