import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_app/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Weatherly app launches successfully', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const WeatherlyApp());

    await tester.pumpAndSettle();

    expect(find.text('Welcome to Weatherly'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
  });
}
