import 'dart:async';

import 'package:fitcheck_ai/core/data/models.dart';
import 'package:fitcheck_ai/features/outfit_card/outfit_card.dart';
import 'package:fitcheck_ai/features/outfit_card/outfit_card_image.dart';
import 'package:fitcheck_ai/features/outfit_card/share_outfit_screen.dart';
import 'package:fitcheck_ai/features/outfits/outfit_results_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'outfit_card_test.dart' show cardItem, cardOutfit;

/// Records what the screen hands to the share sheet.
class FakeShare {
  final List<({Uint8List png, String text, Rect? origin})> calls = [];
  Object? error;
  Completer<void>? hold;

  Future<void> call(Uint8List png, {required String text, Rect? origin}) async {
    calls.add((png: png, text: text, origin: origin));
    if (hold case final hold?) await hold.future;
    if (error case final error?) throw error;
  }
}

void main() {
  final png = Uint8List.fromList([1, 2, 3]);
  final tee = cardItem('tee', color: 'white');
  final shoes = cardItem('shoes', category: 'shoes');
  final outfit = cardOutfit(itemIds: const ['tee', 'shoes']);
  late FakeShare share;
  late List<List<ClothingItem>> captured;

  setUp(() {
    share = FakeShare();
    captured = [];
  });

  Future<Uint8List> fakeCapture(
    BuildContext context,
    GlobalKey key,
    List<ClothingItem> items,
  ) async {
    expect(key.currentContext, isNotNull, reason: 'card must be on screen');
    captured.add(items);
    return png;
  }

  Future<void> pumpScreen(
    WidgetTester tester, {
    CaptureOutfitCard? capture,
  }) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: ShareOutfitScreen(
          outfit: outfit,
          items: [tee, shoes],
          capture: capture ?? fakeCapture,
          share: share.call,
        ),
      ),
    );
  }

  testWidgets('previews the card above one share button', (tester) async {
    await pumpScreen(tester);

    expect(find.byType(OutfitCard), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Share image'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('captures the card and shares it with a caption', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.text('Share image'));
    await tester.pumpAndSettle();

    expect(captured.single.map((item) => item.id), ['tee', 'shoes']);
    final call = share.calls.single;
    expect(call.png, png);
    expect(call.text, outfitShareText(outfit));
    expect(call.origin, isNotNull);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('blocks a second tap while the share sheet is opening', (
    tester,
  ) async {
    share.hold = Completer<void>();
    await pumpScreen(tester);

    await tester.tap(find.text('Share image'));
    await tester.pump();

    expect(find.text('Preparing image…'), findsOneWidget);
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);

    share.hold!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Share image'), findsOneWidget);
    expect(share.calls, hasLength(1));
  });

  testWidgets('says so when the image cannot be created', (tester) async {
    await pumpScreen(
      tester,
      capture: (_, _, _) async =>
          throw const OutfitCardCaptureException('not on screen'),
    );

    await tester.tap(find.text('Share image'));
    await tester.pump();

    expect(share.calls, isEmpty);
    expect(
      find.text("Couldn't create the outfit image. Please try again."),
      findsOneWidget,
    );
    expect(find.text('Share image'), findsOneWidget);
  });

  testWidgets('says so when the share sheet fails to open', (tester) async {
    share.error = PlatformException(code: 'share_failed');
    await pumpScreen(tester);

    await tester.tap(find.text('Share image'));
    await tester.pump();

    expect(
      find.text("Couldn't create the outfit image. Please try again."),
      findsOneWidget,
    );
  });

  group('outfit results', () {
    Future<void> pumpResults(WidgetTester tester, List<Outfit> outfits) async {
      tester.view.physicalSize = const Size(400, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: OutfitResultsScreen(outfits: outfits, closet: [tee, shoes]),
        ),
      );
    }

    testWidgets('opens the share preview for the chosen outfit', (
      tester,
    ) async {
      await pumpResults(tester, [outfit]);

      await tester.tap(find.byTooltip('Share outfit 1'));
      await tester.pumpAndSettle();

      expect(find.byType(ShareOutfitScreen), findsOneWidget);
      final card = tester.widget<OutfitCard>(find.byType(OutfitCard));
      expect(card.items.map((item) => item.id), ['tee', 'shoes']);
    });

    testWidgets('hides sharing for an outfit with no pieces in the closet', (
      tester,
    ) async {
      await pumpResults(tester, [
        cardOutfit(itemIds: const ['gone']),
      ]);

      expect(find.byTooltip('Share outfit 1'), findsNothing);
    });
  });
}
