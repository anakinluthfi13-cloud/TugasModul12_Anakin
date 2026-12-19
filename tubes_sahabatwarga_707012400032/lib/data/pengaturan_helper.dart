import 'package:shared_preferences/shared_preferences.dart';

class PengaturanHelper {
  PengaturanHelper._();

  static final PengaturanHelper instance = PengaturanHelper._();

  static const String _notifikasiAktifKey = 'notifikasi_status_pengaduan';
  late final Future<SharedPreferences> _preferences =
      SharedPreferences.getInstance();

  Future<bool> getNotifikasiAktif() async {
    final preferences = await _preferences;
    return preferences.getBool(_notifikasiAktifKey) ?? true;
  }

  Future<void> simpanNotifikasiAktif(bool aktif) async {
    final preferences = await _preferences;
    final berhasilDisimpan = await preferences.setBool(
      _notifikasiAktifKey,
      aktif,
    );
    if (!berhasilDisimpan) {
      throw StateError('Preferensi notifikasi gagal disimpan.');
    }
  }
}
