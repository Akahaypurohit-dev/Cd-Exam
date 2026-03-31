import 'package:flutter/material.dart';
import '../utils/haptic_helper.dart';

class BouncingWrapper extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;

  /// A wrapper widget that provides a scaling "press" effect.
  /// If [onTap] is provided, it acts as an interactive button.
  /// If [onTap] is null, it just animates the child if the child handles its own taps 
  /// (like an ElevatedButton), though wrapping it with Listener captures pointer events.
  const BouncingWrapper({
    super.key,
    required this.child,
    this.onTap,
  });

  @override
  State<BouncingWrapper> createState() => _BouncingWrapperState();
}

class _BouncingWrapperState extends State<BouncingWrapper>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onPointerDown(PointerDownEvent event) {
    _controller.forward();
    HapticHelper.lightImpact(); // Light vibration on press down (🔥 Pro Tip)
  }

  void _onPointerUp(PointerUpEvent event) {
    _controller.reverse();
    if (widget.onTap != null) {
      widget.onTap!();
    }
  }

  void _onPointerCancel(PointerCancelEvent event) {
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: _onPointerDown,
      onPointerUp: _onPointerUp,
      onPointerCancel: _onPointerCancel,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: widget.child,
      ),
    );
  }
}

