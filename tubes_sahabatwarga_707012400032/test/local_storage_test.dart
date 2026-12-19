import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tubes_sahabatwarga_707012400032/data/hive_helper.dart';
import 'package:tubes_sahabatwarga_707012400032/data/pengaturan_helper.dart';
import 'package:tubes_sahabatwarga_707012400032/models/berita_favorit_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory temporaryDirectory;
  const pathProviderChannel = MethodChannel('plugins.flutter.io/path_provider');

  setUp(() async {
    temporaryDirectory = await Directory.systemTemp.createTemp(
      'sahabat-warga-storage-',
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          pathProviderChannel,
          (call) async => temporaryDirectory.path,
        );
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() async {
    await Hive.close();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(pathProviderChannel, null);
    await temporaryDirectory.delete(recursive: true);
  });

  test('berita favorit tetap ada setelah box Hive dibuka kembali', () async {
    final helper = HiveHelper.instance;
    await helper.init();
    await helper.simpanBeritaFavorit(
      BeritaFavoritModel(beritaId: 7, disimpanPada: DateTime.utc(2026, 11, 15)),
    );

    await Hive.close();
    Hive.init(temporaryDirectory.path);
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(BeritaFavoritModelAdapter());
    }
    final box = await Hive.openBox<BeritaFavoritModel>('berita_favorit');

    expect(box.get(7)?.beritaId, 7);
    expect(box.get(7)?.disimpanPada, DateTime.utc(2026, 11, 15));
  });

  test('preferensi notifikasi tersimpan dan dapat dimuat kembali', () async {
    final helper = PengaturanHelper.instance;

    expect(await helper.getNotifikasiAktif(), isTrue);
    await helper.simpanNotifikasiAktif(false);

    expect(await helper.getNotifikasiAktif(), isFalse);
  });
}
