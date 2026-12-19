import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'cubit/berita_favorit_cubit.dart';
import 'cubit/laporan_cubit.dart';
import 'cubit/auth_cubit.dart';
import 'data/hive_helper.dart';
import 'navigation/app_routes.dart';
import 'services/api_service.dart';
import 'utils/messenger.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveHelper.instance.init();
  final laporanCubit = await LaporanCubit.loadFromLocal();
  final beritaFavoritCubit = await BeritaFavoritCubit.loadFromLocal();
  final apiService = ApiService();
  laporanCubit.loadRemote();

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>(
          create: (_) => AuthCubit(apiService)..checkLogin(),
        ),
        BlocProvider<LaporanCubit>(create: (context) => laporanCubit),
        BlocProvider<BeritaFavoritCubit>(
          create: (context) => beritaFavoritCubit,
        ),
      ],
      child: const SahabatWargaApp(),
    ),
  );
}

class SahabatWargaApp extends StatelessWidget {
  const SahabatWargaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      scaffoldMessengerKey: messengerKey,
      title: 'Sahabat Warga',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1E3A8A), // Biru Polresta / Navy
          primary: const Color(0xFF1E3A8A),
          secondary: const Color(0xFFD97706), // Aksen Emas / Amber
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        appBarTheme: const AppBarTheme(
          centerTitle: false,
          backgroundColor: Color(0xFF0F172A),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          color: Colors.white,
        ),
        navigationBarTheme: NavigationBarThemeData(
          indicatorColor: Colors.blue.shade100,
          backgroundColor: Colors.white,
          elevation: 3,
        ),
      ),
      initialRoute: AppRoutes.root,
      routes: AppRoutes.routes,
    );
  }
}
