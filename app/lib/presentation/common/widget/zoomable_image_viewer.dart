import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

final imageZoomScaleProvider = StateProvider.autoDispose<double>((ref) => 1.0);

class ZoomableImageViewerDialog extends ConsumerWidget {
  final String title;
  final String imageUrl;
  final String? description;

  const ZoomableImageViewerDialog({
    super.key,
    required this.title,
    required this.imageUrl,
    this.description,
  });

  static void show(
    BuildContext context, {
    required String title,
    required String imageUrl,
    String? description,
  }) {
    showDialog(
      context: context,
      builder: (ctx) => ZoomableImageViewerDialog(
        title: title,
        imageUrl: imageUrl,
        description: description,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scale = ref.watch(imageZoomScaleProvider);

    void zoomIn() {
      ref.read(imageZoomScaleProvider.notifier).state = (scale * 1.35).clamp(0.8, 5.0);
    }

    void zoomOut() {
      ref.read(imageZoomScaleProvider.notifier).state = (scale / 1.35).clamp(0.8, 5.0);
    }

    void resetZoom() {
      ref.read(imageZoomScaleProvider.notifier).state = 1.0;
    }

    return Dialog(
      backgroundColor: Colors.black.withValues(alpha: 0.92),
      insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
          maxWidth: 600,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(CupertinoIcons.xmark_circle_fill, color: Colors.white70, size: 24),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const Divider(color: Colors.white24, height: 1),

            // Zoomable Interactive View using Riverpod State
            Expanded(
              child: Stack(
                children: [
                  Center(
                    child: Transform.scale(
                      scale: scale,
                      child: InteractiveViewer(
                        minScale: 0.5,
                        maxScale: 5.0,
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Image.network(
                            imageUrl,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => Container(
                              height: 200,
                              color: Colors.white10,
                              child: const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.image_not_supported, size: 40, color: Colors.white38),
                                  SizedBox(height: 8),
                                  Text('Image preview unavailable', style: TextStyle(color: Colors.white54, fontSize: 12)),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Floating Zoom Action Controls
                  Positioned(
                    bottom: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white24),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(CupertinoIcons.zoom_out, color: Colors.white, size: 18),
                            onPressed: zoomOut,
                            tooltip: 'Zoom Out',
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.white24,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '${(scale * 100).toInt()}%',
                              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(CupertinoIcons.zoom_in, color: Colors.white, size: 18),
                            onPressed: zoomIn,
                            tooltip: 'Zoom In',
                          ),
                          IconButton(
                            icon: const Icon(CupertinoIcons.arrow_counterclockwise, color: Colors.white, size: 16),
                            onPressed: resetZoom,
                            tooltip: 'Reset Zoom',
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            if (description != null && description!.isNotEmpty) ...[
              const Divider(color: Colors.white24, height: 1),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Text(
                  description!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 12,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
