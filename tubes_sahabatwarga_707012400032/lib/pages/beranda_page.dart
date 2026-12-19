import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/berita_favorit_cubit.dart';
import '../cubit/laporan_cubit.dart';
import '../cubit/laporan_state.dart';
import '../models/berita_data.dart';
import '../navigation/app_routes.dart';

class BerandaPage extends StatelessWidget {
  const BerandaPage({super.key, required this.onNavigateTab});

  final void Function(int) onNavigateTab;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Banner Sambutan Warga
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0F172A), Color(0xFF1E3A8A), Color(0xFF1D4ED8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.withValues(alpha: 0.2),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Halo, Anakin Luthfi Amanza! 👋',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Portal Kamtibmas & Pengaduan Warga',
                            style: TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.shield, color: Colors.amber, size: 28),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  'Kawal rasa aman dan ketertiban lingkungan Anda bersama Polresta Bandung & jajaran Polsek.',
                  style: TextStyle(color: Colors.white, fontSize: 13, height: 1.4),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber.shade700,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: () => onNavigateTab(1),
                      icon: const Icon(Icons.add_circle_outline, size: 18),
                      label: const Text('Buat Pengaduan'),
                    ),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white60),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: () => onNavigateTab(2),
                      icon: const Icon(Icons.history, size: 18),
                      label: const Text('Laporan Saya'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // 2. Statistik Realtime Laporan Warga (Membaca LaporanCubit via BlocSelector)
          const Text(
            'Statistik Pengaduan Saya',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              // Kartu 1: Total Laporan
              Expanded(
                child: BlocSelector<LaporanCubit, LaporanState, int>(
                  selector: (state) => state.totalLaporan,
                  builder: (context, total) {
                    return _buildStatCard(
                      title: 'Total Laporan',
                      count: total,
                      icon: Icons.assignment_outlined,
                      color: Colors.indigo,
                    );
                  },
                ),
              ),
              const SizedBox(width: 8),

              // Kartu 2: Sedang Diproses
              Expanded(
                child: BlocSelector<LaporanCubit, LaporanState, int>(
                  selector: (state) => state.totalDiproses,
                  builder: (context, diproses) {
                    return _buildStatCard(
                      title: 'Diproses',
                      count: diproses,
                      icon: Icons.sync,
                      color: Colors.blue.shade700,
                    );
                  },
                ),
              ),
              const SizedBox(width: 8),

              // Kartu 3: Selesai
              Expanded(
                child: BlocSelector<LaporanCubit, LaporanState, int>(
                  selector: (state) => state.totalSelesai,
                  builder: (context, selesai) {
                    return _buildStatCard(
                      title: 'Selesai',
                      count: selesai,
                      icon: Icons.check_circle_outline,
                      color: Colors.green.shade700,
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // 3. Menu Akses Cepat
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Layanan Cepat',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              TextButton(
                onPressed: () => Navigator.pushNamed(context, AppRoutes.kotakTinjauan),
                child: const Text('Kotak Tinjauan >'),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 12,
            children: [
              _buildQuickAction(
                context,
                icon: Icons.edit_calendar_outlined,
                label: 'Lapor Kejahatan',
                onTap: () => onNavigateTab(1),
              ),
              _buildQuickAction(
                context,
                icon: Icons.local_police_outlined,
                label: 'Daftar Polsek',
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Menampilkan posko jajaran Polsek Kabupaten Bandung')),
                  );
                },
              ),
              _buildQuickAction(
                context,
                icon: Icons.newspaper_outlined,
                label: 'Kamtibmas',
                onTap: () => onNavigateTab(3),
              ),
              _buildQuickAction(
                context,
                icon: Icons.rate_review_outlined,
                label: 'Aspirasi',
                onTap: () => Navigator.pushNamed(context, AppRoutes.kotakTinjauan),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // 4. Daftar Berita Kamtibmas Terkini (Membaca & Mengubah BeritaFavoritCubit)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Kabar Kamtibmas & Edukasi',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              BlocSelector<BeritaFavoritCubit, Set<int>, int>(
                selector: (state) => state.length,
                builder: (context, count) {
                  return Text(
                    'Favorit: $count Berita',
                    style: const TextStyle(fontSize: 12, color: Colors.blueGrey, fontWeight: FontWeight.bold),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 8),

          // List Berita dengan tombol Favorite / Bintang
          ...daftarBeritaKamtibmas.map((berita) {
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            berita.kategori,
                            style: TextStyle(
                              color: Colors.blue.shade800,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                          ),
                        ),
                        const Spacer(),

                        // Tombol Favorite / Bintang (Membaca BeritaFavoritCubit via BlocSelector)
                        BlocSelector<BeritaFavoritCubit, Set<int>, bool>(
                          selector: (favorites) => favorites.contains(berita.id),
                          builder: (context, isFav) {
                            return IconButton(
                              tooltip: isFav ? 'Hapus Favorit' : 'Simpan ke Favorit',
                              icon: Icon(
                                isFav ? Icons.star : Icons.star_border,
                                color: isFav ? Colors.amber : Colors.grey,
                              ),
                              onPressed: () async {
                                try {
                                  await context
                                      .read<BeritaFavoritCubit>()
                                      .toggleFavorit(berita.id);
                                } catch (error) {
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Gagal menyimpan berita favorit: $error',
                                      ),
                                    ),
                                  );
                                  return;
                                }
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    duration: const Duration(milliseconds: 900),
                                    content: Text(
                                      isFav
                                          ? 'Berita dihapus dari favorit'
                                          : 'Berita ditambahkan ke favorit!',
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      berita.judul,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      berita.deskripsi,
                      style: const TextStyle(fontSize: 13, color: Colors.black87),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(Icons.person_pin_outlined, size: 14, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          '${berita.penulis} • ${berita.tanggal}',
                          style: const TextStyle(fontSize: 11, color: Colors.black54),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required int count,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 6),
            Text(
              count.toString(),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              title,
              style: const TextStyle(fontSize: 11, color: Colors.black54),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickAction(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: 78,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: Colors.blue.shade50,
                child: Icon(icon, color: const Color(0xFF1E3A8A), size: 22),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
