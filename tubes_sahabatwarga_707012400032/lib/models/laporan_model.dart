import 'package:flutter/foundation.dart';

@immutable
class LaporanModel {
  const LaporanModel({
    required this.id,
    required this.judul,
    required this.kategori,
    required this.prioritas,
    required this.status,
    required this.polsek,
    required this.alamat,
    required this.deskripsi,
    required this.tanggal,
    required this.waktu,
    required this.pelapor,
    required this.notelp,
    this.fileName,
    this.fileUrl,
  });

  final String id;
  final String judul;
  final String kategori;
  final String prioritas; // 'Tinggi', 'Sedang', 'Rendah'
  final String status; // 'Menunggu', 'Diproses', 'Selesai'
  final String polsek;
  final String alamat;
  final String deskripsi;
  final String tanggal;
  final String waktu;
  final String pelapor;
  final String notelp;
  final String? fileName;
  final String? fileUrl;

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'judul': judul,
      'kategori': kategori,
      'prioritas': prioritas,
      'status': status,
      'polsek': polsek,
      'alamat': alamat,
      'deskripsi': deskripsi,
      'tanggal': tanggal,
      'waktu': waktu,
      'pelapor': pelapor,
      'notelp': notelp,
      if (fileName != null) 'file_name': fileName,
      if (fileUrl != null) 'file_url': fileUrl,
    };
  }

  factory LaporanModel.fromJson(Map<String, dynamic> json) {
    return LaporanModel(
      id: json['id']?.toString() ?? '',
      judul: json['judul']?.toString() ?? '',
      kategori: json['kategori']?.toString() ?? 'Lainnya',
      prioritas: json['prioritas']?.toString() ?? 'Sedang',
      status: json['status']?.toString() ?? 'Menunggu',
      polsek: json['polsek']?.toString() ?? json['tujuan_polsek']?.toString() ?? '',
      alamat: json['alamat']?.toString() ?? '',
      deskripsi: json['deskripsi']?.toString() ?? '',
      tanggal: json['tanggal']?.toString() ?? '',
      waktu: json['waktu']?.toString() ?? '',
      pelapor: json['pelapor']?.toString() ?? '',
      notelp: json['notelp']?.toString() ?? json['nomor_telepon']?.toString() ?? '',
      fileName: json['file_name']?.toString(),
      fileUrl: json['file_url']?.toString(),
    );
  }

  factory LaporanModel.fromMap(Map<String, Object?> map) {
    return LaporanModel(
      id: map['id']! as String,
      judul: map['judul']! as String,
      kategori: map['kategori']! as String,
      prioritas: map['prioritas']! as String,
      status: map['status']! as String,
      polsek: map['polsek']! as String,
      alamat: map['alamat']! as String,
      deskripsi: map['deskripsi']! as String,
      tanggal: map['tanggal']! as String,
      waktu: map['waktu']! as String,
      pelapor: map['pelapor']! as String,
      notelp: map['notelp']! as String,
    );
  }

  LaporanModel copyWith({
    String? id,
    String? judul,
    String? kategori,
    String? prioritas,
    String? status,
    String? polsek,
    String? alamat,
    String? deskripsi,
    String? tanggal,
    String? waktu,
    String? pelapor,
    String? notelp,
    String? fileName,
    String? fileUrl,
  }) {
    return LaporanModel(
      id: id ?? this.id,
      judul: judul ?? this.judul,
      kategori: kategori ?? this.kategori,
      prioritas: prioritas ?? this.prioritas,
      status: status ?? this.status,
      polsek: polsek ?? this.polsek,
      alamat: alamat ?? this.alamat,
      deskripsi: deskripsi ?? this.deskripsi,
      tanggal: tanggal ?? this.tanggal,
      waktu: waktu ?? this.waktu,
      pelapor: pelapor ?? this.pelapor,
      notelp: notelp ?? this.notelp,
      fileName: fileName ?? this.fileName,
      fileUrl: fileUrl ?? this.fileUrl,
    );
  }
}
