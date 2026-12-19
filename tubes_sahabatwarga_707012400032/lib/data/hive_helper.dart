import 'package:hive_flutter/hive_flutter.dart';

import '../models/berita_favorit_model.dart';

class HiveHelper {
  HiveHelper._();

  static final HiveHelper instance = HiveHelper._();

  static const String _beritaFavoritBoxName = 'berita_favorit';
  late final Future<Box<BeritaFavoritModel>> _box = _openBox();

  Future<void> init() async {
    await _box;
  }

  Future<Box<BeritaFavoritModel>> _openBox() async {
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(BeritaFavoritModelAdapter());
    }
    return Hive.openBox<BeritaFavoritModel>(_beritaFavoritBoxName);
  }

  Future<List<BeritaFavoritModel>> getBeritaFavorit() async {
    final box = await _box;
    return box.values.toList(growable: false);
  }

  Future<void> simpanBeritaFavorit(BeritaFavoritModel berita) async {
    final box = await _box;
    await box.put(berita.beritaId, berita);
  }

  Future<void> hapusBeritaFavorit(int beritaId) async {
    final box = await _box;
    await box.delete(beritaId);
  }

  Future<void> hapusSemuaBeritaFavorit() async {
    final box = await _box;
    await box.clear();
  }
}
