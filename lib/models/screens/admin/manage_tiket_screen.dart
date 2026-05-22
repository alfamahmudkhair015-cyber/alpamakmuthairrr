import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:desa_wisata/utils/colors.dart';

class ManageTiketScreen extends StatefulWidget {
  const ManageTiketScreen({super.key});

  @override
  State<ManageTiketScreen> createState() => _ManageTiketScreenState();
}

class _ManageTiketScreenState extends State<ManageTiketScreen> {
  final _formKey = GlobalKey<FormState>();
  final _hargaController = TextEditingController();
  final _stokController = TextEditingController();
  String _selectedDesa = 'Desa Batu';
  String _selectedTipe = 'Reguler';

  final List<String> _tipeTiket = ['Reguler', 'Premium', 'VIP'];
  final List<Map<String, dynamic>> _daftarDesa = [
    {'id': 'desa-1', 'nama': 'Desa Batu'},
    {'id': 'desa-2', 'nama': 'Desa Tamansari'},
  ];

  final List<Map<String, dynamic>> _dummyTickets = [
    {'desa': 'Desa Batu', 'tipe': 'Reguler', 'harga': 50000, 'stok': 20},
    {'desa': 'Desa Tamansari', 'tipe': 'Premium', 'harga': 75000, 'stok': 10},
  ];

  @override
  void dispose() {
    _hargaController.dispose();
    _stokController.dispose();
    super.dispose();
  }

  void _saveTiket() {
    if (_formKey.currentState?.validate() != true) return;

    setState(() {
      _dummyTickets.insert(0, {
        'desa': _selectedDesa,
        'tipe': _selectedTipe,
        'harga': int.parse(_hargaController.text),
        'stok': int.parse(_stokController.text),
      });
    });

    _hargaController.clear();
    _stokController.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Tiket berhasil disimpan')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Manage Harga Tiket',
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(18)),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Tambah Harga Tiket',
                      style: GoogleFonts.poppins(
                          fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedDesa,
                    decoration: const InputDecoration(
                        labelText: 'Pilih Desa Wisata',
                        border: OutlineInputBorder()),
                    items: _daftarDesa.map((desa) {
                      return DropdownMenuItem(
                          value: desa['nama'] as String,
                          child: Text(desa['nama'] as String));
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedDesa = value!;
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedTipe,
                    decoration: const InputDecoration(
                        labelText: 'Tipe Tiket', border: OutlineInputBorder()),
                    items: _tipeTiket.map((tipe) {
                      return DropdownMenuItem(value: tipe, child: Text(tipe));
                    }).toList(),
                    onChanged: (value) =>
                        setState(() => _selectedTipe = value!),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _hargaController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                        labelText: 'Harga',
                        border: OutlineInputBorder(),
                        prefixText: 'Rp '),
                    validator: (value) =>
                        value?.isEmpty == true ? 'Harga wajib diisi' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _stokController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                        labelText: 'Stok Tiket', border: OutlineInputBorder()),
                    validator: (value) =>
                        value?.isEmpty == true ? 'Stok wajib diisi' : null,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _saveTiket,
                    style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 48)),
                    child: Text('Simpan Harga Tiket',
                        style: GoogleFonts.poppins()),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text('Daftar Harga Tiket',
              style: GoogleFonts.poppins(
                  fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          ..._dummyTickets.map((ticket) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                  color: Colors.white, borderRadius: BorderRadius.circular(18)),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${ticket['desa']}',
                            style: GoogleFonts.poppins(
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text('${ticket['tipe']}',
                            style: GoogleFonts.poppins(color: AppColors.grey)),
                        const SizedBox(height: 4),
                        Text('Stok: ${ticket['stok']}',
                            style: GoogleFonts.poppins(fontSize: 12)),
                      ],
                    ),
                  ),
                  Text('Rp ${ticket['harga']}',
                      style: GoogleFonts.poppins(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary)),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }
}
