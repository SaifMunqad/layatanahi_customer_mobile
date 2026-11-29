import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:layatanahi_mobile/l10n/app_localizations.dart';
import 'package:layatanahi_mobile/services/profile/profile_media_picker_service.dart';
import 'package:layatanahi_mobile/widgets/app_toast.dart';

/// Interactive Square-Only (1:1) Image Crop View.
///
/// Features:
/// - Displays the chosen image inside an interactive panning & zooming viewport
/// - Enforces a strict 1:1 square crop frame with rule-of-thirds guides
/// - Supports live 90° clockwise rotation and zoom reset
/// - Exports a guaranteed square (`width == height`) PNG under 5 MB
class ImageCropperDialog extends StatefulWidget {
  /// Raw bytes of the image selected from gallery.
  final Uint8List rawImageBytes;

  /// Creates an [ImageCropperDialog].
  const ImageCropperDialog({
    super.key,
    required this.rawImageBytes,
  });

  @override
  State<ImageCropperDialog> createState() => _ImageCropperDialogState();
}

class _ImageCropperDialogState extends State<ImageCropperDialog> {
  static const Color brandColor = Colors.cyan;
  static const int _primaryOutputSize = 512;
  static const int _fallbackOutputSize = 384;

  final TransformationController _transformController =
      TransformationController();
  ui.Image? _decodedImage;
  bool _isLoading = true;
  bool _isCropping = false;
  String? _decodeError;
  int _quarterTurns = 0;
  double _lastInitializedCropSize = 0;

  @override
  void initState() {
    super.initState();
    _decodeImage();
  }

  Future<void> _decodeImage() async {
    try {
      final codec = await ui.instantiateImageCodec(widget.rawImageBytes);
      final frame = await codec.getNextFrame();
      if (!mounted) {
        frame.image.dispose();
        return;
      }
      setState(() {
        _decodedImage = frame.image;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _decodeError = 'Unable to load this image.';
      });
    }
  }

  @override
  void dispose() {
    _transformController.dispose();
    _decodedImage?.dispose();
    super.dispose();
  }

  ({
    double imgW,
    double imgH,
    double coverScale,
    double childW,
    double childH,
  }) _computeLayoutMetrics(double cropSize) {
    final img = _decodedImage!;
    final imgW = img.width.toDouble();
    final imgH = img.height.toDouble();
    final isOddTurn = _quarterTurns % 2 == 1;
    final effW = isOddTurn ? imgH : imgW;
    final effH = isOddTurn ? imgW : imgH;
    final coverScale = math.max(cropSize / effW, cropSize / effH);
    final childW = effW * coverScale;
    final childH = effH * coverScale;
    return (
      imgW: imgW,
      imgH: imgH,
      coverScale: coverScale,
      childW: childW,
      childH: childH,
    );
  }

  void _centerImageForCropSize(double cropSize) {
    if (_decodedImage == null) return;
    final m = _computeLayoutMetrics(cropSize);
    final dx = (cropSize - m.childW) / 2.0;
    final dy = (cropSize - m.childH) / 2.0;
    _transformController.value = Matrix4.translationValues(dx, dy, 0.0);
    _lastInitializedCropSize = cropSize;
  }

  void _rotateClockwise() {
    setState(() {
      _quarterTurns = (_quarterTurns + 1) % 4;
      if (_lastInitializedCropSize > 0) {
        _centerImageForCropSize(_lastInitializedCropSize);
      }
    });
  }

  void _resetZoom() {
    if (_lastInitializedCropSize > 0) {
      _centerImageForCropSize(_lastInitializedCropSize);
    } else {
      _transformController.value = Matrix4.identity();
    }
  }

