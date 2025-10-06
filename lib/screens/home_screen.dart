import 'package:flutter/material.dart';
import '../models/advokat_model.dart';
import '../models/user_model.dart';
import '../data/dummy_data.dart';
import '../widgets/advokat_image.dart';
import '../services/auth_service.dart';
import 'detail_advokat_screen.dart';
import 'search_screen.dart';
import 'add_advokat_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Advokat> advokatList = [];
  List<Advokat> filteredList = [];
  String selectedKota = 'Semua Kota';
  String selectedBidang = 'Semua Bidang';
  User? currentUser;
  final AuthService _authService = AuthService();
  bool _isLoadingUser = true;

  @override
  void initState() {
    super.initState();
    advokatList = DummyData.getAdvokatList();
    filteredList = advokatList;
    _loadCurrentUser();
  }

  Future<void> _loadCurrentUser() async {
    final user = await _authService.getCurrentUser();
    setState(() {
      currentUser = user;
      _isLoadingUser = false;
    });
  }

  void _addAdvokat(Advokat newAdvokat) {
    setState(() {
      advokatList.add(newAdvokat);
      _filterAdvokat();
    });
  }

  void _filterAdvokat() {
    setState(() {
      filteredList = advokatList.where((advokat) {
        final kotaMatch = selectedKota == 'Semua Kota' || advokat.kota == selectedKota;
        final bidangMatch =
            selectedBidang == 'Semua Bidang' || advokat.bidangKeahlian.contains(selectedBidang);
        return kotaMatch && bidangMatch;
      }).toList();
    });
  }

  Future<void> _handleMenuSelection(String value) async {
    if (value == 'logout') {
      await _authService.logout();
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isAdmin = currentUser?.isAdmin() ?? false;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Daftar Advokat'),
            if (!_isLoadingUser && currentUser != null)
              Text(
                '${currentUser!.nama} (${currentUser!.role})',
                style: const TextStyle(fontSize: 12),
              ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => SearchScreen(advokatList: advokatList)),
              );
            },
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: _handleMenuSelection,
            itemBuilder: (context) => [
              const PopupMenuItem<String>(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, size: 20),
                    SizedBox(width: 8),
                    Text('Logout'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: isAdmin
          ? FloatingActionButton.extended(
        onPressed: () async {
          // navigasi ke AddAdvokatScreen dan tunggu hasil
          final result = await Navigator.push<Advokat?>(
            context,
            MaterialPageRoute(
              builder: (context) => AddAdvokatScreen(onAdvokatAdded: _addAdvokat),
            ),
          );

          // jika AddAdvokatScreen mengembalikan advokat baru, tambahkan
          if (result != null) {
            _addAdvokat(result);
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('Tambah Advokat'),
        backgroundColor: const Color(0xFF1E3A8A),
      )
          : null,
      body: Column(
        children: [
          _buildFilterSection(),
          Expanded(
            child: filteredList.isEmpty ? _buildEmptyState() : _buildAdvokatList(),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 4, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Filter Pencarian', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildDropdown(
                  value: selectedKota,
                  items: DummyData.getKotaList(),
                  onChanged: (value) {
                    setState(() => selectedKota = value!);
                    _filterAdvokat();
                  },
                  hint: 'Pilih Kota',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildDropdown(
                  value: selectedBidang,
                  items: DummyData.getBidangHukumList(),
                  onChanged: (value) {
                    setState(() => selectedBidang = value!);
                    _filterAdvokat();
                  },
                  hint: 'Pilih Bidang',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown({
    required String value,
    required List<String> items,
    required Function(String?) onChanged,
    required String hint,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(8)),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: items.contains(value) ? value : items.first,
          isExpanded: true,
          items: items.map((String item) {
            return DropdownMenuItem<String>(value: item, child: Text(item, style: const TextStyle(fontSize: 14), overflow: TextOverflow.ellipsis));
          }).toList(),
          onChanged: onChanged,
          hint: Text(hint),
        ),
      ),
    );
  }

  Widget _buildAdvokatList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: filteredList.length,
      itemBuilder: (context, index) {
        final advokat = filteredList[index];
        return _buildAdvokatCard(advokat);
      },
    );
  }

  Widget _buildAdvokatCard(Advokat advokat) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => DetailAdvokatScreen(advokat: advokat)));
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 35,
                backgroundColor: Colors.grey.shade200,
                child: ClipOval(
                  child: AdvokatImage(imagePath: advokat.foto, width: 70, height: 70),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(advokat.nama, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.location_on, size: 16, color: Colors.grey),
                        const SizedBox(width: 4),
                        Expanded(child: Text(advokat.wilayahPraktik, style: const TextStyle(fontSize: 14, color: Colors.grey))),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: advokat.bidangKeahlian.take(2).map((bidang) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(4)),
                          child: Text(bidang, style: TextStyle(fontSize: 11, color: Colors.blue.shade700)),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _buildStatChip(Icons.work, '${advokat.pengalaman} Tahun'),
                        const SizedBox(width: 12),
                        _buildStatChip(Icons.trending_up, '${advokat.statistik.winRate.toStringAsFixed(1)}% Win', color: Colors.green),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatChip(IconData icon, String label, {Color? color}) {
    return Row(
      children: [
        Icon(icon, size: 14, color: color ?? Colors.grey),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 12, color: color ?? Colors.grey, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          const Text('Tidak ada advokat ditemukan', style: TextStyle(fontSize: 16, color: Colors.grey)),
          const SizedBox(height: 8),
          const Text('Coba ubah filter pencarian', style: TextStyle(fontSize: 14, color: Colors.grey)),
        ],
      ),
    );
  }
}
