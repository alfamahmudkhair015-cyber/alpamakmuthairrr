import 'package:flutter/material.dart';
import 'package:desa_wisata/utils/animations.dart';

class AnimatedCardWidget extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final Duration duration;
  final double elevation;
  final BorderRadius borderRadius;

  const AnimatedCardWidget({
    required this.child,
    this.onTap,
    this.duration = const Duration(milliseconds: 600),
    this.elevation = 8,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
    super.key,
  });

  @override
  State<AnimatedCardWidget> createState() => _AnimatedCardWidgetState();
}

class _AnimatedCardWidgetState extends State<AnimatedCardWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: widget.duration, vsync: this)
      ..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleInAnimation(
      duration: widget.duration,
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: AnimatedScale(
          scale: _isHovered ? 1.05 : 1.0,
          duration: const Duration(milliseconds: 200),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              borderRadius: widget.borderRadius,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(_isHovered ? 0.3 : 0.15),
                  blurRadius: _isHovered ? 20 : 8,
                  offset: Offset(0, _isHovered ? 12 : 4),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: widget.onTap,
                borderRadius: widget.borderRadius,
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ShimmerCardLoader extends StatelessWidget {
  final double width;
  final double height;
  final BorderRadius borderRadius;

  const ShimmerCardLoader({
    required this.width,
    required this.height,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return ShimmerLoadingWidget(
      width: width,
      height: height,
      borderRadius: borderRadius,
    );
  }
}

class AnimatedListView extends StatelessWidget {
  final List<Widget> children;
  final ScrollController? controller;
  final ScrollPhysics? physics;
  final EdgeInsetsGeometry? padding;
  final Duration itemDelay;

  const AnimatedListView({
    required this.children,
    this.controller,
    this.physics,
    this.padding,
    this.itemDelay = const Duration(milliseconds: 80),
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      controller: controller,
      physics: physics,
      padding: padding,
      itemCount: children.length,
      itemBuilder: (context, index) {
        return SlideInAnimation(
          duration: const Duration(milliseconds: 600),
          child: FadeInAnimation(
            duration: const Duration(milliseconds: 600),
            child: children[index],
          ),
        );
      },
    );
  }
}

class AnimatedButton extends StatefulWidget {
  final String label;
  final VoidCallback onPressed;
  final Color backgroundColor;
  final Color textColor;
  final double width;
  final double height;
  final BorderRadius borderRadius;
  final bool isLoading;

  const AnimatedButton({
    required this.label,
    required this.onPressed,
    this.backgroundColor = const Color(0xFF95D93B),
    this.textColor = Colors.white,
    this.width = double.infinity,
    this.height = 56,
    this.borderRadius = const BorderRadius.all(Radius.circular(40)),
    this.isLoading = false,
    super.key,
  });

  @override
  State<AnimatedButton> createState() => _AnimatedButtonState();
}

class _AnimatedButtonState extends State<AnimatedButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleInAnimation(
      duration: const Duration(milliseconds: 600),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) {
          setState(() => _isPressed = false);
          widget.onPressed();
        },
        onTapCancel: () => setState(() => _isPressed = false),
        child: AnimatedScale(
          scale: _isPressed ? 0.95 : 1.0,
          duration: const Duration(milliseconds: 150),
          child: Container(
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              borderRadius: widget.borderRadius,
              gradient: LinearGradient(
                colors: [
                  widget.backgroundColor,
                  widget.backgroundColor.withOpacity(0.8),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: widget.backgroundColor.withOpacity(0.4),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: Center(
                child: widget.isLoading
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text(
                        widget.label,
                        style: TextStyle(
                          color: widget.textColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AnimatedBadge extends StatefulWidget {
  final String label;
  final Color backgroundColor;
  final Color textColor;

  const AnimatedBadge({
    required this.label,
    this.backgroundColor = const Color(0xFF95D93B),
    this.textColor = Colors.white,
    super.key,
  });

  @override
  State<AnimatedBadge> createState() => _AnimatedBadgeState();
}

class _AnimatedBadgeState extends State<AnimatedBadge>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleInAnimation(
      duration: const Duration(milliseconds: 600),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: widget.backgroundColor.withOpacity(0.2),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: widget.backgroundColor,
            width: 1,
          ),
        ),
        child: Text(
          widget.label,
          style: TextStyle(
            color: widget.textColor,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class AnimatedDialog extends StatelessWidget {
  final String title;
  final String content;
  final VoidCallback onConfirm;
  final VoidCallback? onCancel;
  final String confirmText;
  final String cancelText;

  const AnimatedDialog({
    required this.title,
    required this.content,
    required this.onConfirm,
    this.onCancel,
    this.confirmText = 'Confirm',
    this.cancelText = 'Cancel',
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return ScaleInAnimation(
      duration: const Duration(milliseconds: 500),
      child: AlertDialog(
        title: SlideInAnimation(
          duration: const Duration(milliseconds: 400),
          child: Text(title),
        ),
        content: FadeInAnimation(
          duration: const Duration(milliseconds: 500),
          child: Text(content),
        ),
        actions: [
          if (onCancel != null)
            SlideInAnimation(
              begin: const Offset(-0.5, 0),
              duration: const Duration(milliseconds: 600),
              child: TextButton(
                onPressed: onCancel,
                child: Text(cancelText),
              ),
            ),
          SlideInAnimation(
            begin: const Offset(0.5, 0),
            duration: const Duration(milliseconds: 600),
            child: ElevatedButton(
              onPressed: onConfirm,
              child: Text(confirmText),
            ),
          ),
        ],
      ),
    );
  }
}
