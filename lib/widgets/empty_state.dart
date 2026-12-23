import 'package:flutter/material.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.photo_camera_outlined, size: 72),
            SizedBox(height: 16),
            Text('Belum ada foto dokumentasi'),
            SizedBox(height: 8),
            Text(
              'Ketuk tombol tambah untuk mengambil atau memilih foto.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
