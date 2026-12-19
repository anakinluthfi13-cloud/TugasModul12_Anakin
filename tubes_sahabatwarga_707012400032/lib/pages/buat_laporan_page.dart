import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:file_picker/file_picker.dart';
import '../cubit/laporan_cubit.dart';
import '../models/laporan_model.dart';
import '../models/upload_file.dart';

class BuatLaporanPage extends StatefulWidget {
  const BuatLaporanPage({super.key, this.onSuccessSubmit});

  final VoidCallback? onSuccessSubmit;

  @override
  State<BuatLaporanPage> createState() => _BuatLaporanPageState();
}

class _BuatLaporanPageState extends State<BuatLaporanPage> {
  final _formKey = GlobalKey<FormState>();

  // State lokal halaman / widget yang dikelola menggunakan setState()
  bool _isSubmitting = false; // State indikator memuat / sedang mengirim
  UploadFile? _lampiran;
  String _selectedKategori = 'Pencurian';
  String _selectedPrioritas = 'Sedang';
  String _selectedPolsek = 'Polsek Bojongsoang';

  final _judulController = TextEditingController();
  final _alamatController = TextEditingController();
  final _deskripsiController = TextEditingController();
  final _telpController = TextEditingController(text: '081234567890');
  final _pelaporController = TextEditingController(text: 'Anakin Luthfi Amanza');

  static const List<String> _kategoriList = [
    'Pencurian',
    'Perampokan',
    'Kekerasan',
    'Penipuan',
    'Narkotika',
    'Penganiayaan',
    'Vandalisme',
    'Lainnya',
  ];

  static const List<String> _prioritasList = ['Rendah', 'Sedang', 'Tinggi'];

  static const List<String> _polsekList = [
    'Polsek Bojongsoang',
    'Polsek Dayeuhkolot',
    'Polsek Baleendah',
    'Polsek Ciparay',
    'Polres Kab. Bandung',
  ];

  @override
  void dispose() {
    _judulController.dispose();
    _alamatController.dispose();
    _deskripsiController.dispose();
    _telpController.dispose();
    _pelaporController.dispose();
    super.dispose();
  }

