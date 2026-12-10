import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../services/screen_protection_service.dart';

/// Reports where its child is on screen, so only that area is protected from
/// screenshots and recordings.
class ProtectedRegion extends StatefulWidget {
  const ProtectedRegion({
    super.key,
    required this.enabled,
    required this.child,
  });

  final bool enabled;
  final Widget child;

  @override
  State<ProtectedRegion> createState() => _ProtectedRegionState();
}

class _ProtectedRegionState extends State<ProtectedRegion> {
  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addPersistentFrameCallback(_onFrame);
  }

  void _onFrame(Duration _) {
    if (!mounted) return;
    if (!widget.enabled) {
      ScreenProtectionService.setRegion(this, null);
      return;
    }
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return;
    final dpr = View.of(context).devicePixelRatio;
    final topLeft = box.localToGlobal(Offset.zero) * dpr;
    ScreenProtectionService.setRegion(this, (topLeft & (box.size * dpr)));
  }

  @override
  void dispose() {
    ScreenProtectionService.setRegion(this, null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
