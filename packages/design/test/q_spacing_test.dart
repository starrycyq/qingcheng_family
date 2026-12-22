import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:design/design.dart';

void main() {
  group('QSpacing', () {
    test('basic spacing values are correct', () {
      expect(QSpacing.xxs, 4.0);
      expect(QSpacing.xs, 8.0);
      expect(QSpacing.sm, 12.0);
      expect(QSpacing.md, 16.0);
      expect(QSpacing.lg, 24.0);
      expect(QSpacing.xl, 32.0);
      expect(QSpacing.xxl, 48.0);
      expect(QSpacing.xxxl, 64.0);
    });

    test('pagePadding uses md (16.0)', () {
      expect(QSpacing.pagePadding, EdgeInsets.all(QSpacing.md));
      expect(QSpacing.pagePadding, EdgeInsets.all(16.0));
    });

    test('pagePaddingTablet uses 20', () {
      expect(QSpacing.pagePaddingTablet, EdgeInsets.all(20));
    });

    test('pagePaddingDesktop uses xl (32.0)', () {
      expect(QSpacing.pagePaddingDesktop, EdgeInsets.all(QSpacing.xl));
      expect(QSpacing.pagePaddingDesktop, EdgeInsets.all(32.0));
    });

    test('cardPadding uses sm (12.0)', () {
      expect(QSpacing.cardPadding, EdgeInsets.all(QSpacing.sm));
      expect(QSpacing.cardPadding, EdgeInsets.all(12.0));
    });

    test('buttonPadding uses horizontal md, vertical sm', () {
      expect(
        QSpacing.buttonPadding,
        EdgeInsets.symmetric(horizontal: QSpacing.md, vertical: QSpacing.sm),
      );
    });

    test('inputPadding uses horizontal sm, vertical xs', () {
      expect(
        QSpacing.inputPadding,
        EdgeInsets.symmetric(horizontal: QSpacing.sm, vertical: QSpacing.xs),
      );
    });

    test('listItemPadding uses sm (12.0)', () {
      expect(QSpacing.listItemPadding, EdgeInsets.all(QSpacing.sm));
    });

    test('symmetricH returns correct horizontal EdgeInsets', () {
      expect(QSpacing.symmetricH(), EdgeInsets.symmetric(horizontal: QSpacing.sm));
      expect(QSpacing.symmetricH(value: 20.0), EdgeInsets.symmetric(horizontal: 20.0));
    });

    test('symmetricV returns correct vertical EdgeInsets', () {
      expect(QSpacing.symmetricV(), EdgeInsets.symmetric(vertical: QSpacing.sm));
      expect(QSpacing.symmetricV(value: 24.0), EdgeInsets.symmetric(vertical: 24.0));
    });

    test('symmetric returns correct EdgeInsets', () {
      expect(
        QSpacing.symmetric(),
        EdgeInsets.symmetric(horizontal: QSpacing.sm, vertical: QSpacing.sm),
      );
      expect(
        QSpacing.symmetric(h: 20.0, v: 10.0),
        EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
      );
    });

    test('convenience spacing constants', () {
      expect(QSpacing.listItemHeight, 56.0);
      expect(QSpacing.gridSpacing, QSpacing.md);
      expect(QSpacing.gridSpacing, 16.0);
    });
  });

  group('QRadii', () {
    test('basic radius values are correct', () {
      expect(QRadii.none, 0.0);
      expect(QRadii.xs, 4.0);
      expect(QRadii.sm, 8.0);
      expect(QRadii.md, 12.0);
      expect(QRadii.lg, 16.0);
      expect(QRadii.xl, 20.0);
      expect(QRadii.xxl, 28.0);
      expect(QRadii.full, 9999.0);
    });

    test('noneRadius is BorderRadius.zero', () {
      expect(QRadii.noneRadius, BorderRadius.zero);
    });

    test('xsRadius uses xs (4.0)', () {
      expect(QRadii.xsRadius, BorderRadius.all(Radius.circular(QRadii.xs)));
      expect(QRadii.xsRadius, BorderRadius.all(Radius.circular(4.0)));
    });

    test('smRadius uses sm (8.0)', () {
      expect(QRadii.smRadius, BorderRadius.all(Radius.circular(QRadii.sm)));
      expect(QRadii.smRadius, BorderRadius.all(Radius.circular(8.0)));
    });

    test('mdRadius uses md (12.0)', () {
      expect(QRadii.mdRadius, BorderRadius.all(Radius.circular(QRadii.md)));
      expect(QRadii.mdRadius, BorderRadius.all(Radius.circular(12.0)));
    });

    test('lgRadius uses lg (16.0)', () {
      expect(QRadii.lgRadius, BorderRadius.all(Radius.circular(QRadii.lg)));
      expect(QRadii.lgRadius, BorderRadius.all(Radius.circular(16.0)));
    });

    test('xlRadius uses xl (20.0)', () {
      expect(QRadii.xlRadius, BorderRadius.all(Radius.circular(QRadii.xl)));
      expect(QRadii.xlRadius, BorderRadius.all(Radius.circular(20.0)));
    });

    test('xxlRadius uses xxl (28.0)', () {
      expect(QRadii.xxlRadius, BorderRadius.all(Radius.circular(QRadii.xxl)));
      expect(QRadii.xxlRadius, BorderRadius.all(Radius.circular(28.0)));
    });

    test('fullRadius uses full (9999.0)', () {
      expect(QRadii.fullRadius, BorderRadius.all(Radius.circular(QRadii.full)));
      expect(QRadii.fullRadius, BorderRadius.all(Radius.circular(9999.0)));
    });

    test('buttonRadius defaults to sm', () {
      expect(QRadii.buttonRadius(), BorderRadius.circular(QRadii.sm));
    });

    test('buttonRadius uses custom value', () {
      expect(QRadii.buttonRadius(value: 12.0), BorderRadius.circular(12.0));
    });

    test('cardRadius defaults to md', () {
      expect(QRadii.cardRadius(), BorderRadius.circular(QRadii.md));
    });

    test('inputRadius defaults to sm', () {
      expect(QRadii.inputRadius(), BorderRadius.circular(QRadii.sm));
    });

    test('dialogRadius defaults to md', () {
      expect(QRadii.dialogRadius(), BorderRadius.circular(QRadii.md));
    });

    test('bottomSheetRadius defaults to xl with vertical top', () {
      expect(
        QRadii.bottomSheetRadius(),
        BorderRadius.vertical(top: Radius.circular(QRadii.xl)),
      );
    });

    test('circularRadius defaults to full', () {
      expect(QRadii.circularRadius(), BorderRadius.circular(QRadii.full));
    });

    test('series A constants are correct', () {
      expect(QRadii.seriesAButton, QRadii.sm);
      expect(QRadii.seriesACard, QRadii.md);
      expect(QRadii.seriesAInput, QRadii.sm);
    });

    test('series B constants are correct', () {
      expect(QRadii.seriesBButton, QRadii.sm);
      expect(QRadii.seriesBCard, QRadii.md);
      expect(QRadii.seriesBInput, QRadii.sm);
    });

    test('series C constants are correct', () {
      expect(QRadii.seriesCButton, QRadii.md);
      expect(QRadii.seriesCCard, QRadii.lg);
      expect(QRadii.seriesCInput, QRadii.md);
    });
  });
}
