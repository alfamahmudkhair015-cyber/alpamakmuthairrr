import 'package:flutter/material.dart';
import 'package:desa_wisata/utils/animations.dart';
import 'package:desa_wisata/utils/animated_components.dart';

/// Animation Examples & Usage Guide for Desa Wisata App
///
/// This file shows how to use all the animation components across the app.

// ──────────────────────────────────────────────────────────────
// 1. BASIC ANIMATIONS - Use these for simple transitions
// ──────────────────────────────────────────────────────────────

class BasicAnimationExample extends StatelessWidget {
  const BasicAnimationExample({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          /// Fade In Animation
          FadeInAnimation(
            duration: const Duration(milliseconds: 800),
            child: Container(
              height: 100,
              color: Colors.blue,
              child: const Center(child: Text('Fade In')),
            ),
          ),
          const SizedBox(height: 16),

          /// Slide In Animation
          SlideInAnimation(
            begin: const Offset(-1, 0), // dari kiri
            duration: const Duration(milliseconds: 800),
            child: Container(
              height: 100,
              color: Colors.green,
              child: const Center(child: Text('Slide In')),
            ),
          ),
          const SizedBox(height: 16),

          /// Scale In Animation
          ScaleInAnimation(
            begin: 0.0,
            duration: const Duration(milliseconds: 600),
            child: Container(
              height: 100,
              color: Colors.orange,
              child: const Center(child: Text('Scale In')),
            ),
          ),
          const SizedBox(height: 16),

          /// Bounce In Animation
          BounceInAnimation(
            duration: const Duration(milliseconds: 1000),
            child: Container(
              height: 100,
              color: Colors.purple,
              child: const Center(child: Text('Bounce In')),
            ),
          ),
          const SizedBox(height: 16),

          /// Rotate In Animation
          RotateInAnimation(
            rotations: 1.0,
            duration: const Duration(milliseconds: 800),
            child: Container(
              height: 100,
              color: Colors.red,
              child: const Center(child: Text('Rotate In')),
            ),
          ),
          const SizedBox(height: 16),

          /// Pulse Animation (repeating)
          PulseAnimation(
            duration: const Duration(milliseconds: 1500),
            minOpacity: 0.6,
            child: Container(
              height: 100,
              color: Colors.cyan,
              child: const Center(child: Text('Pulse Effect')),
            ),
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────
// 2. STAGGERED ANIMATIONS - Use for lists & multiple items
// ──────────────────────────────────────────────────────────────

class StaggeredAnimationExample extends StatelessWidget {
  const StaggeredAnimationExample({super.key});

  @override
  Widget build(BuildContext context) {
    final items = [
      'Item 1',
      'Item 2',
      'Item 3',
      'Item 4',
    ];

    return StaggeredAnimation(
      itemDelay: const Duration(milliseconds: 100),
      duration: const Duration(milliseconds: 600),
      children: items
          .map((item) => ListTile(title: Text(item)))
          .toList(),
    );
  }
}

// ──────────────────────────────────────────────────────────────
// 3. ANIMATED CARDS - Use for desa listings & details
// ──────────────────────────────────────────────────────────────

class AnimatedCardExample extends StatelessWidget {
  const AnimatedCardExample({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedCardWidget(
      onTap: () => print('Card tapped!'),
      child: Container(
        height: 200,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(
            colors: [Color(0xFF95D93B), Color(0xFFFFB629)],
          ),
        ),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.location_on, size: 48, color: Colors.white),
              SizedBox(height: 12),
              Text(
                'Desa Wisata',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────
// 4. SHIMMER LOADING - Use while fetching data
// ──────────────────────────────────────────────────────────────

class ShimmerLoadingExample extends StatelessWidget {
  const ShimmerLoadingExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        /// Shimmer untuk list item
        Padding(
          padding: const EdgeInsets.all(16),
          child: ShimmerCardLoader(
            width: double.infinity,
            height: 100,
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        /// Multiple shimmer cards
        ListView.builder(
          shrinkWrap: true,
          itemCount: 3,
          itemBuilder: (_, index) => Padding(
            padding: const EdgeInsets.all(8),
            child: ShimmerCardLoader(
              width: double.infinity,
              height: 80,
            ),
          ),
        ),
      ],
    );
  }
}

// ──────────────────────────────────────────────────────────────
// 5. ANIMATED BUTTONS - Use for CTAs & actions
// ──────────────────────────────────────────────────────────────

class AnimatedButtonExample extends StatelessWidget {
  const AnimatedButtonExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AnimatedButton(
          label: 'Pesan Sekarang',
          onPressed: () => print('Booking tapped!'),
          backgroundColor: const Color(0xFF95D93B),
          height: 56,
        ),
        const SizedBox(height: 16),
        AnimatedButton(
          label: 'Lihat Detail',
          onPressed: () => print('Detail tapped!'),
          backgroundColor: const Color(0xFFFFB629),
        ),
      ],
    );
  }
}

// ──────────────────────────────────────────────────────────────
// 6. REAL-WORLD EXAMPLE: Booking Card with Animations
// ──────────────────────────────────────────────────────────────

class BookingCardExample extends StatelessWidget {
  const BookingCardExample({super.key});

  @override
  Widget build(BuildContext context) {
    return StaggeredAnimation(
      itemDelay: const Duration(milliseconds: 150),
      duration: const Duration(milliseconds: 700),
      children: [
        AnimatedCardWidget(
          onTap: () => print('Booking card tapped!'),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: const Color(0xFF0B3B35),
              border: Border.all(
                color: const Color(0xFF5ED39A).withOpacity(0.3),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pantai Senggigi',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Lombok, Indonesia',
                              style: TextStyle(
                                color: Color(0xFF8FA7A0),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      AnimatedBadge(
                        label: 'Available',
                        backgroundColor: const Color(0xFF95D93B),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Harga',
                            style: TextStyle(
                              color: Color(0xFF8FA7A0),
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            'Rp 150.000',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFFFB629),
                            ),
                          ),
                        ],
                      ),
                      AnimatedButton(
                        label: 'Pesan',
                        onPressed: () {},
                        backgroundColor: const Color(0xFF95D93B),
                        width: 100,
                        height: 44,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        // More cards...
      ],
    );
  }
}

// ──────────────────────────────────────────────────────────────
// TIPS FOR USING ANIMATIONS
// ──────────────────────────────────────────────────────────────

/*
1. FadeInAnimation
   - Duration: 600-1000ms
   - Use untuk: Text, icons, subtle elements
   - Curve: Curves.easeIn (default)

2. SlideInAnimation
   - Duration: 700-900ms
   - Use untuk: Headers, cards, form elements
   - Directions: Offset(-1, 0) [left], (0, -1) [top], (1, 0) [right]

3. ScaleInAnimation
   - Duration: 500-700ms
   - Use untuk: Logos, badges, important elements
   - Curve: Curves.elasticOut (bouncy)

4. BounceInAnimation
   - Duration: 800-1200ms
   - Use untuk: Alerts, important notifications
   - Curve: Curves.elasticOut

5. RotateInAnimation
   - Duration: 600-1000ms
   - Use untuk: Loading indicators, decorations
   - Rotations: 1.0 (full spin), 0.5 (half)

6. StaggeredAnimation
   - itemDelay: 80-150ms
   - Use untuk: Lists, grid items, multiple elements
   - Creates sequential entrance effect

7. PulseAnimation
   - Duration: 1000-2000ms
   - Use untuk: Active status, attention-grabbers
   - minOpacity: 0.4-0.7

8. ShimmerLoadingWidget
   - Use saat loading data dari API
   - Width & height sesuai container yang akan diisi

BEST PRACTICES:
- Keep durations konsisten (600-1000ms)
- Jangan overlap terlalu banyak animations
- Use staggered untuk list items (80-150ms delay)
- Apply shimmer saat loading state
- Scale untuk hover/tap effects
- Combine fade + slide untuk smooth transitions
*/
