# 🎠 Animated Carousel Slider Documentation

## Overview

`AnimatedCarouselSlider` adalah komponen UI modern premium untuk menampilkan koleksi item secara horizontal dengan animasi smooth, auto-play, dan swipe manual. Dirancang untuk aplikasi travel premium setara Airbnb, Traveloka, dan Booking.com.

## 📦 Komponen Utama

### 1. **CarouselItem** Model

Model data untuk setiap item dalam carousel.

```dart
CarouselItem(
  id: '1',
  title: 'Pantai Kuta Mandalika',
  location: 'Lombok',
  country: 'Indonesia',
  imageUrl: 'assets/images/Pantai/Pantai Kuta Mandalika.jpg',
  rating: 4.9,
  reviews: 328,
  price: '35.000',
  currency: 'Rp',
  isFavorite: false,
  category: 'Pantai',
  description: 'Pantai terindah dengan pasir putih bersih.',
)
```

**Properties:**

- `id`: Unique identifier
- `title`: Nama destinasi/item
- `location`: Lokasi (kota/area)
- `country`: Negara
- `imageUrl`: Path gambar asset
- `rating`: Rating bintang (0-5)
- `reviews`: Jumlah review
- `price`: Harga dalam string format
- `currency`: Mata uang (Rp, $, dll)
- `isFavorite`: Status favorit
- `category`: Kategori item
- `description`: Deskripsi item

### 2. **AnimatedCarouselSlider** Widget

#### Constructor Parameters:

```dart
AnimatedCarouselSlider(
  items: <CarouselItem>[],           // Required: Daftar item
  autoPlayDuration: Duration(seconds: 4),  // Auto-play interval
  transitionDuration: Duration(milliseconds: 800), // Slide animation duration
  onItemTap: () {},                  // Callback saat item di-tap
  onIndexChanged: (int index) {},    // Callback saat index berubah
  enableAutoPlay: true,              // Enable/disable auto-play
  enableSwipe: true,                 // Enable/disable manual swipe
  itemHeight: 280,                   // Tinggi card
  borderRadius: 30,                  // Radius corner
  showIndicators: true,              // Tampilkan dots indicator
  showLabel: true,                   // Tampilkan label/kategori
)
```

#### Properties Detail:

| Property             | Type               | Default | Deskripsi                         |
| -------------------- | ------------------ | ------- | --------------------------------- |
| `items`              | List<CarouselItem> | -       | Items yang ditampilkan (required) |
| `autoPlayDuration`   | Duration           | 4s      | Durasi auto-play                  |
| `transitionDuration` | Duration           | 800ms   | Durasi animasi slide              |
| `onItemTap`          | VoidCallback?      | null    | Callback saat item di-tap         |
| `onIndexChanged`     | ValueChanged<int>? | null    | Callback saat index berubah       |
| `enableAutoPlay`     | bool               | true    | Aktifkan auto-play otomatis       |
| `enableSwipe`        | bool               | true    | Aktifkan swipe manual             |
| `itemHeight`         | double             | 280     | Tinggi card                       |
| `borderRadius`       | double             | 30      | Radius corner (px)                |
| `showIndicators`     | bool               | true    | Tampilkan dot indicators          |
| `showLabel`          | bool               | true    | Tampilkan kategori badge          |

## 🎨 Fitur Visual

### Card Design

- **Background**: Gambar dengan gradient overlay
- **Title**: Bold text 18px
- **Location**: Location + Country
- **Rating**: Star + rating count
- **Price**: Dengan badge background semi-transparan
- **Category Badge**: Atas (optional)
- **Favorite Button**: Top-right dengan circular background
- **Explore Button**: Bottom-right (hanya muncul pada active card)

### Animasi

- **Scale Animation**: Active card lebih besar (15% larger)
- **Opacity Animation**: Card inactive lebih transparan
- **Explore Button**: Elastic scale animation saat active
- **Auto-play**: Smooth cubic bezier transition
- **Swipe**: Bouncing physics untuk natural feel

### Indicators

- **Style**: Modern rounded dots
- **Active**: Gradient cyan, lebih panjang
- **Inactive**: Semi-transparent cyan
- **Interaktif**: Tap dot untuk navigate

## 💻 Contoh Penggunaan

### Basic Usage

```dart
import 'package:desa_wisata/widgets/animated_carousel_slider.dart';
import 'package:desa_wisata/models/carousel_item.dart';

class MyScreen extends StatefulWidget {
  @override
  State<MyScreen> createState() => _MyScreenState();
}

class _MyScreenState extends State<MyScreen> {
  late List<CarouselItem> carouselItems;

  @override
  void initState() {
    super.initState();
    carouselItems = [
      CarouselItem(
        id: '1',
        title: 'Amazing Beach',
        location: 'Bali',
        country: 'Indonesia',
        imageUrl: 'assets/images/beach.jpg',
        rating: 4.9,
        reviews: 328,
        price: '35.000',
        isFavorite: false,
        category: 'Pantai',
      ),
      // Add more items...
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedCarouselSlider(
        items: carouselItems,
        showIndicators: true,
      ),
    );
  }
}
```

### Advanced Usage dengan Callbacks