  Future<void> _pilihLampiran() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const [
        'jpg',
        'jpeg',
        'png',
        'pdf',
        'doc',
        'docx',
        'zip',
      ],
    );
    if (result.isEmpty) return;
    final file = result.single;
    final bytes = await file.readAsBytes();
    if (bytes.length > 5 * 1024 * 1024) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ukuran lampiran maksimal 5 MB')),
      );
      return;
    }
    setState(() {
      _lampiran = UploadFile(name: file.name, bytes: bytes);
    });
  }

  void _kirimLaporan() async {
    if (!_formKey.currentState!.validate()) return;
    final laporanCubit = context.read<LaporanCubit>();

    // 1. Mengubah state lokal status pengiriman dengan setState()
    setState(() {
      _isSubmitting = true;
    });

    // Simulasi delay proses pengiriman jaringan / server
    await Future.delayed(const Duration(milliseconds: 1200));

    if (!mounted) return;

    // 2. Membuat objek data laporan baru
    final now = DateTime.now();
    final jam = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} WIB';
    final tanggal = '${now.day} Oktober ${now.year}';
    final idLaporan = 'LAP-${now.millisecondsSinceEpoch.toString().substring(8)}';

    final laporanBaru = LaporanModel(
      id: idLaporan,
      judul: _judulController.text.trim(),
      kategori: _selectedKategori,
      prioritas: _selectedPrioritas,
      status: 'Menunggu',
      polsek: _selectedPolsek,
      alamat: _alamatController.text.trim(),
      deskripsi: _deskripsiController.text.trim(),
      tanggal: tanggal,
      waktu: jam,
      pelapor: _pelaporController.text.trim(),
      notelp: _telpController.text.trim(),
    );

    try {
      await laporanCubit.tambahLaporan(laporanBaru, file: _lampiran);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan laporan ke perangkat: $error')),
      );
      return;
    }
    if (!mounted) return;

    // 4. Mengembalikan status memuat kembali ke normal dengan setState()
    setState(() {
      _isSubmitting = false;
      _judulController.clear();
      _alamatController.clear();
      _deskripsiController.clear();
      _lampiran = null;
    });

    // 5. Tampilkan notifikasi keberhasilan
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.green.shade800,
        content: Text('Laporan #$idLaporan berhasil dikirim dan tersimpan di Laporan Saya!'),
        action: SnackBarAction(
          textColor: Colors.white,
          label: 'OK',
          onPressed: () {},
        ),
      ),
    );

    widget.onSuccessSubmit?.call();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header Info Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [const Color(0xFF1A365D), const Color(0xFF2B6CB0)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.shield_outlined, color: Colors.white, size: 28),
                      SizedBox(width: 8),
                      Text(
                        'Formulir Pengaduan Warga',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Laporkan gangguan keamanan, ketertiban umum, atau tindak pidana. Data Anda diproses langsung oleh petugas terkait.',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Form Fields Card
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Rincian Laporan',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),

                    // Judul Pengaduan
                    TextFormField(
                      controller: _judulController,
                      decoration: const InputDecoration(
                        labelText: 'Judul Laporan / Peristiwa',
                        hintText: 'Contoh: Pencurian sepeda motor',
                        prefixIcon: Icon(Icons.edit_note),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Judul laporan tidak boleh kosong';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Dropdown Kategori & Prioritas
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: _selectedKategori,
                            decoration: const InputDecoration(
                              labelText: 'Kategori',
                              border: OutlineInputBorder(),
                            ),
                            items: _kategoriList.map((kat) {
                              return DropdownMenuItem(value: kat, child: Text(kat));
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() {
                                  _selectedKategori = val;
                                });
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: _selectedPrioritas,
                            decoration: const InputDecoration(
                              labelText: 'Prioritas',
                              border: OutlineInputBorder(),
                            ),
                            items: _prioritasList.map((p) {
                              return DropdownMenuItem(value: p, child: Text(p));
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() {
                                  _selectedPrioritas = val;
                                });
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Polsek Tujuan
                    DropdownButtonFormField<String>(
                      initialValue: _selectedPolsek,
                      decoration: const InputDecoration(
                        labelText: 'Tujuan Kantor / Polsek Terdekat',
                        prefixIcon: Icon(Icons.local_police_outlined),
                        border: OutlineInputBorder(),
                      ),
                      items: _polsekList.map((p) {
                        return DropdownMenuItem(value: p, child: Text(p));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            _selectedPolsek = val;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 16),

                    // Alamat Kejadian
                    TextFormField(
                      controller: _alamatController,
                      decoration: const InputDecoration(
                        labelText: 'Lokasi / Alamat Kejadian',
                        hintText: 'Jl. Raya Bojongsoang No. 12',
                        prefixIcon: Icon(Icons.location_on_outlined),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Alamat kejadian wajib diisi';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Deskripsi Kejadian
                    TextFormField(
                      controller: _deskripsiController,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Deskripsi Rinci Insiden',
                        hintText: 'Jelaskan kronologi kejadian, ciri pelaku atau barang yang terlibat...',
                        alignLabelWithHint: true,
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Deskripsi kejadian wajib diisi';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Kontak Pelapor
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _pelaporController,
                            decoration: const InputDecoration(
                              labelText: 'Nama Pelapor',
                              prefixIcon: Icon(Icons.person_outline),
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _telpController,
                            decoration: const InputDecoration(
                              labelText: 'No. Telepon Aktif',
                              prefixIcon: Icon(Icons.phone_outlined),
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Lampiran (opsional)',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    if (_lampiran != null)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.attach_file, color: Color(0xFF1E3A8A)),
                        title: Text(_lampiran!.name),
                        subtitle: Text(_lampiran!.sizeText),
                        trailing: IconButton(
                          tooltip: 'Hapus lampiran',
                          icon: const Icon(Icons.close),
                          onPressed: () => setState(() => _lampiran = null),
                        ),
                      ),
                    OutlinedButton.icon(
                      onPressed: _pilihLampiran,
                      icon: const Icon(Icons.upload_file),
                      label: Text(_lampiran == null ? 'Pilih Lampiran' : 'Ganti Lampiran'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Tombol Kirim dengan status memuat yang dikelola setState()
            FilledButton.icon(
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: _isSubmitting ? null : _kirimLaporan,
              icon: _isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.send_rounded),
              label: Text(
                _isSubmitting ? 'Sedang Mengirim Laporan...' : 'Kirim Laporan Pengaduan',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
