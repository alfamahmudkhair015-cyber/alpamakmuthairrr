import 'package:flutter/widgets.dart';

/// Lightweight shim animation widgets used across the app.
/// These intentionally perform no visual animation and simply
/// return the child immediately to avoid build errors when
/// the real animation implementations are not present.

class ScaleInAnimation extends StatelessWidget {
  final Widget child;
  final Duration? duration;

  const ScaleInAnimation({Key? key, this.duration, required this.child})
      : super(key: key);

  @override
  Widget build(BuildContext context) => child;
}

class SlideInAnimation extends StatelessWidget {
  final Widget child;
  final Offset? begin;
  final Duration? duration;

  const SlideInAnimation(
      {Key? key, this.begin, this.duration, required this.child})
      : super(key: key);

  @override
  Widget build(BuildContext context) => child;
}

class FadeInAnimation extends StatelessWidget {
  final Widget child;
  final Duration? duration;

  const FadeInAnimation({Key? key, this.duration, required this.child})
      : super(key: key);

  @override
  Widget build(BuildContext context) => child;
}