  Future<Uint8List?> _renderSquarePng({
    required double cropSize,
    required int outputDim,
  }) async {
    final img = _decodedImage;
    if (img == null) return null;

    final metrics = _computeLayoutMetrics(cropSize);
    final matrix = _transformController.value;

    final recorder = ui.PictureRecorder();
    final sizeD = outputDim.toDouble();
    final canvas = Canvas(recorder, Rect.fromLTWH(0, 0, sizeD, sizeD));

    canvas.clipRect(Rect.fromLTWH(0, 0, sizeD, sizeD));
    canvas.scale(sizeD / cropSize, sizeD / cropSize);
    canvas.transform(matrix.storage);
    canvas.translate(metrics.childW / 2.0, metrics.childH / 2.0);
    canvas.rotate(_quarterTurns * (math.pi / 2.0));
    canvas.scale(metrics.coverScale, metrics.coverScale);
    canvas.translate(-metrics.imgW / 2.0, -metrics.imgH / 2.0);
    canvas.drawImage(
      img,
      Offset.zero,
      Paint()..filterQuality = FilterQuality.high,
    );

    final picture = recorder.endRecording();
    ui.Image? croppedImg;
    try {
      croppedImg = await picture.toImage(outputDim, outputDim);
      final byteData = await croppedImg.toByteData(
        format: ui.ImageByteFormat.png,
      );
      return byteData?.buffer.asUint8List();
    } finally {
      croppedImg?.dispose();
      picture.dispose();
    }
  }

