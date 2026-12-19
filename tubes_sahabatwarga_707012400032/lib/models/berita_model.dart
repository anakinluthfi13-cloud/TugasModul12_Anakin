import 'package:flutter/foundation.dart';

@immutable
class BeritaModel {
  const BeritaModel({
    required this.id,
    required this.judul,
    required this.kategori,
    required this.deskripsi,
    required this.tanggal,
    required this.penulis,
    required this.ikonName,
  });

  final int id;
  final String judul;
  final String kategori;
  final String deskripsi;
  final String tanggal;
  final String penulis;
  final String ikonName;
}
