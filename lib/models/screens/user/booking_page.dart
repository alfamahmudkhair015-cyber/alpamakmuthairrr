import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Booking Paket Wisata Lombok',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Plus Jakarta Sans',
        colorScheme: const ColorScheme(
          brightness: Brightness.light,
          primary: Color(0xFF00677C),
          onPrimary: Colors.white,
          secondary: Color(0xFF306670),
          onSecondary: Colors.white,
          error: Color(0xFFBA1A1A),
          onError: Colors.white,
          surface: Color(0xFFF7FAFE),
          onSurface: Color(0xFF181C1F),
        ),
        scaffoldBackgroundColor: const Color(0xFFF7FAFE),
        useMaterial3: true,
      ),
      home: const BookingPage(),
    );
  }
}

// ─── Color tokens ───────────────────────────────────────────────
class AppColors {
  static const primary = Color(0xFF00677C);
  static const primaryContainer = Color(0xFF00AFD1);
  static const onPrimary = Colors.white;
  static const secondary = Color(0xFF306670);
  static const secondaryContainer = Color(0xFFB5EBF7);
  static const onSecondaryContainer = Color(0xFF366C76);
  static const background = Color(0xFFF7FAFE);
  static const surface = Color(0xFFF7FAFE);
  static const surfaceContainerLowest = Colors.white;
  static const surfaceContainerLow = Color(0xFFF1F4F8);
  static const surfaceContainer = Color(0xFFEBEEF2);
  static const onSurface = Color(0xFF181C1F);
  static const onSurfaceVariant = Color(0xFF3D494D);
  static const outlineVariant = Color(0xFFBCC9CE);
  static const outline = Color(0xFF6D797E);
  static const tertiary = Color(0xFF4F6073);
}

// ─── Main Booking Page ───────────────────────────────────────────
class BookingPage extends StatefulWidget {
  const BookingPage({super.key});

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  int _duration = 3;
  int _pax = 2;
  int _selectedHotel = 1; // 0 = bintang2, 1 = bintang3, 2 = bintang4
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  DateTime? _selectedDate;

  static const List<Map<String, String>> _hotelOptions = [
    {'title': 'Hotel Bintang 2', 'subtitle': 'Pilihan Hemat & Nyaman'},
    {'title': 'Hotel Bintang 3', 'subtitle': 'Best Value Selection'},
    {'title': 'Hotel Bintang 4', 'subtitle': 'Premium Experience'},
  ];

  static const List<String> _includes = [
    'Jemput Bandara',
    'Hotel',
    'Transportasi',
    'Tiket Wisata',
    'Driver/Guide',
  ];

  String get _totalPrice => 'Rp4.500.000';

  String get _hotelLabel => _hotelOptions[_selectedHotel]['title']!;

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: AppColors.surfaceContainerLowest,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 140),
        children: [
          _HeroCard(),
          const SizedBox(height: 16),
          _DataDiriSection(controller: _nameController),
          const SizedBox(height: 16),
          _DetailTourSection(
            duration: _duration,
            pax: _pax,
            selectedDate: _selectedDate,
            onDurationDecrement: () {
              if (_duration > 1) setState(() => _duration--);
            },
            onDurationIncrement: () => setState(() => _duration++),
            onPaxDecrement: () {
              if (_pax > 1) setState(() => _pax--);
            },
            onPaxIncrement: () => setState(() => _pax++),
            onPickDate: _pickDate,
          ),
          const SizedBox(height: 16),
          _HotelSection(
            selectedIndex: _selectedHotel,
            options: _hotelOptions,
            onSelect: (i) => setState(() => _selectedHotel = i),
          ),
          const SizedBox(height: 16),
          _NotesSection(controller: _notesController),
          const SizedBox(height: 16),
          _SummarySection(
            duration: _duration,
            pax: _pax,
            hotelLabel: _hotelLabel,
            includes: _includes,
            totalPrice: _totalPrice,
          ),
        ],
      ),
      bottomSheet: _BottomCTA(totalPrice: _totalPrice),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.background,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: AppColors.primary),
        onPressed: () {},
      ),
      title: const Text(
        'Booking',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.onSurface,
        ),
      ),
    );
  }
}

