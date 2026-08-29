// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:gramudyam/main.dart';
import 'package:gramudyam/providers/business_plan_provider.dart';
import 'package:gramudyam/providers/locale_provider.dart';
import 'package:gramudyam/services/api_client.dart';
import 'package:gramudyam/services/voice_service.dart';

void main() {
  testWidgets('GramUdyam app renders the welcome screen', (WidgetTester tester) async {
    final localeProvider = LocaleProvider();
    final businessPlan = BusinessPlanProvider();
    final apiClient = ApiClient(baseUrl: kDefaultApiBaseUrl);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: localeProvider),
          ChangeNotifierProvider.value(value: businessPlan),
          Provider.value(value: apiClient),
          ChangeNotifierProvider(create: (_) => VoiceService(apiClient: apiClient)),
        ],
        child: const GramUdyamApp(),
      ),
    );

    expect(find.text('GramUdyam'), findsOneWidget);
    expect(find.text('Choose your language'), findsOneWidget);
  });
}
