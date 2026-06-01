# 🎬 Animasi Keren untuk DesaGo - Dokumentasi Lengkap

Sistem animasi komprehensif telah ditambahkan ke aplikasi DesaGo. Berikut adalah panduan lengkap untuk menggunakan semua fitur animasi yang telah diimplementasikan.

## 📦 Paket Animasi yang Ditambahkan

```yaml
dependencies:
  lottie: ^3.0.0  # Untuk animasi advanced
  shimmer: ^3.0.0 # Sudah tersedia
  animated_text_kit: ^4.2.2 # Sudah tersedia
```

## 🎨 Animasi Dasar yang Tersedia

### 1. **FadeInAnimation**
Animasi opacity untuk fade-in smooth.

```dart
FadeInAnimation(
  duration: const Duration(milliseconds: 800),
  child: Text('Teks yang fade in'),
)
```

**Gunakan untuk:**
- Text elements
- Icons yang subtle
- Background overlays

**Best Duration:** 600-1000ms

---

### 2. **SlideInAnimation**
Animasi sliding dari posisi awal ke akhir.

```dart
// Dari kiri
SlideInAnimation(
  begin: const Offset(-1, 0),
  duration: const Duration(milliseconds: 800),
  child: Container(child: Text('Slide dari kiri')),
)

// Dari atas
SlideInAnimation(
  begin: const Offset(0, -0.5),
  duration: const Duration(milliseconds: 700),
  child: Container(child: Text('Slide dari atas')),
)

// Dari bawah
SlideInAnimation(
  begin: const Offset(0, 0.5),
  duration: const Duration(milliseconds: 800),
  child: Container(child: Text('Slide dari bawah')),
)
```

**Gunakan untuk:**
- Headers & titles
- Form fields
- Buttons
- Cards

**Best Duration:** 700-900ms

---

### 3. **ScaleInAnimation**
Animasi zoom/scale dengan elastic effect.

```dart
ScaleInAnimation(
  begin: 0.0,
  duration: const Duration(milliseconds: 600),
  child: Image.asset('logo.png'),
)
```

**Gunakan untuk:**
- Logos
- Badges
- Icons penting
- Cards

**Best Duration:** 500-700ms  
**Curve:** Curves.elasticOut (bouncy)

---

### 4. **BounceInAnimation**
Animasi bounce/elastis yang energik.

```dart
BounceInAnimation(
  duration: const Duration(milliseconds: 1000),
  child: AlertDialog(
    title: Text('Alert!'),
  ),
)
```

**Gunakan untuk:**
- Alert dialogs
- Important notifications
- Celebrations/success screens

**Best Duration:** 800-1200ms

---

### 5. **RotateInAnimation**
Animasi rotasi dengan entrance effect.

```dart
RotateInAnimation(
  rotations: 1.0, // Full spin
  duration: const Duration(milliseconds: 800),
  child: Icon(Icons.refresh, size: 48),
)
```

**Gunakan untuk:**
- Loading indicators
- Decorative elements
- Spinning actions

**Best Duration:** 600-1000ms

---

### 6. **PulseAnimation**
Animasi pulsing yang berulang.

```dart
PulseAnimation(
  duration: const Duration(milliseconds: 1500),
  minOpacity: 0.6,
  child: Container(
    color: Colors.greenAccent,
    child: Text('Status aktif'),
  ),
)
```

**Gunakan untuk:**
- Active status indicators
- "Now playing" badges
- Attention grabbers

**Best Duration:** 1000-2000ms  
**minOpacity:** 0.4-0.7

---

### 7. **StaggeredAnimation**
Animasi sequential untuk multiple items.

```dart
StaggeredAnimation(
  itemDelay: const Duration(milliseconds: 100),
  duration: const Duration(milliseconds: 600),
  children: [
    ListTile(title: Text('Item 1')),
    ListTile(title: Text('Item 2')),
    ListTile(title: Text('Item 3')),
  ],
)
```

**Gunakan untuk:**
- List items
- Grid items
- Multiple form fields
- Menu items

**Best itemDelay:** 80-150ms

---

### 8. **ShimmerLoadingWidget**
Placeholder dengan shimmer effect saat loading.

```dart
ShimmerLoadingWidget(
  width: double.infinity,
  height: 100,
  borderRadius: BorderRadius.circular(12),
)
```

**Gunakan untuk:**
- Skeleton screens
- Loading states
- Placeholder cards

**Best Practice:** Replace dengan data saat loading selesai

---

## 🎯 Komponen Animasi Siap Pakai

### AnimatedCardWidget
Card dengan hover & scale effects.

```dart
AnimatedCardWidget(
  onTap: () => Navigator.push(...),
  child: Container(
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(16)),
    child: Column(
      children: [
        Image.network('image.jpg'),
        Text('Pantai Senggigi'),
        Text('Rp 150.000'),
      ],
    ),
  ),
)
```

### AnimatedButton
Button dengan scale & loading effects.

```dart
AnimatedButton(
  label: 'Pesan Sekarang',
  onPressed: () => _booking(),
  backgroundColor: const Color(0xFF95D93B),
  isLoading: false,
)
```

### AnimatedBadge
Badge dengan entrance animation.

```dart
AnimatedBadge(
  label: 'Available',
  backgroundColor: const Color(0xFF95D93B),
)
```

### ShimmerCardLoader
Pre-built shimmer loader untuk cards.

```dart
ShimmerCardLoader(
  width: double.infinity,
  height: 200,
  borderRadius: BorderRadius.circular(16),
)
```

---

## 📱 Animasi di Setiap Screen

