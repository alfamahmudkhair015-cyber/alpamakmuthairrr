import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'profile_helpers.dart';

const _bgDeep = Color(0xFF021E1C);
const _bgMid = Color(0xFF03312C);
const _bgLight = Color(0xFF06463E);
const _card = Color(0xFF0B3B35);
const _cb = Color(0x2E5ED39A);
const _emerald = Color(0xFF5ED39A);
const _emeraldB = Color(0xFF7EF2B1);
const _gold = Color(0xFFFFC857);
const _tp = Color(0xFFFFFFFF);
const _td = Color(0xFF8FA7A0);
const _blue = Color(0xFF38BDF8);
const _purple = Color(0xFFA78BFA);

class _PayMethod {
  final String name, sub, type;
  final IconData icon;
  final Color color;
  bool selected;
  _PayMethod(
      {required this.name,
      required this.sub,
      required this.type,
      required this.icon,
      required this.color,
      this.selected = false});
}

class PaymentMethodsScreen extends StatefulWidget {
  const PaymentMethodsScreen({super.key});
  @override
  State<PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethodsScreen> {
  final List<_PayMethod> _methods = [
    _PayMethod(
        name: 'BCA Virtual Account',
        sub: '**** **** **** 4821',
        type: 'bank',
        icon: Icons.credit_card_rounded,
        color: _blue,
        selected: true),
    _PayMethod(
        name: 'GoPay',
        sub: '082345678901',
        type: 'ewallet',
        icon: Icons.account_balance_wallet_outlined,
        color: _emerald),
    _PayMethod(
        name: 'Transfer Bank BRI',
        sub: '1234567890',
        type: 'bank',
        icon: Icons.account_balance_rounded,
        color: _gold),
    _PayMethod(
        name: 'OVO',
        sub: '081234567890',
        type: 'ewallet',
        icon: Icons.payment_rounded,
        color: _purple),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgDeep,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_bgMid, _bgDeep, Color(0xFF011412)],
            stops: [0.0, 0.45, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              buildTopBar(context, 'Metode Pembayaran'),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildWalletCard(),
                      buildSectionLabel('Metode Tersimpan'),
                      ..._methods.map((m) => _buildMethodTile(m)),
                      _buildAddButton(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWalletCard() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _cb, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.account_balance_wallet_outlined,
                color: _emerald, size: 18),
            const SizedBox(width: 8),
            Text('Saldo Dompet',
                style: GoogleFonts.poppins(fontSize: 12, color: _td)),
          ]),
          const SizedBox(height: 8),
          Text(
            'Rp1.250.000',
            style: GoogleFonts.poppins(
                fontSize: 28, fontWeight: FontWeight.w800, color: _gold),
          ),
          const SizedBox(height: 16),
          Row(children: [
            _walletAction(Icons.add_rounded, 'Top Up', _emerald),
            const SizedBox(width: 10),
            _walletAction(Icons.arrow_upward_rounded, 'Tarik', _gold),
            const SizedBox(width: 10),
            _walletAction(Icons.history_rounded, 'Riwayat', _blue),
          ]),
        ],
      ),
    );
  }

  Widget _walletAction(IconData icon, String label, Color color) {
    return Expanded(
      child: GestureDetector(
        onTap: () {},
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withValues(alpha: 0.25), width: 1),
          ),
          child: Column(children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(height: 4),
            Text(label,
                style: GoogleFonts.poppins(
                    fontSize: 11, fontWeight: FontWeight.w600, color: color)),
          ]),
        ),
      ),
    );
  }

  Widget _buildMethodTile(_PayMethod m) {
    return GestureDetector(
      onTap: () => setState(() {
        for (var x in _methods) x.selected = false;
        m.selected = true;
      }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
              color: m.selected ? _emerald.withValues(alpha: 0.5) : _cb,
              width: m.selected ? 1.5 : 1),
        ),
        child: Row(children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: m.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(m.icon, color: m.color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(m.name,
                    style: GoogleFonts.poppins(
                        fontSize: 14, fontWeight: FontWeight.w700, color: _tp)),
                Text(m.sub,
                    style: GoogleFonts.poppins(fontSize: 11, color: _td)),
              ],
            ),
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: m.selected ? _emerald : _td, width: 2),
              color: m.selected
                  ? _emerald.withValues(alpha: 0.15)
                  : Colors.transparent,
            ),
            child: m.selected
                ? const Icon(Icons.check_rounded, size: 13, color: _emerald)
                : null,
          ),
        ]),
      ),
    );
  }

  Widget _buildAddButton() {
    return GestureDetector(
      onTap: () {},
      child: Container(
        margin: const EdgeInsets.only(top: 6),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
              color: _emerald.withValues(alpha: 0.35),
              width: 1.5,
              style: BorderStyle.solid),
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.add_rounded, color: _emerald, size: 20),
          const SizedBox(width: 8),
          Text('Tambah Metode Pembayaran',
              style: GoogleFonts.poppins(
                  fontSize: 13, fontWeight: FontWeight.w700, color: _emerald)),
        ]),
      ),
    );
  }
}
