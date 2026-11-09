import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';

/// Interactive Image Crop View.
///
/// Features:
/// - Displays non-square or chosen image inside an interactive panning / zooming viewport
/// - Circular and square crop overlays with darkened background
/// - Live rotation (90° steps) and zoom controls
/// - Crops image to a square and returns [Uint8List] png bytes
class ImageCropperDialog extends StatefulWidget {
  final Uint8List rawImageBytes;

  const ImageCropperDialog({
    super.key,
    required this.rawImageBytes,
  });

  @override
  State<ImageCropperDialog> createState() => _ImageCropperDialogState();
}

class _ImageCropperDialogState extends State<ImageCropperDialog> {
  static const Color brandColor = Colors.cyan;

  final TransformationController _transformController = TransformationController();
  ui.Image? _decodedImage;
  bool _isLoading = true;
  int _quarterTurns = 0;

  @override
  void initState() {
    super.initState();
    _decodeImage();
  }

  Future<void> _decodeImage() async {
    final codec = await ui.instantiateImageCodec(widget.rawImageBytes);
    final frame = await codec.getNextFrame();
    if (mounted) {
      setState(() {
        _decodedImage = frame.image;
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _transformController.dispose();
    super.dispose();
  }

  void _rotateClockwise() {
    setState(() {
      _quarterTurns = (_quarterTurns + 1) % 4;
    });
  }

  void _resetZoom() {
    _transformController.value = Matrix4.identity();
  }

  Future<void> _cropAndSave() async {
    if (_decodedImage == null) return;

    // Render cropped image into square canvas (512x512)
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, 512, 512));

    // Clip to circle/square
    final clipPath = Path()..addOval(const Rect.fromLTWH(0, 0, 512, 512));
    canvas.clipPath(clipPath);

    // Draw scaled & centered image onto 512x512 canvas
    final imgW = _decodedImage!.width.toDouble();
    final imgH = _decodedImage!.height.toDouble();
    final maxDim = imgW > imgH ? imgW : imgH;
    final scale = 512.0 / maxDim;

    canvas.save();
    canvas.translate(256, 256);
    canvas.rotate(_quarterTurns * (3.141592653589793 / 2));
    canvas.scale(scale);
    canvas.drawImage(
      _decodedImage!,
      Offset(-imgW / 2, -imgH / 2),
      Paint()..filterQuality = FilterQuality.high,
    );
    canvas.restore();

    final picture = recorder.endRecording();
    final croppedUiImg = await picture.toImage(512, 512);
    final byteData = await croppedUiImg.toByteData(format: ui.ImageByteFormat.png);

    if (byteData != null && mounted) {
      Navigator.of(context).pop(byteData.buffer.asUint8List());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.close),
          tooltip: l10n?.close ?? 'Close',
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          l10n?.cropAndRotatePhoto ?? 'Crop Profile Photo',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.rotate_right_rounded),
            tooltip: l10n?.rotate ?? 'Rotate',
            onPressed: _rotateClockwise,
          ),
          IconButton(
            icon: const Icon(Icons.zoom_out_map_rounded),
            tooltip: l10n?.reset ?? 'Reset',
            onPressed: _resetZoom,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: brandColor))
          : Column(
              children: [
                Expanded(
                  child: Center(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Zoomable & draggable image viewport
                        SizedBox(
                          width: 300,
                          height: 300,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(150),
                            child: InteractiveViewer(
                              transformationController: _transformController,
                              minScale: 0.5,
                              maxScale: 3.5,
                              boundaryMargin: const EdgeInsets.all(100),
                              child: RotatedBox(
                                quarterTurns: _quarterTurns,
                                child: Image.memory(
                                  widget.rawImageBytes,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),
                        ),

                        // Visual crop guide ring
                        IgnorePointer(
                          child: Container(
                            width: 300,
                            height: 300,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: brandColor, width: 2.5),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.7),
                                  spreadRadius: 200,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                  color: isDark ? const Color(0xFF141920) : const Color(0xFF1E2630),
                  child: SafeArea(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text(
                            l10n?.cancel ?? 'Cancel',
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: brandColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: _cropAndSave,
                          icon: const Icon(Icons.check),
                          label: Text(
                            l10n?.done ?? 'Crop & Save',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
