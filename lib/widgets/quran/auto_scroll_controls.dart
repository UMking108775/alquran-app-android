import 'package:flutter/material.dart';
import '../../controllers/auto_scroll_controller.dart';

class AutoScrollControls extends StatelessWidget {
  final AutoScrollController controller;
  final dynamic preset;

  const AutoScrollControls({
    super.key,
    required this.controller,
    required this.preset,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) {
        if (!controller.isActive) return const SizedBox.shrink();

        return Positioned(
          bottom: 100,
          left: 0,
          right: 0,
          child: Align(
            alignment: Alignment.center,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: preset.surface.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Slower
                  IconButton(
                    icon: Icon(Icons.remove, color: preset.textPrimary),
                    onPressed: controller.decreaseSpeed,
                  ),

                  // Speed Display
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      '${controller.speed}x',
                      style: TextStyle(
                        color: preset.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),

                  // Faster
                  IconButton(
                    icon: Icon(Icons.add, color: preset.textPrimary),
                    onPressed: controller.increaseSpeed,
                  ),

                  const SizedBox(width: 8),

                  // Stop/Close
                  IconButton(
                    icon: Icon(Icons.close, color: preset.textSecondary),
                    onPressed: () => controller.setActive(false),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
