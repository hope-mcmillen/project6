import 'dart:ui' as ui;

import 'package:fitcheck_ai/core/data/models.dart';
import 'package:fitcheck_ai/features/outfit_card/outfit_card.dart';
import 'package:fitcheck_ai/features/outfit_card/outfit_card_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

ClothingItem cardItem(
  String id, {
  String color = 'black',
  String category = 'top',
  String? photoPath,
}) => ClothingItem(
  id: id,
  photoPath: photoPath ?? '/missing/$id.jpg',
  tags: ClothingTags(
    category: category,
    color: color,
    pattern: 'solid',
    formality: 'casual',
    season: 'all',
  ),
  createdAt: DateTime(2026, 11, 1),
);

Outfit cardOutfit({
  String occasion = 'Date night',
  String reason = 'Dark layers keep it sharp without trying too hard.',
  List<String> itemIds = const [],
}) => Outfit(
  id: 'outfit-1',
  itemIds: itemIds,
  reason: reason,
  occasion: occasion,
  createdAt: DateTime(2026, 11, 29),
);

Future<void> pumpCard(
  WidgetTester tester,
  Widget card, {
  Brightness brightness = Brightness.light,
  double textScale = 1,
}) async {
  tester.view.physicalSize = const Size(600, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(brightness: brightness),
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: Scaffold(body: Center(child: card)),
      ),
    ),
  );
  await tester.pump();
}

/// Lets real photo file reads finish, then paints what they produced.
Future<void> settlePhotos(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
  }
}

void main() {
  final shoes = cardItem('shoes', category: 'shoes');
  final jeans = cardItem('jeans', color: 'blue', category: 'bottom');
  final tee = cardItem('tee', color: 'white');

  testWidgets('shows the headline, occasion, reason and every piece', (
    tester,
  ) async {
    await pumpCard(
      tester,
      OutfitCard(outfit: cardOutfit(), items: [tee, jeans, shoes]),
    );

    expect(find.text('FOUND MY '), findsOneWidget);
    expect(find.text('FIT'), findsOneWidget);
    expect(find.text('Date night'), findsOneWidget);
    expect(find.textContaining('Dark layers'), findsOneWidget);
    expect(find.text('white top'), findsOneWidget);
    expect(find.text('blue bottom'), findsOneWidget);
    expect(find.text('black shoes'), findsOneWidget);
    expect(find.text('AI\nPICK'), findsOneWidget);
    expect(tester.getSize(find.byType(OutfitCard)), OutfitCard.size);
  });

  testWidgets('describes the whole card to screen readers', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpCard(
      tester,
      OutfitCard(outfit: cardOutfit(), items: [tee, shoes]),
    );

    expect(
      find.bySemanticsLabel(
        'Outfit card for Date night: white top, black shoes',
      ),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('shows a placeholder icon when a photo file is missing', (
    tester,
  ) async {
    // A path no other test uses, so no earlier load is cached for it.
    final missing = cardItem('gone', photoPath: '/missing/placeholder.jpg');
    await pumpCard(tester, OutfitCard(outfit: cardOutfit(), items: [missing]));
    await settlePhotos(tester);

    expect(find.byIcon(Icons.checkroom), findsOneWidget);
  });

  for (final count in [0, 1, 2, 3, 4, 5, 6]) {
    testWidgets('lays out $count pieces without overflowing', (tester) async {
      final items = [for (var i = 0; i < count; i++) cardItem('item-$i')];
      await pumpCard(tester, OutfitCard(outfit: cardOutfit(), items: items));

      expect(tester.takeException(), isNull);
      expect(find.text('black top'), findsNWidgets(count));
    });
  }

  testWidgets('shows at most ${OutfitCard.maxItems} pieces', (tester) async {
    final items = [for (var i = 0; i < 9; i++) cardItem('item-$i')];
    await pumpCard(tester, OutfitCard(outfit: cardOutfit(), items: items));

    expect(find.text('black top'), findsNWidgets(OutfitCard.maxItems));
  });

  testWidgets('keeps its size with long text, dark mode and large text', (
    tester,
  ) async {
    await pumpCard(
      tester,
      OutfitCard(
        outfit: cardOutfit(
          occasion: 'Job interview at a downtown architecture firm',
          reason: List.filled(12, 'A long reason about the outfit.').join(' '),
        ),
        items: [tee, jeans, shoes],
      ),
      brightness: Brightness.dark,
      textScale: 2,
    );

    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(OutfitCard)), OutfitCard.size);
  });

  testWidgets('leaves out the occasion pill and reason when they are empty', (
    tester,
  ) async {
    await pumpCard(
      tester,
      OutfitCard(
        outfit: cardOutfit(occasion: ' ', reason: ''),
        items: [tee],
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Picked from my own closet'), findsOneWidget);
  });

  group('outfitShareText', () {
    test('names the occasion in lower case', () {
      expect(
        outfitShareText(cardOutfit(occasion: 'Date Night')),
        'My date night outfit, picked from my own closet with FitCheck AI.',
      );
    });

    test('reads naturally without an occasion', () {
      expect(
        outfitShareText(cardOutfit(occasion: '')),
        'My outfit, picked from my own closet with FitCheck AI.',
      );
    });
  });

  group('captureOutfitCard', () {
    testWidgets('produces a 1080 × 1350 PNG with real photos', (tester) async {
      final items = [
        cardItem('tee', photoPath: 'assets/sample_closet/white_tee.png'),
        cardItem(
          'jeans',
          color: 'blue',
          category: 'bottom',
          photoPath: 'assets/sample_closet/blue_jeans.png',
        ),
      ];
      // Decode the photos in real time before the card is built. Loads that
      // start inside a test frame run on the fake clock and never finish.
      await pumpCard(tester, const SizedBox());
      final appContext = tester.element(find.byType(Scaffold));
      await tester.runAsync(
        () => Future.wait([
          for (final item in items)
            precacheImage(OutfitCard.photoFor(item), appContext),
        ]),
      );
      final key = GlobalKey();
      await pumpCard(
        tester,
        RepaintBoundary(
          key: key,
          child: OutfitCard(outfit: cardOutfit(), items: items),
        ),
      );
      final context = tester.element(find.byType(OutfitCard));
      expect(find.byIcon(Icons.checkroom), findsNothing);

      final png = await tester.runAsync(
        () => captureOutfitCard(context, key, items),
      );
      final size = await tester.runAsync(() async {
        final codec = await ui.instantiateImageCodec(png!);
        final frame = await codec.getNextFrame();
        return Size(
          frame.image.width.toDouble(),
          frame.image.height.toDouble(),
        );
      });

      expect(png!.sublist(1, 4), 'PNG'.codeUnits);
      expect(size, const Size(1080, 1350));
    });

    testWidgets('fails clearly when the card is not on screen', (tester) async {
      await pumpCard(tester, const SizedBox());
      final context = tester.element(find.byType(Scaffold));

      await expectLater(
        captureOutfitCard(context, GlobalKey(), const []),
        throwsA(isA<OutfitCardCaptureException>()),
      );
    });
  });
}