### **Login Screen** ✅
- Logo: ScaleInAnimation (600ms)
- Title: SlideInAnimation dari atas (700-800ms)
- Form Fields: SlideInAnimation dari kiri (800-900ms)
- Button: ScaleInAnimation (700ms)
- Social Buttons: SlideInAnimation dari bawah (1000ms)

**Implementasi sudah ditambahkan!**

### **Splash Screen** ✅
- Logo: ScaleInAnimation dengan glow effect
- Background: Subtle scale pulse (10 detik)
- Floating Particles: Custom painter animation
- Loading Bar: LinearGradient animation (2800ms)
- Text: Fade + Slide combination

**Sudah tersedia di kode existing!**

### **Home Screen** (Perlu update)
Rekomendasi:
```dart
// Header dengan fade-in
FadeInAnimation(
  child: Container(child: Text('Halo, User!')),
)

// Cards dengan staggered
StaggeredAnimation(
  children: desaList.map((desa) => 
    AnimatedCardWidget(child: desaCard(desa))
  ).toList(),
)

// Loading state
ShimmerCardLoader(...)
```

### **Detail Screen** (Perlu update)
Rekomendasi:
```dart
// Header image fade-in
FadeInAnimation(child: Image(...))

// Title slide down
SlideInAnimation(
  begin: const Offset(0, 0.5),
  child: Text('Detail Title'),
)

// Description fade
FadeInAnimation(child: Text('Description'))

// Booking button scale
ScaleInAnimation(child: AnimatedButton(...))
```

---

## 🚀 Panduan Implementasi Cepat

### Step 1: Import di File Screen
```dart
import 'package:desa_wisata/utils/animations.dart';
import 'package:desa_wisata/utils/animated_components.dart';
```

### Step 2: Wrap Widget dengan Animasi
```dart
// Sebelum
Text('Halo')

// Sesudah
FadeInAnimation(
  child: Text('Halo'),
)
```

### Step 3: Test di Device
```bash
flutter pub get
flutter run
```

---

## ⚙️ Konfigurasi Rekomendasi

### Durasi Animasi
- **Subtle animations:** 600-800ms
- **Standart animations:** 800-1000ms  
- **Entrance animations:** 700-900ms
- **Loading animations:** 1500-2800ms

### Curve (Easing)
- **Entrance:** Curves.easeOut
- **Exit:** Curves.easeIn
- **Bouncy:** Curves.elasticOut (logo, badges)
- **Smooth:** Curves.easeInOut (loading, pulse)

### Stagger Delay
- **List items:** 80-120ms
- **Form fields:** 100-150ms
- **Cards:** 100-200ms

---

## 💡 Best Practices

✅ **DO:**
- Gunakan animasi untuk UX improvement
- Keep durasi konsisten antar screens
- Combine fade + slide untuk smooth transitions
- Use staggered untuk multiple items
- Test di device nyata (bukan simulator)

❌ **DON'T:**
- Jangan overlap terlalu banyak animations
- Jangan gunakan durasi >2000ms (terasa lambat)
- Jangan animate semua elements (overwhelming)
- Jangan skip animation di loading state
- Jangan gunakan animasi yang distraction

---

## 📁 File Structure Animasi

```
lib/
├── utils/
│   ├── animations.dart ..................... Basic animation widgets
│   ├── animated_components.dart ............ Reusable components
│   └── animation_examples.dart ............. Usage examples
├── models/
│   └── screens/
│       ├── login_screen.dart ✅ ........... Updated dengan animasi
│       ├── splash_screen.dart ✅ ......... Sudah ada animasi
│       ├── user/
│       │   ├── user_home_screen.dart ...... Perlu update
│       │   ├── desa_detail_screen.dart ... Perlu update
│       │   └── booking_screen.dart ....... Perlu update
│       └── admin/
│           └── admin_home_screen.dart .... Perlu update
```

---

## 🎬 Contoh Real-World: Booking Card

```dart
// Staggered cards dengan hover effects
StaggeredAnimation(
  itemDelay: const Duration(milliseconds: 120),
  children: bookings.map((booking) {
    return AnimatedCardWidget(
      onTap: () => Navigator.push(...),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(colors: [...]),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              SlideInAnimation(
                child: Text(booking.name),
              ),
              const SizedBox(height: 12),
              FadeInAnimation(
                child: Text(booking.location),
              ),
              const SizedBox(height: 16),
              AnimatedButton(
                label: 'Lihat Detail',
                onPressed: () => _viewDetails(booking),
              ),
            ],
          ),
        ),
      ),
    );
  }).toList(),
)
```

---

## 🔧 Troubleshooting

**Animasi tidak berjalan?**
- Pastikan import sudah benar
- Check duration tidak terlalu panjang
- Verify widget build di StatefulWidget
- Cek console untuk errors

**Animasi terputus?**
- Dispose AnimationController dengan benar
- Jangan override build saat animation berlangsung
- Pastikan parent widget tidak rebuild

**Performance issue?**
- Kurangi jumlah animasi yang bersamaan
- Gunakan RepaintBoundary untuk complex widgets
- Profile dengan DevTools: `flutter run --profile`

---

## 📚 Next Steps

1. **Update Home Screen** dengan animasi cards
2. **Update Detail Screen** dengan entrance animations
3. **Add Lottie animations** untuk loading states
4. **Test di berbagai devices** untuk performance
5. **Optimize** based on device capabilities

---

## 📞 Pertanyaan?

Refer ke files:
- `lib/utils/animations.dart` - Implementation
- `lib/utils/animated_components.dart` - Components
- `lib/utils/animation_examples.dart` - Examples
- `lib/models/screens/login_screen.dart` - Real usage

Selamat mengembangkan aplikasi dengan animasi yang keren! 🎉
