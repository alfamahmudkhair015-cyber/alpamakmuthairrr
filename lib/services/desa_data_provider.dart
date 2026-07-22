import 'dart:async';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/constants.dart';

class DesaDataProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _desaSubscription;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _promoSubscription;

  static const List<Map<String, dynamic>> _defaultDesas = [
    {
      'id': '8',
      'name': 'Desa Adat Sade',
      'location': 'Rembitan',
      'price': 100000,
      'rating': 4.7,
      'image': 'assets/images/Wisata Budaya/Desa Adat Sade.jpg',
      'category': 'Budaya',
      'description':
          'Desa tradisional dengan rumah adat dan kerajinan tenun khas Lombok.',
      'badge': 'Featured',
      'status': 'Aktif',
      'visitors': '892',
    },
    {
      'id': '4',
      'name': 'Gunung Rinjani',
      'location': 'Lombok Utara',
      'price': 150000,
      'rating': 4.9,
      'image': 'assets/images/Gunung/Gunung Rinjani.jpg',
      'category': 'Gunung',
      'description':
          'Pendakian legendaris dengan panorama gunung dan danau yang memukau.',
      'badge': 'Popular',
      'status': 'Aktif',
      'visitors': '2.520',
    },
    {
      'id': '1',
      'name': 'Pantai Kuta Mandalika',
      'location': 'Lombok Tengah',
      'price': 75000,
      'rating': 4.8,
      'image': 'assets/images/Pantai/Pantai Kuta Mandalika.jpg',
      'category': 'Pantai',
      'description':
          'Pantai pasir putih dengan ombak tenang dan pemandangan sunset cantik.',
      'badge': 'Popular',
      'status': 'Aktif',
      'visitors': '3.100',
    },
  ];

  static const List<Map<String, dynamic>> _defaultPromos = [
    {
      'id': 'promo_1',
      'title': 'Diskon 20% Paket Desa Adat',
      'details':
          'Nikmati pengalaman budaya dengan harga istimewa di Desa Adat Sade.',
      'validUntil': '31 Des 2026',
    },
  ];

  List<Map<String, dynamic>> _desas = List<Map<String, dynamic>>.from(
    _defaultDesas,
  );
  List<Map<String, dynamic>> _promos = List<Map<String, dynamic>>.from(
    _defaultPromos,
  );

  DesaDataProvider() {
    _listenToFirestore();
    _seedDefaultsIfNeeded();
  }

  List<Map<String, dynamic>> get desas => List.unmodifiable(_desas);
  List<Map<String, dynamic>> get promos => List.unmodifiable(_promos);

  List<Map<String, dynamic>> get heroItems =>
      _desas.where((desa) => desa['badge'] != null).take(3).toList();

  List<Map<String, dynamic>> get popularItems => List.unmodifiable(_desas);

  List<Map<String, dynamic>> get recommendations => _desas.take(5).toList();

  void _listenToFirestore() {
    _desaSubscription = _firestore
        .collection(collectionDesa)
        .snapshots()
        .listen((snapshot) {
      if (snapshot.docs.isEmpty) {
        _desas = [];
        notifyListeners();
        return;
      }
      _desas = snapshot.docs.map((doc) {
        final data = doc.data();
        return _normalizeDesa({
          ...data,
          'id': data['id'] ?? doc.id,
        });
      }).toList();
      notifyListeners();
    }, onError: (_) {
      // Keep bundled fallback data visible if Firestore is unavailable.
    });

    _promoSubscription = _firestore
        .collection('promos')
        .snapshots()
        .listen((snapshot) {
      if (snapshot.docs.isEmpty) {
        _promos = [];
        notifyListeners();
        return;
      }
      _promos = snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          ...data,
          'id': data['id'] ?? doc.id,
        };
      }).toList();
      notifyListeners();
    }, onError: (_) {});
  }

  Future<void> _seedDefaultsIfNeeded() async {
    try {
      final existing =
          await _firestore.collection(collectionDesa).limit(1).get();
      if (existing.docs.isEmpty) {
        final batch = _firestore.batch();
        for (final desa in _defaultDesas) {
          final doc = _firestore.collection(collectionDesa).doc(
                desa['id'].toString(),
              );
          batch.set(doc, {
            ...desa,
            'createdAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
        }
        await batch.commit();
      }

      final existingPromo = await _firestore.collection('promos').limit(1).get();
      if (existingPromo.docs.isEmpty) {
        final batch = _firestore.batch();
        for (final promo in _defaultPromos) {
          final doc = _firestore.collection('promos').doc(
                promo['id'].toString(),
              );
          batch.set(doc, {
            ...promo,
            'createdAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
        }
        await batch.commit();
      }
    } catch (_) {
      // Firestore rules/offline failures should not blank the UI.
    }
  }

  Map<String, dynamic> _normalizeDesa(Map<String, dynamic> desa) {
    final image =
        (desa['image'] ?? desa['image_url'] ?? desa['gambar'] ?? '').toString();
    return {
      'id': (desa['id'] ?? '').toString(),
      'name': (desa['name'] ?? desa['nama'] ?? 'Wisata Lombok').toString(),
      'location':
          (desa['location'] ?? desa['lokasi'] ?? 'Lombok, Indonesia')
              .toString(),
      'price': _normalizePrice(desa['price'] ?? desa['harga_tiket']),
      'rating': _normalizeRating(desa['rating']),
      'image': image,
      'image_url': image,
      'category': (desa['category'] ?? desa['kategori'] ?? 'Lainnya')
          .toString(),
      'description': (desa['description'] ??
              desa['deskripsi'] ??
              'Desa wisata dengan pengalaman menarik.')
          .toString(),
      'badge': desa['badge']?.toString(),
      'status': (desa['status'] ?? 'Aktif').toString(),
      'visitors': (desa['visitors'] ?? '0').toString(),
      'distance': (desa['distance'] ?? '-').toString(),
      'reviews': (desa['reviews'] ?? '0').toString(),
    };
  }

  int _normalizePrice(dynamic raw) {
    if (raw is num) return raw.toInt();
    return int.tryParse(raw?.toString().replaceAll(RegExp(r'[^0-9]'), '') ??
            '') ??
        0;
  }

  double _normalizeRating(dynamic raw) {
    if (raw is num) return raw.toDouble();
    return double.tryParse(raw?.toString() ?? '') ?? 4.5;
  }

  Future<void> addDesa(Map<String, dynamic> desa) async {
    final id = (desa['id'] ?? DateTime.now().millisecondsSinceEpoch).toString();
    final data = _normalizeDesa({
      ...desa,
      'id': id,
    });

    _desas.insert(0, data);
    notifyListeners();

    await _firestore.collection(collectionDesa).doc(id).set({
      ...data,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> deleteDesa(String id) async {
    _desas.removeWhere((desa) => desa['id'].toString() == id);
    notifyListeners();
    await _firestore.collection(collectionDesa).doc(id).delete();
  }

  Future<void> addPromo(Map<String, dynamic> promo) async {
    final id =
        (promo['id'] ?? DateTime.now().millisecondsSinceEpoch).toString();
    final data = {
      ...promo,
      'id': id,
    };

    _promos.insert(0, data);
    notifyListeners();
    await _firestore.collection('promos').doc(id).set({
      ...data,
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  void dispose() {
    _desaSubscription?.cancel();
    _promoSubscription?.cancel();
    super.dispose();
  }
}
