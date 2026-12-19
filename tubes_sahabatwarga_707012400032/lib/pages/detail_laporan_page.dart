import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/laporan_cubit.dart';
import '../cubit/laporan_state.dart';
import '../models/laporan_model.dart';

class DetailLaporanPage extends StatelessWidget {
  const DetailLaporanPage({super.key, required this.laporanId});

  final String laporanId;

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Selesai':
        return Colors.green.shade700;
      case 'Diproses':
        return Colors.blue.shade700;
      case 'Menunggu':
      default:
        return Colors.amber.shade800;
    }
  }

  Color _getPrioritasColor(String prioritas) {
    switch (prioritas) {
      case 'Tinggi':
        return Colors.red.shade700;
      case 'Sedang':
        return Colors.orange.shade800;
      case 'Rendah':
      default:
        return Colors.teal.shade700;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LaporanCubit, LaporanState>(
      builder: (context, state) {
        final matching = state.items.where((e) => e.id == laporanId);
        if (matching.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detail Pengaduan')),
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.info_outline, size: 64, color: Colors.grey),
                  const SizedBox(height: 12),
                  const Text('Laporan tidak ditemukan atau telah dihapus.'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Kembali'),
                  ),
                ],
              ),
            ),
          );
        }

        final LaporanModel laporan = matching.first;

        return Scaffold(
          appBar: AppBar(
            title: Text('Pengaduan #${laporan.id}'),
            actions: [
              IconButton(
                tooltip: 'Hapus Laporan',
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Konfirmasi Hapus'),
                      content: Text('Apakah Anda yakin ingin menghapus laporan "${laporan.judul}"?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('Batal'),
                        ),
                        FilledButton(
                          style: FilledButton.styleFrom(backgroundColor: Colors.red),
                          onPressed: () async {
                            Navigator.pop(ctx);
                            try {
                              await context.read<LaporanCubit>().hapusLaporan(laporan.id);
                            } catch (error) {
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Gagal menghapus laporan: $error')),
                              );
                              return;
                            }
                            if (!context.mounted) return;
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Laporan berhasil dihapus.')),
                            );
                          },
                          child: const Text('Hapus'),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header Status Card
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: _getStatusColor(laporan.status).withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                'Status: ${laporan.status}',
                                style: TextStyle(
                                  color: _getStatusColor(laporan.status),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: _getPrioritasColor(laporan.prioritas).withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                'Prioritas ${laporan.prioritas}',
                                style: TextStyle(
                                  color: _getPrioritasColor(laporan.prioritas),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          laporan.judul,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.calendar_today_outlined, size: 14, color: Colors.grey),
                            const SizedBox(width: 4),
                            Text(
                              '${laporan.tanggal} - ${laporan.waktu}',
                              style: const TextStyle(fontSize: 12, color: Colors.black54),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Detail Information Card
                Card(
                  elevation: 1,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Informasi Pengaduan',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const Divider(height: 24),
                        _buildInfoRow(Icons.category_outlined, 'Kategori', laporan.kategori),
                        const SizedBox(height: 12),
                        _buildInfoRow(Icons.local_police_outlined, 'Tujuan Penanganan', laporan.polsek),
                        const SizedBox(height: 12),
                        _buildInfoRow(Icons.location_on_outlined, 'Lokasi Kejadian', laporan.alamat),
                        const SizedBox(height: 12),
                        _buildInfoRow(Icons.person_outline, 'Pelapor', laporan.pelapor),
                        const SizedBox(height: 12),
                        _buildInfoRow(Icons.phone_outlined, 'No. Telepon', laporan.notelp),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Deskripsi Kejadian
                Card(
                  elevation: 1,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Deskripsi Rinci Insiden',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          laporan.deskripsi,
                          style: const TextStyle(fontSize: 14, height: 1.5),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Tombol Update Status Tindak Lanjut (Reaktif via Cubit)
                const Text(
                  'Perbarui Status Penanganan (Simulasi Petugas):',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black54),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: laporan.status == 'Diproses'
                            ? null
                            : () async {
                                try {
                                  await context.read<LaporanCubit>().updateStatus(laporan.id, 'Diproses');
                                } catch (error) {
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Gagal memperbarui status: $error')),
                                  );
                                  return;
                                }
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Status diubah menjadi: Diproses')),
                                );
                              },
                        child: const Text('Tandai Diproses'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton(
                        onPressed: laporan.status == 'Selesai'
                            ? null
                            : () async {
                                try {
                                  await context.read<LaporanCubit>().updateStatus(laporan.id, 'Selesai');
                                } catch (error) {
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Gagal memperbarui status: $error')),
                                  );
                                  return;
                                }
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Status diubah menjadi: Selesai')),
                                );
                              },
                        child: const Text('Tandai Selesai'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Colors.blueGrey),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: Text(label, style: const TextStyle(color: Colors.black54, fontSize: 13)),
        ),
        Expanded(
          flex: 3,
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
        ),
      ],
    );
  }
}
