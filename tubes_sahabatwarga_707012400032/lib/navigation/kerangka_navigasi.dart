import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/berita_favorit_cubit.dart';
import '../cubit/laporan_cubit.dart';
import '../cubit/laporan_state.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../pages/beranda_page.dart';
import '../pages/berita_page.dart';
import '../pages/buat_laporan_page.dart';
import '../pages/laporan_saya_page.dart';
import 'app_routes.dart';

class KerangkaNavigasi extends StatefulWidget {
  const KerangkaNavigasi({super.key});

  @override
  State<KerangkaNavigasi> createState() => _KerangkaNavigasiState();
}

class _KerangkaNavigasiState extends State<KerangkaNavigasi> {
  // State lokal halaman untuk indeks navigasi aktif, dikelola dengan setState()
  int _indeks = 0;

  void _pindahKeTab(int indeksBaru) {
    setState(() {
      _indeks = indeksBaru;
    });
  }

  String get _judulHalaman {
    switch (_indeks) {
      case 0:
        return 'Sahabat Warga';
      case 1:
        return 'Buat Pengaduan';
      case 2:
        return 'Laporan Saya';
      case 3:
        return 'Kabar Kamtibmas';
      default:
        return 'Sahabat Warga';
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> halamanList = [
      BerandaPage(onNavigateTab: _pindahKeTab),
      BuatLaporanPage(onSuccessSubmit: () => _pindahKeTab(2)),
      const LaporanSayaPage(),
      const BeritaPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _judulHalaman,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Kotak Tinjauan',
            icon: const Icon(Icons.rate_review_outlined),
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.kotakTinjauan);
            },
          ),
          IconButton(
            tooltip: 'Pengaturan',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.pengaturan);
            },
          ),
        ],
      ),

      // Drawer Samping Navigasi
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF0F172A), Color(0xFF1E3A8A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.amber.shade600,
                child: const Text(
                  'AL',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
              accountName: const Text(
                'Anakin Luthfi Amanza',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              accountEmail: const Text('707012400032 • D4SIKC 48-03'),
            ),
            ListTile(
              leading: const Icon(Icons.home_outlined),
              title: const Text('Beranda Utama'),
              selected: _indeks == 0,
              onTap: () {
                Navigator.pop(context);
                _pindahKeTab(0);
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit_note_outlined),
              title: const Text('Buat Pengaduan'),
              selected: _indeks == 1,
              onTap: () {
                Navigator.pop(context);
                _pindahKeTab(1);
              },
            ),
            ListTile(
              leading: const Icon(Icons.assignment_outlined),
              title: const Text('Laporan Saya'),
              trailing: BlocSelector<LaporanCubit, LaporanState, int>(
                selector: (state) => state.totalLaporan,
                builder: (context, total) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      total.toString(),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: Colors.blue.shade900,
                      ),
                    ),
                  );
                },
              ),
              selected: _indeks == 2,
              onTap: () {
                Navigator.pop(context);
                _pindahKeTab(2);
              },
            ),
            ListTile(
              leading: const Icon(Icons.newspaper_outlined),
              title: const Text('Kabar Kamtibmas'),
              selected: _indeks == 3,
              onTap: () {
                Navigator.pop(context);
                _pindahKeTab(3);
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.rate_review_outlined),
              title: const Text('Kotak Tinjauan Warga'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, AppRoutes.kotakTinjauan);
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: const Text('Pengaturan'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, AppRoutes.pengaturan);
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: BlocBuilder<AuthCubit, AuthState>(
                builder: (context, state) {
                  return Text(
                    state.isLoggedIn ? 'Keluar' : 'Login / Registrasi',
                    style: TextStyle(
                      color: state.isLoggedIn ? Colors.red : const Color(0xFF1E3A8A),
                    ),
                  );
                },
              ),
              onTap: () async {
                Navigator.pop(context);
                final auth = context.read<AuthCubit>();
                if (auth.state.isLoggedIn) {
                  await auth.logout();
                } else {
                  if (!context.mounted) return;
                  Navigator.pushNamed(context, AppRoutes.login);
                }
              },
            ),
          ],
        ),
      ),

      // Badan halaman menggunakan IndexedStack agar form input dan scroll position tetap tersimpan
      body: IndexedStack(
        index: _indeks,
        children: halamanList,
      ),

      // Bilah Navigasi Bawah Modern (NavigationBar Material 3)
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indeks,
        onDestinationSelected: (nilaiBaru) {
          setState(() {
            _indeks = nilaiBaru;
          });
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          const NavigationDestination(
            icon: Icon(Icons.add_circle_outline),
            selectedIcon: Icon(Icons.add_circle),
            label: 'Buat Laporan',
          ),

          // Lencana Badge Laporan Saya Menggunakan BlocSelector
          NavigationDestination(
            icon: BlocSelector<LaporanCubit, LaporanState, int>(
              selector: (state) => state.totalLaporan,
              builder: (context, total) {
                return Badge(
                  isLabelVisible: total > 0,
                  label: Text(total.toString()),
                  child: const Icon(Icons.assignment_outlined),
                );
              },
            ),
            selectedIcon: BlocSelector<LaporanCubit, LaporanState, int>(
              selector: (state) => state.totalLaporan,
              builder: (context, total) {
                return Badge(
                  isLabelVisible: total > 0,
                  label: Text(total.toString()),
                  child: const Icon(Icons.assignment),
                );
              },
            ),
            label: 'Laporan Saya',
          ),

          // Lencana Badge Berita Favorit Menggunakan BlocSelector
          NavigationDestination(
            icon: BlocSelector<BeritaFavoritCubit, Set<int>, int>(
              selector: (state) => state.length,
              builder: (context, totalFav) {
                return Badge(
                  isLabelVisible: totalFav > 0,
                  label: Text(totalFav.toString()),
                  child: const Icon(Icons.newspaper_outlined),
                );
              },
            ),
            selectedIcon: BlocSelector<BeritaFavoritCubit, Set<int>, int>(
              selector: (state) => state.length,
              builder: (context, totalFav) {
                return Badge(
                  isLabelVisible: totalFav > 0,
                  label: Text(totalFav.toString()),
                  child: const Icon(Icons.newspaper),
                );
              },
            ),
            label: 'Berita',
          ),
        ],
      ),
    );
  }
}
