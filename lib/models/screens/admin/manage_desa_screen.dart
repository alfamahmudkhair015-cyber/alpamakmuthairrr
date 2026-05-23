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

  final _bgDeep = const Color(0xFF021E1C);
  final _card = const Color(0xFF0B3B35);
  final _cardBorder = const Color(0x2E5ED39A);
  final _textDim = const Color(0xFF8FA7A0);
  final _textMuted = const Color(0xFFC6D2CE);
  final _gold = const Color(0xFFFFC857);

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
    _fasilitas
      ..clear()
      ..addAll(List<String>.from(data['fasilitas'] ?? []));

    _isEditing = true;
    _editingId = data['id'] as String?;
    setState(() {});
  }

  void _saveDesa() {
    if (_formKey.currentState?.validate() != true) return;

    final desaData = {
      'id': _editingId ?? DateTime.now().millisecondsSinceEpoch.toString(),
      'nama': _namaController.text.trim(),
      'lokasi': _lokasiController.text.trim(),
      'harga': _hargaController.text.trim(),
      'deskripsi': _deskripsiController.text.trim(),
      'jam_buka': _jamBukaController.text.trim(),
      'imageUrl': _imageUrlController.text.trim().isNotEmpty
          ? _imageUrlController.text.trim()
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
          _isEditing
              ? 'Berhasil memperbarui desa wisata'
              : 'Berhasil menambahkan desa wisata',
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
      const SnackBar(content: Text('Berhasil menghapus desa wisata')),
    );
  }

  void _addFasilitas() {
    if (_fasilitasController.text.trim().isEmpty) return;

    setState(() {
      _fasilitas.add(_fasilitasController.text.trim());
      _fasilitasController.clear();
    });
  }

  InputDecoration _darkInputDecoration(
      {required String label, String? prefix}) {
    return InputDecoration(
      labelText: label,
      prefixText: prefix,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: _cardBorder, width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: _cardBorder, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
            color: AppColors.primary.withValues(alpha: 0.85), width: 1.5),
      ),
      filled: true,
      fillColor: _card.withValues(alpha: 0.25),
      labelStyle: GoogleFonts.poppins(color: _textMuted),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgDeep,
      appBar: AppBar(
        title: Text(
          'Kelola Desa Wisata',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        backgroundColor: _bgDeep.withValues(alpha: 0.0),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _card,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: _cardBorder, width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.25),
                  blurRadius: 18,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Kelola Desa Wisata',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _namaController,
                    decoration: _darkInputDecoration(
                      label: 'Nama Desa Wisata',
                    ),
                    style: GoogleFonts.poppins(color: Colors.white),
                    validator: (value) =>
                        value?.isEmpty == true ? 'Nama desa wajib diisi' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _lokasiController,
                    decoration: _darkInputDecoration(label: 'Lokasi'),
                    style: GoogleFonts.poppins(color: Colors.white),
                    validator: (value) =>
                        value?.isEmpty == true ? 'Lokasi wajib diisi' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _hargaController,
                    decoration: _darkInputDecoration(
                      label: 'Harga Tiket',
                      prefix: 'Rp ',
                    ),
                    keyboardType: TextInputType.number,
                    style: GoogleFonts.poppins(color: Colors.white),
                    validator: (value) =>
                        value?.isEmpty == true ? 'Harga wajib diisi' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _deskripsiController,
                    decoration: _darkInputDecoration(label: 'Deskripsi'),
                    maxLines: 3,
                    style: GoogleFonts.poppins(color: Colors.white),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _jamBukaController,
                    decoration: _darkInputDecoration(label: 'Jam Buka'),
                    style: GoogleFonts.poppins(color: Colors.white),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _imageUrlController,
                    decoration: _darkInputDecoration(label: 'Image URL'),
                    style: GoogleFonts.poppins(color: Colors.white),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _fasilitasController,
                    decoration: InputDecoration(
                      labelText: 'Fasilitas',
                      filled: true,
                      fillColor: _card.withValues(alpha: 0.25),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: _cardBorder, width: 1),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: _cardBorder, width: 1),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(
                            color: AppColors.primary.withValues(alpha: 0.85),
                            width: 1.5),
                      ),
                      labelStyle: GoogleFonts.poppins(color: _textMuted),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 14),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.add_rounded),
                        color: AppColors.primary,
                        onPressed: _addFasilitas,
                      ),
                    ),
                    style: GoogleFonts.poppins(color: Colors.white),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    children: _fasilitas
                        .map(
                          (item) => Chip(
                            label: Text(
                              item,
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                            backgroundColor:
                                AppColors.primary.withValues(alpha: 0.15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999),
                              side: BorderSide(
                                color:
                                    AppColors.primary.withValues(alpha: 0.35),
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _saveDesa,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        _isEditing ? 'Perbarui Desa' : 'Tambah Desa',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Daftar Desa Wisata',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          ..._desaList.map((desa) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _card,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: _cardBorder, width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    desa['nama'] ?? '',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    desa['lokasi'] ?? '',
                    style: GoogleFonts.poppins(
                      color: _textDim,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Rp ${desa['harga']}',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      Text(
                        '⭐ ${desa['rating']}',
                        style: GoogleFonts.poppins(
                          color: _gold,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      TextButton.icon(
                        onPressed: () => _editDesa(desa),
                        icon: const Icon(Icons.edit_rounded),
                        label: const Text('Edit'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      TextButton.icon(
                        onPressed: () => _deleteDesa(desa['id'] as String),
                        icon: const Icon(Icons.delete_outline_rounded),
                        label: Text(
                          'Hapus',
                          style: TextStyle(color: AppColors.error),
                        ),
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
