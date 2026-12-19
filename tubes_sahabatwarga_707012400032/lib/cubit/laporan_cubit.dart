import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/database_helper.dart';
import '../models/laporan_model.dart';
import '../models/upload_file.dart';
import '../config/api_config.dart';
import '../services/api_service.dart';
import 'laporan_state.dart';

class LaporanCubit extends Cubit<LaporanState> {
  LaporanCubit({
    List<LaporanModel> initialItems = _sampleReports,
    ApiService? api,
  })  : api = api ?? ApiService(),
        super(LaporanState(initialItems));

  final ApiService api;

  static Future<LaporanCubit> loadFromLocal() async {
    final database = DatabaseHelper.instance;
    await database.seedReportsIfEmpty(_sampleReports);
    return LaporanCubit(initialItems: await database.getReports());
  }

  Future<void> loadRemote() async {
    if (!ApiConfig.useRemoteApi) return;
    emit(LaporanState(state.items, isLoading: true));
    try {
      final data = await api.getReports();
      final reports = data
          .whereType<Map>()
          .map((item) => LaporanModel.fromJson(
                Map<String, dynamic>.from(item),
              ))
          .toList();
      emit(LaporanState(reports));
    } on ApiException catch (e) {
      emit(LaporanState(state.items, errorText: e.message));
    }
  }

  static const List<LaporanModel> _sampleReports = [
    LaporanModel(
      id: 'LAP-101',
      judul: 'Pencurian Sepeda Motor di Depan Minimarket',
      kategori: 'Pencurian',
      prioritas: 'Sedang',
      status: 'Diproses',
      polsek: 'Polsek Bojongsoang',
      alamat: 'Jl. Raya Bojongsoang No. 45',
      deskripsi: 'Motor Honda Beat warna hitam hilang saat pemilik berbelanja sekitar 10 menit.',
      tanggal: '14 Oktober 2026',
      waktu: '19:30 WIB',
      pelapor: 'Anakin Luthfi Amanza',
      notelp: '081234567890',
    ),
    LaporanModel(
      id: 'LAP-102',
      judul: 'Laporan Kerumunan Liar & Gangguan Kamtibmas',
      kategori: 'Lainnya',
      prioritas: 'Rendah',
      status: 'Selesai',
      polsek: 'Polsek Dayeuhkolot',
      alamat: 'Kawasan Jembatan Citarum Lama',
      deskripsi: 'Kerumunan pemuda berknalpot bising telah ditindaklanjuti dan dibubarkan regu patroli presisi.',
      tanggal: '12 Oktober 2026',
      waktu: '23:15 WIB',
      pelapor: 'Anakin Luthfi Amanza',
      notelp: '081234567890',
    ),
    LaporanModel(
      id: 'LAP-103',
      judul: 'Dugaan Penipuan Berkedok Undian Online',
      kategori: 'Penipuan',
      prioritas: 'Sedang',
      status: 'Menunggu',
      polsek: 'Polres Kab. Bandung',
      alamat: 'Desa Sukapura',
      deskripsi: 'Warga dimintai transfer uang muka undian berhadiah mencurigakan melalui pesan instan.',
      tanggal: '15 Oktober 2026',
      waktu: '10:00 WIB',
      pelapor: 'Anakin Luthfi Amanza',
      notelp: '081234567890',
    ),
  ];

  Future<void> tambahLaporan(
    LaporanModel laporan, {
    UploadFile? file,
  }) async {
    if (ApiConfig.useRemoteApi) {
      emit(LaporanState(state.items, isLoading: true));
      try {
        final data = await api.createReport({
          'judul': laporan.judul,
          'kategori': laporan.kategori,
          'prioritas': laporan.prioritas,
          'status': laporan.status,
          'polsek': laporan.polsek,
          'alamat': laporan.alamat,
          'deskripsi': laporan.deskripsi,
          'tanggal': laporan.tanggal,
          'waktu': laporan.waktu,
          'pelapor': laporan.pelapor,
          'notelp': laporan.notelp,
        }, file: file);
        final created = LaporanModel.fromJson(
          data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{},
        );
        emit(LaporanState([created, ...state.items]));
        return;
      } on ApiException catch (e) {
        emit(LaporanState(state.items, errorText: e.message));
        rethrow;
      }
    }
    await DatabaseHelper.instance.insertReport(laporan);
    final daftarBaru = List<LaporanModel>.from(state.items);
    daftarBaru.insert(0, laporan);
    emit(LaporanState(daftarBaru));
  }

  Future<void> hapusLaporan(String id) async {
    if (ApiConfig.useRemoteApi) {
      try {
        await api.deleteReport(id);
      } on ApiException catch (e) {
        emit(LaporanState(state.items, errorText: e.message));
        rethrow;
      }
    }
    await DatabaseHelper.instance.deleteReport(id);
    final daftarBaru = state.items.where((item) => item.id != id).toList();
    emit(LaporanState(daftarBaru));
  }

  Future<void> updateStatus(String id, String statusBaru) async {
    if (!state.items.any((item) => item.id == id)) return;
    if (ApiConfig.useRemoteApi) {
      try {
        await api.updateReport(id, {'status': statusBaru});
      } on ApiException catch (e) {
        emit(LaporanState(state.items, errorText: e.message));
        rethrow;
      }
    }
    await DatabaseHelper.instance.updateReportStatus(id, statusBaru);
    final daftarBaru = state.items.map((item) {
      if (item.id == id) {
        return item.copyWith(status: statusBaru);
      }
      return item;
    }).toList();
    emit(LaporanState(daftarBaru));
  }

  Future<void> resetLaporan() async {
    await DatabaseHelper.instance.resetReports(_sampleReports);
    emit(LaporanState(_sampleReports));
  }
}
