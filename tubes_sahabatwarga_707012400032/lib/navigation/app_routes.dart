import 'package:flutter/material.dart';
import 'kerangka_navigasi.dart';
import '../pages/kotak_tinjauan_page.dart';
import '../pages/pengaturan_page.dart';
import '../pages/login_page.dart';

class AppRoutes {
  static const String root = '/';
  static const String kotakTinjauan = '/kotak-tinjauan';
  static const String pengaturan = '/pengaturan';
  static const String login = '/login';

  static Map<String, WidgetBuilder> get routes => {
        root: (context) => const KerangkaNavigasi(),
        kotakTinjauan: (context) => const KotakTinjauanPage(),
        pengaturan: (context) => const PengaturanPage(),
        login: (context) => const LoginPage(),
      };
}