  Future<void> _cropAndSave(double cropSize) async {
    if (_decodedImage == null || _isCropping) return;
    setState(() => _isCropping = true);
    try {
      var bytes = await _renderSquarePng(
        cropSize: cropSize,
        outputDim: _primaryOutputSize,
      );
      if (bytes != null &&
          bytes.lengthInBytes > ProfileMediaPickerService.maxAvatarBytes) {
        bytes = await _renderSquarePng(
          cropSize: cropSize,
          outputDim: _fallbackOutputSize,
        );
      }
      if (bytes != null && bytes.isNotEmpty) {
        if (mounted) {
          Navigator.of(context).pop(bytes);
        }
      } else {
        AppToast.error('Could not process the selected image.');
      }
    } catch (_) {
      AppToast.error('Could not crop this image. Please try another photo.');
    } finally {
      if (mounted) {
        setState(() => _isCropping = false);
      }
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
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: brandColor.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: brandColor.withValues(alpha: 0.6)),
              ),
              child: Text(
                l10n?.squareCropBadge ?? '1:1 Square',
                style: const TextStyle(
                  color: brandColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          IconButton(
            key: const ValueKey('crop_rotate_button'),
            icon: const Icon(Icons.rotate_right_rounded),
            tooltip: l10n?.rotate ?? 'Rotate',
            onPressed: _decodedImage != null ? _rotateClockwise : null,
          ),
          IconButton(
            key: const ValueKey('crop_reset_button'),
            icon: const Icon(Icons.zoom_out_map_rounded),
            tooltip: l10n?.reset ?? 'Reset',
            onPressed: _decodedImage != null ? _resetZoom : null,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: brandColor))
          : _decodeError != null || _decodedImage == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.broken_image_outlined,
                      color: Colors.white54,
                      size: 48,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _decodeError ?? 'Unable to load image.',
                      style: const TextStyle(color: Colors.white70),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                final availableShortest = math.min(
                  constraints.maxWidth,
                  constraints.maxHeight - 96,
                );
                final cropSize = (availableShortest - 48).clamp(220.0, 320.0);
                if ((cropSize - _lastInitializedCropSize).abs() > 0.5) {
                  _centerImageForCropSize(cropSize);
                }
                final metrics = _computeLayoutMetrics(cropSize);
                final isOddTurn = _quarterTurns % 2 == 1;
                final rawBoxW = isOddTurn ? metrics.childH : metrics.childW;
                final rawBoxH = isOddTurn ? metrics.childW : metrics.childH;

                return Column(
                  children: [
                    Expanded(
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Center(
                            child: SizedBox(
                              width: cropSize,
                              height: cropSize,
                              child: InteractiveViewer(
                                transformationController: _transformController,
                                constrained: false,
                                clipBehavior: Clip.none,
                                minScale: 1.0,
                                maxScale: 4.0,
                                boundaryMargin: EdgeInsets.zero,
                                child: SizedBox(
                                  width: metrics.childW,
                                  height: metrics.childH,
                                  child: RotatedBox(
                                    quarterTurns: _quarterTurns,
                                    child: SizedBox(
                                      width: rawBoxW,
                                      height: rawBoxH,
                                      child: RawImage(
                                        image: _decodedImage,
                                        fit: BoxFit.fill,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Positioned.fill(
                            child: IgnorePointer(
                              child: CustomPaint(
                                key: const ValueKey('square_crop_overlay'),
                                painter: _SquareCropOverlayPainter(
                                  cropSize: cropSize,
                                  borderColor: brandColor,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 20,
                      ),
                      color: isDark
                          ? const Color(0xFF141920)
                          : const Color(0xFF1E2630),
                      child: SafeArea(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            TextButton(
                              onPressed: _isCropping
                                  ? null
                                  : () => Navigator.of(context).pop(),
                              child: Text(
                                l10n?.cancel ?? 'Cancel',
                                style: const TextStyle(color: Colors.white70),
                              ),
                            ),
                            ElevatedButton.icon(
                              key: const ValueKey('crop_confirm_button'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: brandColor,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              onPressed: _isCropping
                                  ? null
                                  : () => _cropAndSave(cropSize),
                              icon: _isCropping
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Icon(Icons.check),
                              label: Text(
                                l10n?.done ?? 'Crop & Save',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }
}

class _SquareCropOverlayPainter extends CustomPainter {
  final double cropSize;
  final Color borderColor;

  const _SquareCropOverlayPainter({
    required this.cropSize,
    required this.borderColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final left = (size.width - cropSize) / 2.0;
    final top = (size.height - cropSize) / 2.0;
    final cropRect = Rect.fromLTWH(left, top, cropSize, cropSize);

    // Dim everything outside the square 1:1 crop frame.
    final overlayPath = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
      ..addRect(cropRect);
    canvas.drawPath(
      overlayPath,
      Paint()..color = Colors.black.withValues(alpha: 0.68),
    );

    // Subtle 3x3 rule-of-thirds grid inside the square frame.
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.25)
      ..strokeWidth = 1.0;
    final third = cropSize / 3.0;
    for (var i = 1; i <= 2; i++) {
      final x = left + third * i;
      final y = top + third * i;
      canvas.drawLine(Offset(x, top), Offset(x, top + cropSize), gridPaint);
      canvas.drawLine(Offset(left, y), Offset(left + cropSize, y), gridPaint);
    }

    // Crisp square border.
    canvas.drawRect(
      cropRect,
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // Corner brackets for square visual clarity.
    const cornerLen = 18.0;
    final cornerPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.square;

    // Top-left
    canvas.drawLine(
      Offset(left, top),
      Offset(left + cornerLen, top),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(left, top),
      Offset(left, top + cornerLen),
      cornerPaint,
    );
    // Top-right
    canvas.drawLine(
      Offset(cropRect.right - cornerLen, top),
      Offset(cropRect.right, top),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(cropRect.right, top),
      Offset(cropRect.right, top + cornerLen),
      cornerPaint,
    );
    // Bottom-left
    canvas.drawLine(
      Offset(left, cropRect.bottom - cornerLen),
      Offset(left, cropRect.bottom),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(left, cropRect.bottom),
      Offset(left + cornerLen, cropRect.bottom),
      cornerPaint,
    );
    // Bottom-right
    canvas.drawLine(
      Offset(cropRect.right - cornerLen, cropRect.bottom),
      Offset(cropRect.right, cropRect.bottom),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(cropRect.right, cropRect.bottom - cornerLen),
      Offset(cropRect.right, cropRect.bottom),
      cornerPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _SquareCropOverlayPainter oldDelegate) {
    return oldDelegate.cropSize != cropSize ||
        oldDelegate.borderColor != borderColor;
  }
}