```dart
AnimatedCarouselSlider(
  items: carouselItems,
  autoPlayDuration: const Duration(seconds: 5),
  transitionDuration: const Duration(milliseconds: 1000),
  enableAutoPlay: true,
  enableSwipe: true,
  itemHeight: 300,
  borderRadius: 32,
  showIndicators: true,
  onIndexChanged: (index) {
    print('Current carousel index: $index');
    // Handle index change - update analytics, etc
  },
  onItemTap: () {
    // Handle carousel item tap
    // Navigate to detail screen, etc
  },
)
```

### Dengan Promo Items

```dart
List<CarouselItem> promoItems = [
  CarouselItem(
    id: 'p1',
    title: 'Sunset Romance Package',
    location: 'Senggigi Beach',
    country: 'Lombok',
    imageUrl: 'assets/images/promo1.jpg',
    rating: 4.9,
    reviews: 156,
    price: '299.000',
    category: 'Promo',
    description: 'Romantic dinner by the beach',
  ),
  // More promo items...
];

AnimatedCarouselSlider(
  items: promoItems,
  autoPlayDuration: const Duration(seconds: 5),
)
```

## 🎯 Use Cases

### 1. **Home Screen - Featured Destinations**

```dart
AnimatedCarouselSlider(
  items: _carouselItems,
  autoPlayDuration: const Duration(seconds: 4),
  itemHeight: 280,
  showIndicators: true,
)
```

### 2. **Explore Screen - Popular Packages**

```dart
AnimatedCarouselSlider(
  items: _packageItems,
  enableAutoPlay: false,  // Manual swipe only
  itemHeight: 260,
)
```

### 3. **Detail Screen - Related Items**

```dart
AnimatedCarouselSlider(
  items: _relatedItems,
  autoPlayDuration: const Duration(seconds: 6),
  itemHeight: 240,
)
```

### 4. **Promo Screen - Special Offers**

```dart
AnimatedCarouselSlider(
  items: _promoItems,
  autoPlayDuration: const Duration(seconds: 5),
  borderRadius: 28,
)
```

## 🎨 Styling & Customization

### Mengubah Warna

Carousel menggunakan `AppColors` dari `lib/utils/colors.dart`. Untuk mengubah warna, edit di AppColors atau override di theme.

### Mengubah Ukuran

```dart
AnimatedCarouselSlider(
  itemHeight: 300,        // Tinggi card
  borderRadius: 32,       // Radius corner
)
```

### Mengubah Durasi Animasi

```dart
AnimatedCarouselSlider(
  autoPlayDuration: const Duration(seconds: 6),
  transitionDuration: const Duration(milliseconds: 600),
)
```

## ⚡ Performance Tips

1. **Lazy Loading Images**: Gunakan `cached_network_image` untuk network images
2. **Asset Images**: Pastikan assets sudah dioptimasi
3. **AutoPlay**: Disable jika tidak diperlukan
4. **ViewportFraction**: Default 0.85 untuk optimal visual
5. **Physics**: BouncingScrollPhysics untuk natural feel

## 🔧 Troubleshooting

### Carousel tidak auto-play

```dart
enableAutoPlay: true,  // Pastikan enabled
autoPlayDuration: const Duration(seconds: 4),
```

### Indicators tidak muncul

```dart
showIndicators: true,  // Pastikan enabled
```

### Swipe tidak berfungsi

```dart
enableSwipe: true,  // Pastikan enabled
// Pastikan tidak ada conflict dengan parent scroll
```

### Gambar tidak load

- Periksa path gambar di `pubspec.yaml` assets
- Pastikan format gambar sesuai
- Gunakan `Image.asset()` untuk local assets

## 📊 Data Structure Example

```dart
final List<CarouselItem> destinationCarousel = [
  CarouselItem(
    id: '1',
    title: 'Pantai Kuta Mandalika',
    location: 'Lombok',
    country: 'Indonesia',
    imageUrl: 'assets/images/Pantai/Pantai Kuta Mandalika.jpg',
    rating: 4.9,
    reviews: 328,
    price: '35.000',
    currency: 'Rp',
    isFavorite: false,
    category: 'Pantai',
    description: 'Pantai terindah dengan pasir putih bersih.',
  ),
  CarouselItem(
    id: '2',
    title: 'Bukit Merese',
    location: 'Lombok',
    country: 'Indonesia',
    imageUrl: 'assets/images/Bukit & Spot/Bukit Merese.jpg',
    rating: 4.8,
    reviews: 256,
    price: '40.000',
    currency: 'Rp',
    isFavorite: false,
    category: 'Bukit',
    description: 'Pemandangan sunset yang menakjubkan.',
  ),
];
```

## 🎯 Integration Checklist

- [x] Import komponen ke screen
- [x] Siapkan CarouselItem list
- [x] Tambahkan AnimatedCarouselSlider widget
- [x] Configure autoPlay duration
- [x] Setup onIndexChanged callback (optional)
- [x] Test swipe gestures
- [x] Verifikasi indicator dots
- [x] Test pada berbagai screen sizes

## 📱 Responsive Behavior

Carousel otomatis responsive dengan:

- ViewportFraction 0.85 (card width 85% screen)
- Padding dan spacing yang adaptive
- Font size yang scalable
- Shadow yang appropriate untuk semua ukuran

## 🚀 Next Steps

1. Integrasi ke screen lain yang membutuhkan carousel
2. Tambahkan network image support jika diperlukan
3. Implementasi favorite toggle functionality
4. Tambahkan analytics tracking
5. Optimize untuk performa pada list panjang

---

**Created**: May 8, 2026  
**Version**: 1.0  
**Status**: Production Ready