// ─── Hero Card ───────────────────────────────────────────────────
class _HeroCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'TRAVEL TO',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.5,
              color: AppColors.tertiary,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Paket Wisata Lombok Custom',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.onSurface,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.secondaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.star_rounded,
                        color: AppColors.primary, size: 14),
                    SizedBox(width: 4),
                    Text(
                      '4.9',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                '(120 Reviews)',
                style:
                    TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Data Diri Section ───────────────────────────────────────────
class _DataDiriSection extends StatelessWidget {
  final TextEditingController controller;
  const _DataDiriSection({required this.controller});

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(icon: Icons.person_rounded, title: 'Data Diri'),
          const SizedBox(height: 16),
          const Text(
            'Nama Lengkap',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            style: const TextStyle(fontSize: 16, color: AppColors.onSurface),
            decoration: InputDecoration(
              hintText: 'Masukkan nama lengkap',
              hintStyle: const TextStyle(color: AppColors.outlineVariant),
              filled: true,
              fillColor: AppColors.surfaceContainerLow,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                    color: AppColors.primaryContainer, width: 2),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Detail Tour Section ─────────────────────────────────────────
class _DetailTourSection extends StatelessWidget {
  final int duration;
  final int pax;
  final DateTime? selectedDate;
  final VoidCallback onDurationDecrement;
  final VoidCallback onDurationIncrement;
  final VoidCallback onPaxDecrement;
  final VoidCallback onPaxIncrement;
  final VoidCallback onPickDate;

  const _DetailTourSection({
    required this.duration,
    required this.pax,
    required this.selectedDate,
    required this.onDurationDecrement,
    required this.onDurationIncrement,
    required this.onPaxDecrement,
    required this.onPaxIncrement,
    required this.onPickDate,
  });

  String get _dateLabel {
    if (selectedDate == null) return 'Pilih Tanggal';
    return '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}';
  }

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(
              icon: Icons.confirmation_number_rounded, title: 'Detail Tour'),
          const SizedBox(height: 20),
          _StepperRow(
            label: 'Durasi Tour (Hari)',
            count: duration,
            unit: 'Hari',
            onDecrement: onDurationDecrement,
            onIncrement: onDurationIncrement,
          ),
          const SizedBox(height: 16),
          _StepperRow(
            label: 'Jumlah Peserta',
            count: pax,
            unit: 'Orang',
            onDecrement: onPaxDecrement,
            onIncrement: onPaxIncrement,
          ),
          const SizedBox(height: 16),
          const Text(
            'Tanggal Tour',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: onPickDate,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_month_rounded,
                      color: AppColors.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _dateLabel,
                      style: const TextStyle(
                          fontSize: 16, color: AppColors.onSurface),
                    ),
                  ),
                  const Icon(Icons.chevron_right,
                      color: AppColors.outlineVariant),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepperRow extends StatelessWidget {
  final String label;
  final int count;
  final String unit;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  const _StepperRow({
    required this.label,
    required this.count,
    required this.unit,
    required this.onDecrement,
    required this.onIncrement,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _StepperButton(icon: Icons.remove, onTap: onDecrement),
              Row(
                children: [
                  Text(
                    '$count',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onSurface,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    unit,
                    style: const TextStyle(
                        fontSize: 16, color: AppColors.onSurfaceVariant),
                  ),
                ],
              ),
              _StepperButton(icon: Icons.add, onTap: onIncrement),
            ],
          ),
        ),
      ],
    );
  }
}

class _StepperButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _StepperButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, color: AppColors.primary, size: 20),
      ),
    );
  }
}

// ─── Hotel Section ───────────────────────────────────────────────
class _HospitalitySection extends StatelessWidget {
  final int selectedIndex;
  final List<Map<String, String>> options;
  final ValueChanged<int> onSelect;

