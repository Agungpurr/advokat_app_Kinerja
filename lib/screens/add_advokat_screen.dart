import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/advokat_model.dart';

class AddAdvokatScreen extends StatefulWidget {
  final Function(Advokat) onAdvokatAdded;

  const AddAdvokatScreen({Key? key, required this.onAdvokatAdded})
      : super(key: key);

  @override
  State<AddAdvokatScreen> createState() => _AddAdvokatScreenState();
}

class _AddAdvokatScreenState extends State<AddAdvokatScreen> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

  // Controllers untuk Biodata
  final _namaController = TextEditingController();
  final _fotoController = TextEditingController();
  final _wilayahController = TextEditingController();
  final _kotaController = TextEditingController();
  final _deskripsiController = TextEditingController();
  final _pengalamanController = TextEditingController();

  // Controllers untuk Statistik Kinerja
  final _jumlahKasusController = TextEditingController();
  final _kasusSelesaiController = TextEditingController();
  final _kasusMenangController = TextEditingController();
  final _kasusKalahController = TextEditingController();

  File? _selectedImage;
  String _photoSource = 'url'; // 'url' atau 'upload'

  final List<String> _selectedBidangKeahlian = [];
  final List<String> _availableBidang = [
    'Hukum Pidana',
    'Hukum Perdata',
    'Hukum Bisnis',
    'Hukum Keluarga',
    'Hukum Waris',
    'Hukum Korporat',
    'Hukum HAM',
    'Hukum Lingkungan',
  ];

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
          _photoSource = 'upload';
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memilih gambar: $e')),
      );
    }
  }

  void _showImageSourceDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pilih Sumber Foto'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Kamera'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Galeri'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.link),
              title: const Text('URL (Link)'),
              onTap: () {
                Navigator.pop(context);
                setState(() {
                  _photoSource = 'url';
                  _selectedImage = null;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Advokat Baru'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildSectionTitle('Informasi Dasar', Icons.person),
            _buildTextField(
              controller: _namaController,
              label: 'Nama Lengkap',
              hint: 'Contoh: Dr. Ahmad Santoso, S.H., M.H.',
              icon: Icons.person,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Nama tidak boleh kosong';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Section Foto dengan pilihan
            _buildPhotoSection(),

            const SizedBox(height: 16),
            _buildTextField(
              controller: _wilayahController,
              label: 'Wilayah Praktik',
              hint: 'Contoh: Jakarta Pusat',
              icon: Icons.location_on,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Wilayah praktik tidak boleh kosong';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _kotaController,
              label: 'Kota',
              hint: 'Contoh: Jakarta',
              icon: Icons.location_city,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Kota tidak boleh kosong';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _pengalamanController,
              label: 'Pengalaman (Tahun)',
              hint: '15',
              icon: Icons.work,
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Pengalaman tidak boleh kosong';
                }
                if (int.tryParse(value) == null) {
                  return 'Harus berupa angka';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _deskripsiController,
              label: 'Deskripsi Singkat',
              hint: 'Jelaskan keahlian dan pengalaman...',
              icon: Icons.description,
              maxLines: 4,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Deskripsi tidak boleh kosong';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),

            _buildSectionTitle('Bidang Keahlian', Icons.school),
            _buildBidangKeahlianSelector(),
            const SizedBox(height: 24),

            // Section Statistik Kinerja
            _buildSectionTitle('Data Kinerja & Statistik', Icons.bar_chart),
            const Text(
              'Masukkan data kinerja advokat untuk tracking performa',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    controller: _jumlahKasusController,
                    label: 'Total Kasus',
                    hint: '150',
                    icon: Icons.gavel,
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Wajib diisi';
                      }
                      if (int.tryParse(value) == null) {
                        return 'Harus angka';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildTextField(
                    controller: _kasusSelesaiController,
                    label: 'Kasus Selesai',
                    hint: '135',
                    icon: Icons.check_circle,
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Wajib diisi';
                      }
                      if (int.tryParse(value) == null) {
                        return 'Harus angka';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    controller: _kasusMenangController,
                    label: 'Kasus Menang',
                    hint: '120',
                    icon: Icons.emoji_events,
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Wajib diisi';
                      }
                      if (int.tryParse(value) == null) {
                        return 'Harus angka';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildTextField(
                    controller: _kasusKalahController,
                    label: 'Kasus Kalah',
                    hint: '15',
                    icon: Icons.close,
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Wajib diisi';
                      }
                      if (int.tryParse(value) == null) {
                        return 'Harus angka';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Info perhitungan otomatis
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.info, color: Colors.blue.shade700, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Win Rate akan dihitung otomatis: (Kasus Menang / Kasus Selesai) × 100%',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blue.shade700,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _submitForm,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E3A8A),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Simpan Data Advokat',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF1E3A8A)),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E3A8A),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Foto Profil',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),

            // Preview foto jika sudah dipilih
            if (_selectedImage != null)
              Center(
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(
                        _selectedImage!,
                        height: 150,
                        width: 150,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: CircleAvatar(
                        backgroundColor: Colors.red,
                        radius: 16,
                        child: IconButton(
                          icon: const Icon(Icons.close, size: 16, color: Colors.white),
                          padding: EdgeInsets.zero,
                          onPressed: () {
                            setState(() {
                              _selectedImage = null;
                            });
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 12),

            // Tombol pilih foto
            OutlinedButton.icon(
              onPressed: _showImageSourceDialog,
              icon: const Icon(Icons.add_photo_alternate),
              label: Text(_selectedImage != null ? 'Ganti Foto' : 'Pilih Foto'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
              ),
            ),

            const SizedBox(height: 12),
            const Text(
              'atau',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 12),

            // Input URL sebagai alternatif
            if (_photoSource == 'url')
              _buildTextField(
                controller: _fotoController,
                label: 'URL Foto (Opsional)',
                hint: 'https://example.com/foto.jpg',
                icon: Icons.link,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
      validator: validator,
      keyboardType: keyboardType,
      maxLines: maxLines,
    );
  }

  Widget _buildBidangKeahlianSelector() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pilih bidang keahlian (minimal 1):',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _availableBidang.map((bidang) {
                final isSelected = _selectedBidangKeahlian.contains(bidang);
                return FilterChip(
                  label: Text(bidang),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _selectedBidangKeahlian.add(bidang);
                      } else {
                        _selectedBidangKeahlian.remove(bidang);
                      }
                    });
                  },
                  selectedColor: Colors.blue.shade100,
                  checkmarkColor: Colors.blue.shade700,
                );
              }).toList(),
            ),
            if (_selectedBidangKeahlian.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  'Pilih minimal 1 bidang keahlian',
                  style: TextStyle(color: Colors.red, fontSize: 12),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      if (_selectedBidangKeahlian.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pilih minimal 1 bidang keahlian'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // Validasi foto (harus ada foto atau URL)
      if (_selectedImage == null && _fotoController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pilih foto atau masukkan URL foto'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // Parse data kinerja
      final jumlahKasus = int.parse(_jumlahKasusController.text);
      final kasusSelesai = int.parse(_kasusSelesaiController.text);
      final kasusMenang = int.parse(_kasusMenangController.text);
      final kasusKalah = int.parse(_kasusKalahController.text);

      // Validasi logika data
      if (kasusSelesai > jumlahKasus) {
        _showError('Kasus selesai tidak boleh lebih besar dari total kasus');
        return;
      }

      if (kasusMenang + kasusKalah > kasusSelesai) {
        _showError('Total kasus menang + kalah tidak boleh lebih dari kasus selesai');
        return;
      }

      // Hitung win rate
      final winRate = kasusSelesai > 0
          ? (kasusMenang / kasusSelesai) * 100
          : 0.0;

      // Hitung kasus menunggu
      final kasusMenunggu = jumlahKasus - kasusSelesai;

      // Generate ID unik
      final newId = DateTime.now().millisecondsSinceEpoch.toString();

      // Generate data bulanan berdasarkan total kasus
      // Distribusi sederhana: bagi rata per bulan (bisa dikustomisasi)
      final kasusPerBulan = (jumlahKasus / 6).round();
      final selesaiPerBulan = (kasusSelesai / 6).round();

      final dataBulanan = [
        DataBulanan(bulan: 'Jan', jumlahKasus: kasusPerBulan, kasusSelesai: selesaiPerBulan),
        DataBulanan(bulan: 'Feb', jumlahKasus: kasusPerBulan, kasusSelesai: selesaiPerBulan),
        DataBulanan(bulan: 'Mar', jumlahKasus: kasusPerBulan, kasusSelesai: selesaiPerBulan),
        DataBulanan(bulan: 'Apr', jumlahKasus: kasusPerBulan, kasusSelesai: selesaiPerBulan),
        DataBulanan(bulan: 'Mei', jumlahKasus: kasusPerBulan, kasusSelesai: selesaiPerBulan),
        DataBulanan(bulan: 'Jun', jumlahKasus: kasusPerBulan, kasusSelesai: selesaiPerBulan),
      ];

      // Buat objek Statistik
      final statistik = Statistik(
        jumlahKasus: jumlahKasus,
        kasusSelesai: kasusSelesai,
        kasusMenunggu: kasusMenunggu,
        kasusMenang: kasusMenang,
        kasusKalah: kasusKalah,
        winRate: winRate,
        dataBulanan: dataBulanan,
      );

      // Buat riwayat perkara dengan contoh data
      final riwayat = RiwayatPerkara(
        perkaraSelesai: kasusMenang > 0 ? [
          Perkara(
            nomorPerkara: '${DateTime.now().year}/Pdt.G/${DateTime.now().month}/PN',
            judulPerkara: 'Kasus Contoh Selesai',
            jenisHukum: _selectedBidangKeahlian.isNotEmpty ? _selectedBidangKeahlian.first : 'Umum',
            tahun: DateTime.now().year.toString(),
            status: 'Menang',
            deskripsi: 'Perkara yang berhasil diselesaikan',
          ),
        ] : [],
        perkaraBerjalan: kasusMenunggu > 0 ? [
          Perkara(
            nomorPerkara: '${DateTime.now().year}/Pid.B/${DateTime.now().month}/PN',
            judulPerkara: 'Kasus Dalam Proses',
            jenisHukum: _selectedBidangKeahlian.length > 1 ? _selectedBidangKeahlian[1] : 'Umum',
            tahun: DateTime.now().year.toString(),
            status: 'Berjalan',
            deskripsi: 'Perkara sedang dalam proses persidangan',
          ),
        ] : [],
      );

      // Tentukan foto URL (dari upload atau dari input URL)
      String fotoUrl = _fotoController.text;
      if (_selectedImage != null) {
        // Dalam implementasi real, upload ke server dan dapatkan URL
        // Untuk demo, gunakan path lokal
        fotoUrl = _selectedImage!.path;
      }

      // Buat objek Advokat baru
      final newAdvokat = Advokat(
        id: newId,
        nama: _namaController.text,
        foto: fotoUrl,
        wilayahPraktik: _wilayahController.text,
        kota: _kotaController.text,
        deskripsi: _deskripsiController.text,
        pengalaman: int.parse(_pengalamanController.text),
        bidangKeahlian: _selectedBidangKeahlian,
        statistik: statistik,
        riwayat: riwayat,
      );

      // Callback ke parent untuk menambah data
      widget.onAdvokatAdded(newAdvokat);

      // Tampilkan snackbar sukses
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${newAdvokat.nama} berhasil ditambahkan dengan Win Rate ${winRate.toStringAsFixed(1)}%'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 3),
        ),
      );

      // Kembali ke halaman sebelumnya
      Navigator.pop(context);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  void dispose() {
    _namaController.dispose();
    _fotoController.dispose();
    _wilayahController.dispose();
    _kotaController.dispose();
    _deskripsiController.dispose();
    _pengalamanController.dispose();
    _jumlahKasusController.dispose();
    _kasusSelesaiController.dispose();
    _kasusMenangController.dispose();
    _kasusKalahController.dispose();
    super.dispose();
  }
}