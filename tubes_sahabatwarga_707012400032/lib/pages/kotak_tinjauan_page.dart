import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/berita_favorit_cubit.dart';
import '../models/berita_data.dart';
import '../models/berita_model.dart';

class KotakTinjauanPage extends StatefulWidget {
  const KotakTinjauanPage({super.key});

  @override
  State<KotakTinjauanPage> createState() => _KotakTinjauanPageState();
}

class _KotakTinjauanPageState extends State<KotakTinjauanPage> {
  final _feedbackController = TextEditingController();
  final _namaController = TextEditingController(text: 'Anakin Luthfi Amanza');
  int _rating = 5;

  final List<Map<String, dynamic>> _daftarUlasan = [
    {
      'nama': 'Budi Santoso',
      'ulasan':
          'Respon kepolisian sangat cepat dan tanggap saat patroli malam.',
      'rating': 5,
      'tanggal': '13 Oktober 2026',
    },
    {
      'nama': 'Siti Rahma',
      'ulasan': 'Aplikasi Sahabat Warga sangat membantu pelaporan tanpa ribet.',
      'rating': 5,
      'tanggal': '14 Oktober 2026',
    },
  ];

  @override
  void dispose() {
    _feedbackController.dispose();
    _namaController.dispose();
    super.dispose();
  }

  void _kirimFeedback() {
    if (_feedbackController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan tulis ulasan atau aspirasi Anda.'),
        ),
      );
      return;
    }

    setState(() {
      _daftarUlasan.insert(0, {
        'nama': _namaController.text,
        'ulasan': _feedbackController.text.trim(),
        'rating': _rating,
        'tanggal': 'Hari ini',
      });
      _feedbackController.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Terima kasih, aspirasi Anda berhasil dikirim!'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Kotak Tinjauan Warga'),
          bottom: const TabBar(
            tabs: [
              Tab(
                icon: Icon(Icons.rate_review_outlined),
                text: 'Aspirasi & Ulasan',
              ),
              Tab(icon: Icon(Icons.bookmark_outline), text: 'Berita Disimpan'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Tab 1: Aspirasi & Ulasan
            SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Sampaikan Masukan atau Ulasan',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Bantu kami meningkatkan kualitas layanan publik kepolisian di lingkungan Anda.',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              const Text('Penilaian: '),
                              ...List.generate(5, (index) {
                                return IconButton(
                                  visualDensity: VisualDensity.compact,
                                  icon: Icon(
                                    index < _rating
                                        ? Icons.star
                                        : Icons.star_border,
                                    color: Colors.amber,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _rating = index + 1;
                                    });
                                  },
                                );
                              }),
                            ],
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _feedbackController,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              labelText: 'Ulasan atau Pesan Aspirasi',
                              hintText:
                                  'Tuliskan masukan untuk posko dan petugas...',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Align(
                            alignment: Alignment.centerRight,
                            child: FilledButton.icon(
                              onPressed: _kirimFeedback,
                              icon: const Icon(Icons.send),
                              label: const Text('Kirim Masukan'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Ulasan Terbaru Warga',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  ..._daftarUlasan.map(
                    (u) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.blueGrey.shade100,
                          child: Text(
                            u['nama'][0],
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        title: Row(
                          children: [
                            Text(
                              u['nama'],
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const Spacer(),
                            ...List.generate(
                              u['rating'],
                              (i) => const Icon(
                                Icons.star,
                                size: 14,
                                color: Colors.amber,
                              ),
                            ),
                          ],
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text(u['ulasan']),
                            const SizedBox(height: 4),
                            Text(
                              u['tanggal'],
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Tab 2: Berita Favorit / Disimpan (Membaca dari BeritaFavoritCubit)
            BlocBuilder<BeritaFavoritCubit, Set<int>>(
              builder: (context, favoriteIds) {
                final beritaFavorit = daftarBeritaKamtibmas
                    .where((b) => favoriteIds.contains(b.id))
                    .toList();

                if (beritaFavorit.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.bookmark_border,
                          size: 64,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 12),
                        Text('Belum ada berita yang Anda simpan/favoritkan.'),
                        SizedBox(height: 4),
                        Text(
                          'Tekan ikon bintang pada Beranda untuk menyimpan berita.',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: beritaFavorit.length,
                  itemBuilder: (context, index) {
                    final BeritaModel berita = beritaFavorit[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Chip(
                                  label: Text(berita.kategori),
                                  visualDensity: VisualDensity.compact,
                                  backgroundColor: Colors.blue.shade50,
                                ),
                                const Spacer(),
                                IconButton(
                                  tooltip: 'Hapus dari Favorit',
                                  icon: const Icon(
                                    Icons.star,
                                    color: Colors.amber,
                                  ),
                                  onPressed: () async {
                                    try {
                                      await context
                                          .read<BeritaFavoritCubit>()
                                          .toggleFavorit(berita.id);
                                    } catch (error) {
                                      if (!context.mounted) return;
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Gagal menyimpan berita favorit: $error',
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              berita.judul,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              berita.deskripsi,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              '${berita.tanggal} • ${berita.penulis}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
