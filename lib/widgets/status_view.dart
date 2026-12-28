import 'package:flutter/material.dart';

/// Tampilan saat data sedang dimuat.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.pesan = 'Memuat data...'});

  final String pesan;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
          const SizedBox(height: 12),
          Text(
            pesan,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
          ),
        ],
      ),
    );
  }
}

/// Tampilan saat terjadi error, dengan tombol "Coba Lagi".
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.pesan, this.onCobaLagi});

  final String pesan;
  final VoidCallback? onCobaLagi;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.cloud_off_outlined, size: 40, color: Color(0xFFB91C1C)),
          const SizedBox(height: 10),
          Text(
            pesan,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: Color(0xFF475569), height: 1.4),
          ),
          if (onCobaLagi != null) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onCobaLagi,
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Coba Lagi'),
            ),
          ],
        ],
      ),
    );
  }
}

/// Tampilan saat data kosong.
class EmptyView extends StatelessWidget {
  const EmptyView({
    super.key,
    required this.pesan,
    this.icon = Icons.inbox_outlined,
    this.aksi,
    this.labelAksi,
  });

  final String pesan;
  final IconData icon;
  final VoidCallback? aksi;
  final String? labelAksi;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 40, color: const Color(0xFF94A3B8)),
          const SizedBox(height: 10),
          Text(
            pesan,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: Color(0xFF64748B), height: 1.4),
          ),
          if (aksi != null && labelAksi != null) ...[
            const SizedBox(height: 12),
            FilledButton(onPressed: aksi, child: Text(labelAksi!)),
          ],
        ],
      ),
    );
  }
}

/// Menampilkan SnackBar hijau (berhasil) atau merah (gagal).
void tampilkanPesan(BuildContext context, String pesan, {bool gagal = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(pesan),
        backgroundColor: gagal ? const Color(0xFFB91C1C) : const Color(0xFF15803D),
        behavior: SnackBarBehavior.floating,
      ),
    );
}

/// Dialog konfirmasi umum (dipakai untuk hapus / batalkan).
Future<bool> tanyaKonfirmasi(
  BuildContext context, {
  required String judul,
  required String isi,
  String labelYa = 'Ya',
  String labelTidak = 'Tidak',
  bool berbahaya = true,
}) async {
  final hasil = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(judul),
      content: Text(isi),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(labelTidak),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          style: TextButton.styleFrom(
            foregroundColor: berbahaya ? Colors.red : null,
          ),
          child: Text(labelYa),
        ),
      ],
    ),
  );
  return hasil ?? false;
}

/// Overlay loading sederhana saat menyimpan data.
Future<T> denganLoading<T>(BuildContext context, Future<T> Function() proses) async {
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const PopScope(
      canPop: false,
      child: Center(child: CircularProgressIndicator()),
    ),
  );
  try {
    return await proses();
  } finally {
    if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
  }
}
