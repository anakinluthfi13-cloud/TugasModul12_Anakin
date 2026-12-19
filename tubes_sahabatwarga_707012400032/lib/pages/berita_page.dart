import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/berita_favorit_cubit.dart';
import '../models/berita_data.dart';
import '../models/berita_model.dart';

class BeritaPage extends StatefulWidget {
  const BeritaPage({super.key});

  @override
  State<BeritaPage> createState() => _BeritaPageState();
}

class _BeritaPageState extends State<BeritaPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          color: Colors.white,
          child: TabBar(
            controller: _tabController,
            tabs: [
              const Tab(
                icon: Icon(Icons.newspaper_outlined),
                text: 'Kabar Kamtibmas',
              ),
              Tab(
                icon: BlocSelector<BeritaFavoritCubit, Set<int>, int>(
                  selector: (state) => state.length,
                  builder: (context, count) {
                    return Badge(
                      isLabelVisible: count > 0,
                      label: Text(count.toString()),
                      child: const Icon(Icons.star_rounded),
                    );
                  },
                ),
                text: 'Berita Favorit',
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              // Tab 1: Semua Berita Kamtibmas
              ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: daftarBeritaKamtibmas.length,
                itemBuilder: (context, index) {
                  final berita = daftarBeritaKamtibmas[index];
                  return _buildNewsCard(context, berita);
                },
              ),

              // Tab 2: Berita Favorit Saya (Reaktif Membaca dari BeritaFavoritCubit)
              BlocBuilder<BeritaFavoritCubit, Set<int>>(
                builder: (context, favoriteIds) {
                  final listFavorit = daftarBeritaKamtibmas
                      .where((b) => favoriteIds.contains(b.id))
                      .toList();

                  if (listFavorit.isEmpty) {
                    return const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.star_border_rounded, size: 64, color: Colors.grey),
                          SizedBox(height: 12),
                          Text('Belum ada berita yang Anda tandai sebagai favorit.'),
                          SizedBox(height: 4),
                          Text(
                            'Tekan ikon bintang pada berita untuk menyimpannya di sini.',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: listFavorit.length,
                    itemBuilder: (context, index) {
                      final berita = listFavorit[index];
                      return _buildNewsCard(context, berita);
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNewsCard(BuildContext context, BeritaModel berita) {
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
                BlocSelector<BeritaFavoritCubit, Set<int>, bool>(
                  selector: (favs) => favs.contains(berita.id),
                  builder: (context, isFav) {
                    return IconButton(
                      tooltip: isFav ? 'Hapus dari Favorit' : 'Tandai Favorit',
                      icon: Icon(
                        isFav ? Icons.star_rounded : Icons.star_border_rounded,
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
                        }
                      },
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              berita.judul,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              berita.deskripsi,
              style: const TextStyle(fontSize: 13, height: 1.4),
            ),
            const SizedBox(height: 12),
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
  }
}
