import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:design/design.dart';

void main() {
  group('QColors brand colors', () {
    test('brand colors are non-null', () {
      expect(QColors.flameOrange, isNotNull);
      expect(QColors.deepForest, isNotNull);
      expect(QColors.sproutGreen, isNotNull);
      expect(QColors.warmBronze, isNotNull);
    });

    test('brand color variants are non-null', () {
      expect(QColors.flameOrangeLight, isNotNull);
      expect(QColors.flameOrangeDark, isNotNull);
      expect(QColors.deepForestLight, isNotNull);
      expect(QColors.deepForestDark, isNotNull);
      expect(QColors.sproutGreenLight, isNotNull);
      expect(QColors.sproutGreenDark, isNotNull);
      expect(QColors.warmBronzeLight, isNotNull);
      expect(QColors.warmBronzeDark, isNotNull);
    });

    test('neutral colors are non-null', () {
      expect(QColors.pureWhite, isNotNull);
      expect(QColors.offWhite, isNotNull);
      expect(QColors.lightGray, isNotNull);
      expect(QColors.mediumGray, isNotNull);
      expect(QColors.darkGray, isNotNull);
      expect(QColors.charcoal, isNotNull);
      expect(QColors.nearBlack, isNotNull);
      expect(QColors.pureBlack, isNotNull);
    });

    test('semantic colors are non-null', () {
      expect(QColors.success, isNotNull);
      expect(QColors.successLight, isNotNull);
      expect(QColors.successDark, isNotNull);
      expect(QColors.warning, isNotNull);
      expect(QColors.warningLight, isNotNull);
      expect(QColors.warningDark, isNotNull);
      expect(QColors.error, isNotNull);
      expect(QColors.errorLight, isNotNull);
      expect(QColors.errorDark, isNotNull);
      expect(QColors.info, isNotNull);
      expect(QColors.infoLight, isNotNull);
      expect(QColors.infoDark, isNotNull);
    });
  });

  group('QColors color values', () {
    test('pureWhite is equivalent to Colors.white', () {
      expect(QColors.pureWhite, Colors.white);
    });

    test('pureBlack is equivalent to Colors.black', () {
      expect(QColors.pureBlack, Colors.black);
    });

    test('flameOrange has expected value', () {
      expect(QColors.flameOrange, const Color(0xFFE64A19));
    });

    test('deepForest has expected value', () {
      expect(QColors.deepForest, const Color(0xFF1A4B3D));
    });

    test('sproutGreen has expected value', () {
      expect(QColors.sproutGreen, const Color(0xFF4CAF50));
    });

    test('warmBronze has expected value', () {
      expect(QColors.warmBronze, const Color(0xFFA67C00));
    });

    test('offWhite has expected value', () {
      expect(QColors.offWhite, const Color(0xFFFAFAFA));
    });

    test('lightGray has expected value', () {
      expect(QColors.lightGray, const Color(0xFFF5F5F5));
    });

    test('mediumGray has expected value', () {
      expect(QColors.mediumGray, const Color(0xFF9E9E9E));
    });

    test('darkGray has expected value', () {
      expect(QColors.darkGray, const Color(0xFF616161));
    });

    test('charcoal has expected value', () {
      expect(QColors.charcoal, const Color(0xFF424242));
    });

    test('nearBlack has expected value', () {
      expect(QColors.nearBlack, const Color(0xFF212121));
    });
  });

  group('QColors gradients', () {
    test('gradient colors are defined', () {
      expect(QColors.flameGradient.colors, isNotNull);
      expect(QColors.forestGradient.colors, isNotNull);
      expect(QColors.yinYangGradient.colors, isNotNull);
      expect(QColors.sproutGradient.colors, isNotNull);
    });

    test('flameGradient uses flameOrange and flameOrangeLight', () {
      expect(
        QColors.flameGradient.colors,
        [QColors.flameOrange, QColors.flameOrangeLight],
      );
    });

    test('forestGradient uses deepForestDark and deepForestLight', () {
      expect(
        QColors.forestGradient.colors,
        [QColors.deepForestDark, QColors.deepForestLight],
      );
    });

    test('yinYangGradient uses flameOrange and deepForest', () {
      expect(
        QColors.yinYangGradient.colors,
        [QColors.flameOrange, QColors.deepForest],
      );
    });

    test('sproutGradient uses flameOrangeLight and sproutGreen', () {
      expect(
        QColors.sproutGradient.colors,
        [QColors.flameOrangeLight, QColors.sproutGreen],
      );
    });
  });

  group('QColors HSL utilities', () {
    test('fromHSL creates correct color for pure white', () {
      final white = QColors.fromHSL(0, 0, 100);
      expect(white, Colors.white);
    });

    test('fromHSL creates correct color for pure black', () {
      final black = QColors.fromHSL(0, 0, 0);
      expect(black, Colors.black);
    });

    test('toHSL returns map with h, s, l keys', () {
      final hsl = QColors.toHSL(QColors.flameOrange);
      expect(hsl, contains('h'));
      expect(hsl, contains('s'));
      expect(hsl, contains('l'));
    });

    test('toHSL round-trip is consistent for pure white', () {
      final hsl = QColors.toHSL(Colors.white);
      final reconstructed = QColors.fromHSL(hsl['h']!, hsl['s']!, hsl['l']!);
      expect(reconstructed, Colors.white);
    });

    test('adjustLightness changes lightness', () {
      final lighter = QColors.adjustLightness(QColors.flameOrange, 20);
      final hsl = QColors.toHSL(lighter);
      final originalHsl = QColors.toHSL(QColors.flameOrange);
      expect(hsl['l']!, greaterThan(originalHsl['l']!));
    });

    test('adjustSaturation changes saturation', () {
      final moreSaturated = QColors.adjustSaturation(QColors.deepForest, 10);
      final hsl = QColors.toHSL(moreSaturated);
      final originalHsl = QColors.toHSL(QColors.deepForest);
      expect(hsl['s']!, greaterThan(originalHsl['s']!));
    });

    test('isBrandColor returns true for brand colors', () {
      expect(QColors.isBrandColor(QColors.flameOrange), isTrue);
      expect(QColors.isBrandColor(QColors.deepForest), isTrue);
      expect(QColors.isBrandColor(QColors.sproutGreen), isTrue);
      expect(QColors.isBrandColor(QColors.warmBronze), isTrue);
    });

    test('isBrandColor returns false for non-brand colors', () {
      expect(QColors.isBrandColor(Colors.pink), isFalse);
      expect(QColors.isBrandColor(Colors.cyan), isFalse);
    });

    test('getHSLString returns formatted string', () {
      final hslString = QColors.getHSLString(QColors.flameOrange);
      expect(hslString, startsWith('HSL('));
      expect(hslString, contains('\u00B0'));
    });

    test('createMaterialColor returns a MaterialColor', () {
      final materialColor = QColors.createMaterialColor(QColors.flameOrange);
      expect(materialColor, isA<MaterialColor>());
    });
  });
}
