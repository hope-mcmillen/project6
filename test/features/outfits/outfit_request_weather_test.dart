import 'package:fitcheck_ai/core/ai/fake_ai_service.dart';
import 'package:fitcheck_ai/core/data/models.dart';
import 'package:fitcheck_ai/core/weather/fake_weather_service.dart';
import 'package:fitcheck_ai/features/outfits/outfit_request_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> pumpPlanner(
  WidgetTester tester,
  FakeWeatherService weather, {
  WeatherCoordinates? location = (latitude: 30.45, longitude: -91.19),
}) async {
  tester.view.physicalSize = const Size(600, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: OutfitRequestScreen(
        loadCloset: () async => const [],
        ai: FakeAiService(),
        weatherService: weather,
        locate: () async => location,
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

void main() {
  group('WeatherSummary in Fahrenheit', () {
    test('converts and rounds for display', () {
      const mild = WeatherSummary(temperatureC: 22, rainChancePercent: 0);
      const freezing = WeatherSummary(temperatureC: 0, rainChancePercent: 0);
      const cold = WeatherSummary(temperatureC: -8.3, rainChancePercent: 0);

      expect(mild.temperatureF, closeTo(71.6, 0.001));
      expect(mild.temperatureLabel, '72°F');
      expect(freezing.temperatureLabel, '32°F');
      expect(cold.temperatureLabel, '17°F');
    });
  });

  testWidgets('shows the weather in Fahrenheit, never Celsius', (tester) async {
    await pumpPlanner(tester, const FakeWeatherService());

    expect(find.text('72°F'), findsOneWidget);
    expect(find.text('10% chance of rain'), findsOneWidget);
    expect(find.text('Sample city'), findsOneWidget);
    expect(find.textContaining('°C'), findsNothing);
    expect(find.byIcon(Icons.wb_sunny_outlined), findsOneWidget);
  });

  testWidgets('a likely-rain forecast shows an umbrella', (tester) async {
    await pumpPlanner(
      tester,
      const FakeWeatherService(
        weather: WeatherSummary(
          temperatureC: 12,
          rainChancePercent: 80,
          locationLabel: 'Baton Rouge, Louisiana, United States',
        ),
      ),
    );

    expect(find.text('54°F'), findsOneWidget);
    expect(find.byIcon(Icons.umbrella_outlined), findsOneWidget);
  });

  testWidgets('checking a city closes the keyboard and shows its weather', (
    tester,
  ) async {
    await pumpPlanner(tester, const FakeWeatherService(), location: null);
    expect(find.textContaining('Location is unavailable'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Baton Rouge, LA');
    expect(tester.testTextInput.isVisible, isTrue);
    await tester.tap(find.text('Check city weather'));
    await tester.pump();
    await tester.pump();

    expect(tester.testTextInput.isVisible, isFalse);
    expect(find.text('72°F'), findsOneWidget);
    expect(find.textContaining('Location is unavailable'), findsNothing);
  });
}
