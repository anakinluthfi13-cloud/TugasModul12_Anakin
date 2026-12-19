import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/laporan_cubit.dart';
import '../cubit/berita_favorit_cubit.dart';
import '../data/pengaturan_helper.dart';
import '../config/api_config.dart';

class PengaturanPage extends StatefulWidget {
  const PengaturanPage({super.key});

  @override
  State<PengaturanPage> createState() => _PengaturanPageState();
}

class _PengaturanPageState extends State<PengaturanPage> {
  bool _notifikasiAktif = true;
  bool? _notifikasiPilihan;
  late Future<bool> _notifikasiFuture;
  bool _lokasiOtomatis = true;
  final String _wilayahTerpilih = 'Kabupaten Bandung';

  @override
  void initState() {
    super.initState();
    _notifikasiFuture = PengaturanHelper.instance.getNotifikasiAktif();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Preferensi Layanan',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.blueGrey),
          ),
          const SizedBox(height: 8),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Column(
              children: [
                FutureBuilder<bool>(
                  future: _notifikasiFuture,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return ListTile(
                        title: const Text('Notifikasi Status Pengaduan'),
                        subtitle: Text(
                          'Gagal memuat preferensi: ${snapshot.error}',
                        ),
                        trailing: IconButton(
                          tooltip: 'Coba lagi',
                          icon: const Icon(Icons.refresh),
                          onPressed: () {
                            setState(() {
                              _notifikasiFuture = PengaturanHelper.instance
                                  .getNotifikasiAktif();
                            });
                          },
                        ),
                      );
                    }

                    final value =
                        _notifikasiPilihan ?? snapshot.data ?? _notifikasiAktif;
                    return SwitchListTile(
                      title: const Text('Notifikasi Status Pengaduan'),
                      subtitle: const Text(
                        'Terima pembaruan ketika laporan ditindaklanjuti',
                      ),
                      value: value,
                      onChanged: snapshot.connectionState ==
                                  ConnectionState.waiting &&
                              _notifikasiPilihan == null
                          ? null
                          : (val) async {
                              setState(() {
                                _notifikasiPilihan = val;
                                _notifikasiAktif = val;
                              });
                              try {
                                await PengaturanHelper.instance
                                    .simpanNotifikasiAktif(val);
                              } catch (error) {
                                if (!context.mounted) return;
                                setState(() {
                                  _notifikasiPilihan = !val;
                                  _notifikasiAktif = !val;
                                });
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Gagal menyimpan preferensi: $error',
                                    ),
                                  ),
                                );
                              }
                            },
                    );
                  },
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Deteksi Lokasi Kejadian'),
                  subtitle: const Text('Gunakan GPS untuk mengisi alamat laporan otomatis'),
                  value: _lokasiOtomatis,
                  onChanged: (val) {
                    setState(() {
                      _lokasiOtomatis = val;
                    });
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  title: const Text('Wilayah Operasional'),
                  subtitle: Text(_wilayahTerpilih),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Wilayah saat ini: $_wilayahTerpilih')),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          const Text(
            'Koneksi REST API',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.blueGrey),
          ),
          const SizedBox(height: 8),
          Card(
            child: SwitchListTile(
              title: const Text('Gunakan REST API Laravel'),
              subtitle: Text(
                ApiConfig.useRemoteApi
                    ? 'Aktif: ${ApiConfig.baseUrl}'
                    : 'Nonaktif: menggunakan penyimpanan lokal',
              ),
              value: ApiConfig.useRemoteApi,
              onChanged: (value) async {
                setState(() => ApiConfig.useRemoteApi = value);
                await context.read<LaporanCubit>().loadRemote();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(value
                        ? 'Mode REST API diaktifkan'
                        : 'Mode penyimpanan lokal diaktifkan'),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 24),

          const Text(
            'Pengelolaan Data Laporan',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.blueGrey),
          ),
          const SizedBox(height: 8),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.restore, color: Colors.orange),
                  title: const Text('Reset Data Laporan ke Semula'),
                  subtitle: const Text('Kembalikan 3 laporan contoh ke penyimpanan lokal'),
                  onTap: () async {
                    try {
                      await context.read<LaporanCubit>().resetLaporan();
                    } catch (error) {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Gagal mereset laporan: $error')),
                      );
                      return;
                    }
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Data laporan berhasil di-reset.')),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.bookmark_remove_outlined, color: Colors.red),
                  title: const Text('Kosongkan Berita Favorit'),
                  subtitle: const Text('Hapus seluruh berita favorit tersimpan'),
                  onTap: () async {
                    try {
                      await context.read<BeritaFavoritCubit>().hapusSemua();
                    } catch (error) {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Gagal menghapus berita favorit: $error'),
                        ),
                      );
                      return;
                    }
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Seluruh berita favorit dikosongkan.')),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          const Text(
            'Informasi Aplikasi Tugas Akhir',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.blueGrey),
          ),
          const SizedBox(height: 8),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Sahabat Warga Mobile v1.0.0',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 4),
                  Text('Rancangan Proyek Inovasi / Tugas Akhir'),
                  SizedBox(height: 4),
                  Text('Nama: Anakin Luthfi Amanza'),
                  Text('NIM: 707012400032'),
                  Text('Kelas: D4SIKC 48-03'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
