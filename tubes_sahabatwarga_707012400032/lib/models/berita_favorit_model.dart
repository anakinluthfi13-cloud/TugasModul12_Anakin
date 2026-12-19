import 'package:hive/hive.dart';

@HiveType(typeId: 0)
class BeritaFavoritModel {
  const BeritaFavoritModel({
    required this.beritaId,
    required this.disimpanPada,
  });

  @HiveField(0)
  final int beritaId;

  @HiveField(1)
  final DateTime disimpanPada;
}

class BeritaFavoritModelAdapter extends TypeAdapter<BeritaFavoritModel> {
  @override
  final int typeId = 0;

  @override
  BeritaFavoritModel read(BinaryReader reader) {
    final fieldCount = reader.readByte();
    final fields = <int, dynamic>{};
    for (var index = 0; index < fieldCount; index++) {
      fields[reader.readByte()] = reader.read();
    }

    return BeritaFavoritModel(
      beritaId: fields[0] as int,
      disimpanPada: fields[1] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, BeritaFavoritModel obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.beritaId)
      ..writeByte(1)
      ..write(obj.disimpanPada);
  }
}
