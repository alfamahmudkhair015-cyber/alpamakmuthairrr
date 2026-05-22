import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async';
import 'dart:ui' show ImageFilter;
import '../models/carousel_item.dart';
import '../utils/colors.dart';

class AnimatedCarouselSlider extends StatefulWidget {
  final List<CarouselItem> items;
  final Duration autoPlayDuration;
  final Duration transitionDuration;
  final VoidCallback? onItemTap;
  final ValueChanged<int>? onIndexChanged;
  final bool enableAutoPlay;
  final bool enableSwipe;
  final double itemHeight;
  final double borderRadius;
  final bool showIndicators;
  final bool showLabel;

  const AnimatedCarouselSlider({
    super.key,
    required this.items,
    this.autoPlayDuration = const Duration(seconds: 4),
    this.transitionDuration = const Duration(milliseconds: 800),
    this.onItemTap,
    this.onIndexChanged,
    this.enableAutoPlay = true,
    this.enableSwipe = true,
    this.itemHeight = 280,
    this.borderRadius = 30,
    this.showIndicators = true,
    this.showLabel = true,
  });

  @override
  State<AnimatedCarouselSlider> createState() => _AnimatedCarouselSliderState();
}

class _AnimatedCarouselSliderState extends State<AnimatedCarouselSlider>
    with TickerProviderStateMixin {
  late PageController _pageController;
  int _currentIndex = 0;
  Timer? _autoPlayTimer;
  late AnimationController _scaleController;
  late AnimationController _fadeController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      initialPage: 0,
      viewportFraction: 0.85,
    );

    _scaleController = AnimationController(
      duration: widget.transitionDuration,
      vsync: this,
    );

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    if (widget.enableAutoPlay) {
      _startAutoPlay();
    }
  }

  void _startAutoPlay() {
    _autoPlayTimer?.cancel();
    _autoPlayTimer = Timer.periodic(widget.autoPlayDuration, (_) {
      if (widget.items.isNotEmpty) {
        int nextPage = (_currentIndex + 1) % widget.items.length;
        _pageController.animateToPage(
          nextPage,
          duration: widget.transitionDuration,
          curve: Curves.easeInOutCubic,
        );
      }
    });
  }

  void _stopAutoPlay() {
    _autoPlayTimer?.cancel();
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index % widget.items.length;
    });

    _scaleController.forward(from: 0.0);
    _fadeController.forward(from: 0.0);

    widget.onIndexChanged?.call(_currentIndex);

    // Restart auto play
    if (widget.enableAutoPlay) {
      _stopAutoPlay();
      _startAutoPlay();
    }
  }

  @override
  void dispose() {
    _autoPlayTimer?.cancel();
    _pageController.dispose();
    _scaleController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) {
      return Center(
        child: Text(
          'No items available',
          style: GoogleFonts.poppins(color: AppColors.grey),
        ),
      );
    }

    return Column(
      children: [
        // Carousel container
        SizedBox(
          height: widget.itemHeight + 40,
          child: PageView.builder(
            controller: _pageController,
            onPageChanged: _onPageChanged,
            physics: widget.enableSwipe
                ? const BouncingScrollPhysics()
                : const NeverScrollableScrollPhysics(),
            itemBuilder: (context, index) {
              final item = widget.items[index % widget.items.length];
              final isActive = index % widget.items.length == _currentIndex;

              return AnimatedBuilder(
                animation: _pageController,
                builder: (context, child) {
                  double value = 1.0;
                  if (_pageController.position.hasContentDimensions) {
                    value = _pageController.page! - index;
                    value = (1 - (value.abs() * 0.3)).clamp(0.0, 1.0);
                  }

                  return Transform.scale(
                    scale: 0.85 + (value * 0.15),
                    child: Opacity(
                      opacity: 0.5 + (value * 0.5),
                      child: _buildCarouselCard(item, isActive, value),
                    ),
                  );
                },
              );
            },
          ),
        ),

        // Indicators
        if (widget.showIndicators)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: _buildIndicators(),
          ),
      ],
    );
  }

  Widget _buildCarouselCard(CarouselItem item, bool isActive, double value) {
    return GestureDetector(
      onTap: widget.onItemTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadow.withValues(alpha: 0.08 * value),
              blurRadius: 20 * value,
              offset: Offset(0, 8 * value),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Background image
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(widget.borderRadius),
                image: DecorationImage(
                  image: AssetImage(item.imageUrl),
                  fit: BoxFit.cover,
                ),
              ),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(widget.borderRadius),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      AppColors.black.withValues(alpha: 0.4),
                      AppColors.black.withValues(alpha: 0.7),
                    ],
                  ),
                ),
              ),
            ),

            // Content overlay
            Positioned(
              left: 20,
              right: 20,
              bottom: 20,
              child: AnimatedOpacity(
                opacity: isActive ? 1.0 : 0.7,
                duration: const Duration(milliseconds: 300),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Category badge
                    if (item.category != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.85),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: 0.3),
                                blurRadius: 10,
                              ),
                            ],
                          ),
                          child: Text(
                            item.category!,
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.white,
                            ),
                          ),
                        ),
                      ),

                    // Title
                    Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.white,
                        height: 1.3,
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Location
                    Text(
                      '${item.location}, ${item.country}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.white.withValues(alpha: 0.85),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Bottom info row
                    Row(
                      children: [
                        // Rating
                        Expanded(
                          child: Row(
                            children: [
                              const Icon(
                                Icons.star,
                                size: 14,
                                color: AppColors.rating,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${item.rating}',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.white,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '(${item.reviews})',
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: AppColors.white.withValues(alpha: 0.7),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Price
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.white.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                '${item.currency} ${item.price}',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Top right: Favorite button
            Positioned(
              top: 16,
              right: 16,
              child: GestureDetector(
                onTap: () {
                  // Handle favorite toggle
                },
                child: Container(
                  height: 44,
                  width: 44,
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.shadow.withValues(alpha: 0.1),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                  child: Icon(
                    item.isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: item.isFavorite
                        ? const Color(0xFFF27C6D)
                        : AppColors.white,
                    size: 20,
                  ),
                ),
              ),
            ),

            // Explore button
            if (isActive)
              Positioned(
                bottom: 20,
                right: 20,
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.8, end: 1.0).animate(
                    CurvedAnimation(
                      parent: _scaleController,
                      curve: Curves.elasticOut,
                    ),
                  ),
                  child: Container(
                    height: 40,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.3),
                          blurRadius: 16,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Explore',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.white,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.arrow_forward,
                          size: 14,
                          color: AppColors.white,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildIndicators() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        widget.items.length,
        (index) => GestureDetector(
          onTap: () {
            _pageController.animateToPage(
              index,
              duration: widget.transitionDuration,
              curve: Curves.easeInOutCubic,
            );
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.symmetric(horizontal: 6),
            height: 8,
            width: _currentIndex == index ? 24 : 8,
            decoration: BoxDecoration(
              color: _currentIndex == index
                  ? AppColors.primary
                  : AppColors.primary.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(4),
              boxShadow: _currentIndex == index
                  ? [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.4),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
