import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tubes_sahabatwarga_707012400032/cubit/berita_favorit_cubit.dart';
import 'package:tubes_sahabatwarga_707012400032/cubit/laporan_cubit.dart';
import 'package:tubes_sahabatwarga_707012400032/main.dart';

void main() {
  testWidgets('Pengujian Aplikasi Sahabat Warga dan MultiBlocProvider', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<LaporanCubit>(create: (context) => LaporanCubit()),
          BlocProvider<BeritaFavoritCubit>(create: (context) => BeritaFavoritCubit()),
        ],
        child: const SahabatWargaApp(),
      ),
    );

    // Verifikasi bahwa teks Beranda dan judul Sahabat Warga muncul
    expect(find.text('Sahabat Warga'), findsWidgets);
    expect(find.text('Statistik Pengaduan Saya'), findsOneWidget);
  });
}
