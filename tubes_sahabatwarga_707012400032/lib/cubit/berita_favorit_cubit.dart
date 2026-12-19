import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/hive_helper.dart';
import '../models/berita_favorit_model.dart';

class BeritaFavoritCubit extends Cubit<Set<int>> {
  BeritaFavoritCubit() : this._({1}, null);

  BeritaFavoritCubit._(super.initialState, this._hiveHelper);

  final HiveHelper? _hiveHelper;

  static Future<BeritaFavoritCubit> loadFromLocal({
    HiveHelper? hiveHelper,
  }) async {
    final helper = hiveHelper ?? HiveHelper.instance;
    final beritaFavorit = await helper.getBeritaFavorit();
    return BeritaFavoritCubit._(
      beritaFavorit.map((berita) => berita.beritaId).toSet(),
      helper,
    );
  }

  Future<void> toggleFavorit(int beritaId) async {
    final kumpulanBaru = Set<int>.from(state);
    if (kumpulanBaru.contains(beritaId)) {
      kumpulanBaru.remove(beritaId);
      await _hiveHelper?.hapusBeritaFavorit(beritaId);
    } else {
      kumpulanBaru.add(beritaId);
      await _hiveHelper?.simpanBeritaFavorit(
        BeritaFavoritModel(
          beritaId: beritaId,
          disimpanPada: DateTime.now(),
        ),
      );
    }
    emit(kumpulanBaru);
  }

  Future<void> hapusSemua() async {
    await _hiveHelper?.hapusSemuaBeritaFavorit();
    emit(<int>{});
  }
}
