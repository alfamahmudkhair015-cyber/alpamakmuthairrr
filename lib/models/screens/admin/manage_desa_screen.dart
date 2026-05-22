import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:desa_wisata/utils/colors.dart';

class ManageDesaScreen extends StatefulWidget {
  const ManageDesaScreen({super.key});

  @override
  State<ManageDesaScreen> createState() => _ManageDesaScreenState();
}

class _ManageDesaScreenState extends State<ManageDesaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _lokasiController = TextEditingController();
  final _hargaController = TextEditingController();
  final _deskripsiController = TextEditingController();
  final _jamBukaController = TextEditingController();
  final _imageUrlController = TextEditingController();
  final _fasilitasController = TextEditingController();
  final List<String> _fasilitas = [];
  final List<Map<String, dynamic>> _desaList = [
    {
      'id': 'desa-1',
      'nama': 'Desa Batu',
      'lokasi': 'Karangasem',
      'harga': '50.000',
      'rating': 4.8,
    },
    {
      'id': 'desa-2',
      'nama': 'Desa Tamansari',
      'lokasi': 'Banjar',
      'harga': '35.000',
      'rating': 4.5,
    },
  ];
  bool _isEditing = false;
  String? _editingId;

  @override
  void dispose() {
    _namaController.dispose();
    _lokasiController.dispose();
    _hargaController.dispose();
    _deskripsiController.dispose();
    _jamBukaController.dispose();
    _imageUrlController.dispose();
    _fasilitasController.dispose();
    super.dispose();
  }

  void _resetForm() {
    _namaController.clear();
    _lokasiController.clear();
    _hargaController.clear();
    _deskripsiController.clear();
    _jamBukaController.clear();
    _imageUrlController.clear();
    _fasilitasController.clear();
    _fasilitas.clear();
    _isEditing = false;
    _editingId = null;
    setState(() {});
  }

  void _editDesa(Map<String, dynamic> data) {
    _namaController.text = data['nama'] ?? '';
    _lokasiController.text = data['lokasi'] ?? '';
    _hargaController.text = data['harga']?.toString() ?? '';
    _deskripsiController.text = data['deskripsi'] ?? '';
    _jamBukaController.text = data['jam_buka'] ?? '';
    _imageUrlController.text = data['imageUrl'] ?? '';
    _fasilitas.clear();
    _fasilitas.addAll(List<String>.from(data['fasilitas'] ?? []));
    _isEditing = true;
    _editingId = data['id'] as String?;
    setState(() {});
  }

  void _saveDesa() {
    if (_formKey.currentState?.validate() != true) return;

    final desaData = {
      'id': _editingId ?? DateTime.now().millisecondsSinceEpoch.toString(),
      'nama': _namaController.text,
      'lokasi': _lokasiController.text,
      'harga': _hargaController.text,
      'deskripsi': _deskripsiController.text,
      'jam_buka': _jamBukaController.text,
      'imageUrl': _imageUrlController.text.isNotEmpty
          ? _imageUrlController.text
          : 'https://picsum.photos/400/300',
      'fasilitas': List<String>.from(_fasilitas),
      'rating': 4.5,
    };

    setState(() {
      if (_isEditing && _editingId != null) {
        final index = _desaList.indexWhere((desa) => desa['id'] == _editingId);
        if (index >= 0) {
          _desaList[index] = desaData;
        }
      } else {
        _desaList.insert(0, desaData);
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isEditing ? 'Desa wisata berhasil diupdate' : 'Desa wisata berhasil ditambahkan',
        ),
      ),
    );

    _resetForm();
  }

  void _deleteDesa(String id) {
    setState(() {
      _desaList.removeWhere((desa) => desa['id'] == id);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Desa wisata berhasil dihapus')),
    );
  }

  void _addFasilitas() {
    if (_fasilitasController.text.isNotEmpty) {
      setState(() {
        _fasilitas.add(_fasilitasController.text);
        _fasilitasController.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Manage Desa Wisata', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Tambah atau Edit Desa Wisata', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _namaController,
                    decoration: const InputDecoration(labelText: 'Nama Desa Wisata', border: OutlineInputBorder()),
                    validator: (value) => value?.isEmpty == true ? 'Nama desa wajib diisi' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _lokasiController,
                    decoration: const InputDecoration(labelText: 'Lokasi', border: OutlineInputBorder()),
                    validator: (value) => value?.isEmpty == true ? 'Lokasi wajib diisi' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _hargaController,
                    decoration: const InputDecoration(labelText: 'Harga Tiket', border: OutlineInputBorder(), prefixText: 'Rp '),
                    keyboardType: TextInputType.number,
                    validator: (value) => value?.isEmpty == true ? 'Harga wajib diisi' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _deskripsiController,
                    decoration: const InputDecoration(labelText: 'Deskripsi', border: OutlineInputBorder()),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _jamBukaController,
                    decoration: const InputDecoration(labelText: 'Jam Buka', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _imageUrlController,
                    decoration: const InputDecoration(labelText: 'Image URL', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _fasilitasController,
                    decoration: InputDecoration(
                      labelText: 'Fasilitas',
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: _addFasilitas,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    children: _fasilitas.map((item) => Chip(label: Text(item))).toList(),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _saveDesa,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 48),
                    ),
                    child: Text(_isEditing ? 'Update Desa' : 'Tambah Desa', style: GoogleFonts.poppins()),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text('Daftar Desa Wisata', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          ..._desaList.map((desa) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(desa['nama'] ?? '', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text(desa['lokasi'] ?? '', style: GoogleFonts.poppins(color: AppColors.grey)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(child: Text('Rp ${desa['harga']}', style: GoogleFonts.poppins(fontWeight: FontWeight.w600))),
                      Text('⭐ ${desa['rating']}', style: GoogleFonts.poppins(color: AppColors.primary)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      TextButton(onPressed: () => _editDesa(desa), child: const Text('Edit')),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: () => _deleteDesa(desa['id'] as String),
                        child: Text('Hapus', style: TextStyle(color: AppColors.error)),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }
}