  const _HospitalitySection({
    required this.selectedIndex,
    required this.options,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(icon: Icons.hotel_rounded, title: 'Pilihan Hotel'),
          const SizedBox(height: 16),
          ...options.asMap().entries.map((entry) {
            final i = entry.key;
            final opt = entry.value;
            final isSelected = selectedIndex == i;
            return Padding(
              padding: EdgeInsets.only(bottom: i < options.length - 1 ? 10 : 0),
              child: GestureDetector(
                onTap: () => onSelect(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.secondaryContainer.withOpacity(0.2)
                        : AppColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primaryContainer
                          : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              opt['title']!,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.onSurface,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              opt['subtitle']!,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.outline,
                            width: 2,
                          ),
                          color: isSelected
                              ? AppColors.primary
                              : Colors.transparent,
                        ),
                        child: isSelected
                            ? const Icon(Icons.circle,
                                color: Colors.white, size: 8)
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

// NOTE: Keeping original class name `_HotelSection` for compatibility
class _HotelSection extends StatelessWidget {
  final int selectedIndex;
  final List<Map<String, String>> options;
  final ValueChanged<int> onSelect;

  const _HotelSection({
    required this.selectedIndex,
    required this.options,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(icon: Icons.hotel_rounded, title: 'Pilihan Hotel'),
          const SizedBox(height: 16),
          ...options.asMap().entries.map((entry) {
            final i = entry.key;
            final opt = entry.value;
            final isSelected = selectedIndex == i;
            return Padding(
              padding: EdgeInsets.only(bottom: i < options.length - 1 ? 10 : 0),
              child: GestureDetector(
                onTap: () => onSelect(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.secondaryContainer.withOpacity(0.2)
                        : AppColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primaryContainer
                          : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              opt['title']!,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.onSurface,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              opt['subtitle']!,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.outline,
                            width: 2,
                          ),
                          color: isSelected
                              ? AppColors.primary
                              : Colors.transparent,
                        ),
                        child: isSelected
                            ? const Icon(Icons.circle,
                                color: Colors.white, size: 8)
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

// ─── Notes Section ───────────────────────────────────────────────
class _NotesSection extends StatelessWidget {
  final TextEditingController controller;
  const _NotesSection({required this.controller});

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.secondaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.edit_note_rounded,
                    color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              const Text(
                'Catatan Tambahan ',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const Text(
                '(Opsional)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: controller,
            maxLines: 4,
            style: const TextStyle(fontSize: 16, color: AppColors.onSurface),
            decoration: InputDecoration(
              hintText:
                  'Request kamar twin, Membawa anak, Request private tour...',
              hintStyle: const TextStyle(
                  color: AppColors.outlineVariant, fontSize: 14),
              filled: true,
              fillColor: AppColors.surfaceContainerLow,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                    color: AppColors.primaryContainer, width: 2),
              ),
              contentPadding: const EdgeInsets.all(16),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Summary Section ─────────────────────────────────────────────
class _SummarySection extends StatelessWidget {
  final int duration;
  final int pax;
  final String hotelLabel;
  final List<String> includes;
  final String totalPrice;

  const _SummarySection({
    required this.duration,
    required this.pax,
    required this.hotelLabel,
    required this.includes,
    required this.totalPrice,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        border: const Border(
          left: BorderSide(color: AppColors.primary, width: 4),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Ringkasan Booking',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const Icon(Icons.receipt_long_rounded, color: AppColors.primary),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: const BoxDecoration(
              border: Border.symmetric(
                horizontal: BorderSide(color: AppColors.surfaceContainer),
              ),
            ),
            child: Column(
              children: [
                _SummaryRow(label: 'Paket', value: '$duration Hari'),
                const SizedBox(height: 8),
                _SummaryRow(label: 'Peserta', value: '$pax Orang'),
                const SizedBox(height: 8),
                _SummaryRow(label: 'Hotel', value: hotelLabel),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children:
                includes.map((item) => _IncludeChip(label: item)).toList(),
          ),
          const SizedBox(height: 16),
          const Text(
            'Total Estimasi',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            totalPrice,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  const _SummaryRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style:
              const TextStyle(fontSize: 14, color: AppColors.onSurfaceVariant),
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _IncludeChip extends StatelessWidget {
  final String label;
  const _IncludeChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.secondaryContainer.withOpacity(0.3),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle_rounded,
              color: AppColors.primary, size: 16),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.5,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Bottom CTA ──────────────────────────────────────────────────
class _BottomCTA extends StatelessWidget {
  final String totalPrice;
  const _BottomCTA({required this.totalPrice});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Total',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      totalPrice,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: const [
                    Text(
                      'Tersedia',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      'Slot Tersedia',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.secondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.chat_rounded, color: Colors.white),
              label: const Text(
                'Continue via WhatsApp',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryContainer,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Shared Widgets ──────────────────────────────────────────────
class _SectionCard extends StatelessWidget {
  final Widget child;
  const _SectionCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  const _SectionHeader({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.secondaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppColors.primary),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
