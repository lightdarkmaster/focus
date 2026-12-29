import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focus/core/theme/app_theme.dart';
import 'package:focus/features/settings/domain/app_settings.dart';
import 'package:focus/features/timer/widgets/realistic_candle_timer.dart';

const Color _previewBackground = Color(0xFF17130F);

class _Signature {
  _Signature(this.luma, this.mask);

  final List<double> luma;
  final List<bool> mask;
}

List<double> _luminanceGrid(ui.Image image, ByteData rgba) {
  const grid = 20;
  final bytes = rgba.buffer.asUint8List();
  final values = List<double>.filled(grid * grid, 0);
  final bgR = _previewBackground.r * 255;
  final bgG = _previewBackground.g * 255;
  final bgB = _previewBackground.b * 255;
  for (var gy = 0; gy < grid; gy++) {
    for (var gx = 0; gx < grid; gx++) {
      var sum = 0.0;
      var count = 0;
      final x0 = gx * image.width ~/ grid;
      final x1 = (gx + 1) * image.width ~/ grid;
      final y0 = gy * image.height ~/ grid;
      final y1 = (gy + 1) * image.height ~/ grid;
      for (var y = y0; y < y1; y++) {
        for (var x = x0; x < x1; x++) {
          final offset = (y * image.width + x) * 4;
          final a = bytes[offset + 3] / 255.0;
          final r = bytes[offset] * a + bgR * (1 - a);
          final g = bytes[offset + 1] * a + bgG * (1 - a);
          final b = bytes[offset + 2] * a + bgB * (1 - a);
          sum += 0.299 * r + 0.587 * g + 0.114 * b;
          count++;
        }
      }
      values[gy * grid + gx] = count == 0 ? 0 : sum / count;
    }
  }
  return values;
}

_Signature _signatureOf(ui.Image image, ByteData rgba) {
  final luma = _luminanceGrid(image, rgba);
  final bgLum =
      0.299 * _previewBackground.r * 255 +
      0.587 * _previewBackground.g * 255 +
      0.114 * _previewBackground.b * 255;
  return _Signature(
    luma,
    luma.map((value) => (value - bgLum).abs() > 14).toList(),
  );
}

void _compare(
  StringBuffer report,
  String label,
  Map<CandleThemeStyle, _Signature> signatures,
) {
  var minGray = double.infinity;
  var minContent = double.infinity;
  var maxIoU = 0.0;
  var minPair = '';
  final styles = CandleThemeStyle.values;
  for (var i = 0; i < styles.length; i++) {
    for (var j = i + 1; j < styles.length; j++) {
      final a = signatures[styles[i]]!;
      final b = signatures[styles[j]]!;
      var diff = 0.0;
      var contentDiff = 0.0;
      var contentCells = 0;
      var intersection = 0;
      var union = 0;
      for (var k = 0; k < a.luma.length; k++) {
        final delta = (a.luma[k] - b.luma[k]).abs();
        diff += delta;
        final ma = a.mask[k];
        final mb = b.mask[k];
        if (ma || mb) {
          contentCells++;
          contentDiff += delta;
          union++;
        }
        if (ma && mb) intersection++;
      }
      diff /= a.luma.length;
      final contentAverage = contentCells == 0
          ? 0.0
          : contentDiff / contentCells;
      final iou = union == 0 ? 0.0 : intersection / union;
      report.writeln(
        '$label ${styles[i].label} vs ${styles[j].label}: '
        'grayDiff=${diff.toStringAsFixed(1)} '
        'contentDiff=${contentAverage.toStringAsFixed(1)} '
        'maskIoU=${iou.toStringAsFixed(2)}',
      );
      if (diff < minGray) {
        minGray = diff;
        minPair = '${styles[i].label}/${styles[j].label}';
      }
      if (contentAverage < minContent) minContent = contentAverage;
      if (iou > maxIoU) maxIoU = iou;
    }
  }
  report.writeln(
    '$label summary: minGrayDiff=${minGray.toStringAsFixed(1)} '
    '($minPair), minContentDiff=${minContent.toStringAsFixed(1)}, '
    'maxMaskIoU=${maxIoU.toStringAsFixed(2)}',
  );
  expect(
    minContent,
    greaterThan(40.0),
    reason: 'Two candle themes look too alike in grayscale at $label',
  );
  expect(
    maxIoU,
    lessThan(0.72),
    reason: 'Two candle silhouettes overlap too much at $label',
  );
}

void main() {
  testWidgets('all candle themes are visually distinct side by side', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1320, 1050);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const montageKey = ValueKey<String>('candle-montage');
    const progressRows = <double>[0.9, 0.5, 0.0];
    const progressLabels = <String>['90%', '50%', '0%'];
    final cellKeys = <CandleThemeStyle, List<GlobalKey>>{
      for (final style in CandleThemeStyle.values)
        style: List<GlobalKey>.generate(3, (_) => GlobalKey()),
    };

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark(),
        home: Scaffold(
          backgroundColor: _previewBackground,
          body: Center(
            child: RepaintBoundary(
              key: montageKey,
              child: Container(
                width: 1280,
                padding: const EdgeInsets.all(18),
                color: _previewBackground,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    for (var row = 0; row < progressRows.length; row++)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          for (final style in CandleThemeStyle.values)
                            SizedBox(
                              width: 200,
                              child: Column(
                                children: <Widget>[
                                  Text(
                                    style.label,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    progressLabels[row],
                                    style: const TextStyle(
                                      color: Colors.white54,
                                      fontSize: 11,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  RepaintBoundary(
                                    key: cellKeys[style]![row],
                                    child: RealisticCandleTimer(
                                      remainingDuration: Duration(
                                        milliseconds:
                                            (25 * 60 * 1000 * progressRows[row])
                                                .round(),
                                      ),
                                      totalDuration: const Duration(
                                        minutes: 25,
                                      ),
                                      isRunning: false,
                                      isPaused: false,
                                      themeStyle: style,
                                      flameStyle: CandleAnimation.gentle,
                                      size: 152,
                                      preview: progressRows[row] > 0,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                ],
                              ),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);

    final report = StringBuffer();
    for (var row = 0; row < progressRows.length; row++) {
      final signatures = <CandleThemeStyle, _Signature>{};
      for (final style in CandleThemeStyle.values) {
        final boundary =
            cellKeys[style]![row].currentContext!.findRenderObject()
                as RenderRepaintBoundary;
        final image = await tester.runAsync(
          () => boundary.toImage(pixelRatio: 1.0),
        );
        final bytes = await tester.runAsync(
          () => image!.toByteData(format: ui.ImageByteFormat.rawRgba),
        );
        signatures[style] = _signatureOf(image!, bytes!);
      }
      _compare(report, progressLabels[row], signatures);
    }

    final montageBoundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(montageKey),
    );
    final montage = await tester.runAsync(
      () => montageBoundary.toImage(pixelRatio: 1.0),
    );
    final png = await tester.runAsync(
      () => montage!.toByteData(format: ui.ImageByteFormat.png),
    );
    Directory('build').createSync(recursive: true);
    File('build/candle_theme_preview.png')
        .writeAsBytesSync(png!.buffer.asUint8List());
    File('build/candle_theme_comparison.txt')
        .writeAsStringSync(report.toString());
    // ignore: avoid_print
    print(report);
  });
}
