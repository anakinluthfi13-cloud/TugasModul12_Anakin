import 'package:flutter/foundation.dart';
import '../models/laporan_model.dart';

@immutable
class LaporanState {
  const LaporanState(
    this.items, {
    this.isLoading = false,
    this.errorText,
  });

  final List<LaporanModel> items;
  final bool isLoading;
  final String? errorText;

  int get totalLaporan => items.length;
  int get totalMenunggu => items.where((e) => e.status == 'Menunggu').length;
  int get totalDiproses => items.where((e) => e.status == 'Diproses').length;
  int get totalSelesai => items.where((e) => e.status == 'Selesai').length;
}
