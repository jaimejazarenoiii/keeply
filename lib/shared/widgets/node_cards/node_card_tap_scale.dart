import 'package:flutter/material.dart';
import 'package:keeply/features/dashboard/presentation/widgets/dashboard_animation_specs.dart';

class NodeCardTapScale extends StatefulWidget {
  const NodeCardTapScale({
    super.key,
    required this.child,
    required this.onTap,
  });

  final Widget child;
  final VoidCallback onTap;

  @override
  State<NodeCardTapScale> createState() => _NodeCardTapScaleState();
}

class _NodeCardTapScaleState extends State<NodeCardTapScale> {
  var _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? DashboardAnimationSpecs.tapScale : 1,
        duration: DashboardAnimationSpecs.tapScaleDuration,
        child: widget.child,
      ),
    );
  }
}
