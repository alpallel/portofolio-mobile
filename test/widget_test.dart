import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/main.dart';
import 'package:myportofolio_mobile/screens/login_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

void main() {
  testWidgets('MyApp renders home page with portfolio info and 5 menu cards', (
    WidgetTester tester,
  ) async {
    final mockClient = MockClient((_) async => http.Response('[]', 200));

    await tester.pumpWidget(MyApp(apiClient: ApiClient(client: mockClient)));

    expect(find.text('MyPortfolio'), findsOneWidget);
    expect(find.text('Selamat datang di MyPortfolio Mobile!'), findsOneWidget);
    expect(find.text('Lihat Proyek'), findsOneWidget);
    expect(find.text('Lihat Pengalaman'), findsOneWidget);
    expect(find.text('Tambah Proyek'), findsOneWidget);
    expect(find.text('Tambah Pengalaman'), findsOneWidget);
    expect(find.text('Logout'), findsOneWidget);
  });

  testWidgets(
    'Lihat Pengalaman loads public experiences and opens detail screen',
    (WidgetTester tester) async {
      final mockClient = MockClient((request) async {
        if (request.url.path == '/api/v1/experiences/') {
          return http.Response(
            jsonEncode([
              {
                'id': 'exp-1',
                'title': 'Mobile Developer Intern',
                'description': 'Developed Flutter features for portfolio app.',
                'category': 'internship',
                'category_display': 'Internship',
                'organization': 'Fasilkom UI',
                'started_at_string': '2026-06-01',
                'ended_at_string': '',
                'is_ongoing': true,
                'likes_count': 4,
              },
            ]),
            200,
          );
        }
        return http.Response('[]', 200);
      });

      await tester.pumpWidget(
        MyApp(
          apiClient: ApiClient(
            client: mockClient,
            baseUrl: 'http://localhost:8000',
          ),
        ),
      );

      await tester.tap(find.text('Lihat Pengalaman'));
      await tester.pumpAndSettle();

      expect(find.text('Daftar Pengalaman'), findsOneWidget);
      expect(find.text('Mobile Developer Intern'), findsOneWidget);

      await tester.tap(find.text('Mobile Developer Intern'));
      await tester.pumpAndSettle();

      expect(
        find.text('Developed Flutter features for portfolio app.'),
        findsOneWidget,
      );
      expect(find.text('Fasilkom UI'), findsOneWidget);
      expect(find.text('4 Likes'), findsOneWidget);
    },
  );

  testWidgets(
    'Tambah Pengalaman redirects to LoginScreen when unauthenticated',
    (WidgetTester tester) async {
      final mockClient = MockClient((_) async => http.Response('[]', 200));

      await tester.pumpWidget(MyApp(apiClient: ApiClient(client: mockClient)));

      await tester.ensureVisible(find.text('Tambah Pengalaman'));
      await tester.tap(find.text('Tambah Pengalaman'));
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.text('Login'), findsWidgets);
      expect(find.text('Username'), findsWidgets);
      expect(find.text('Password'), findsWidgets);
    },
  );
}
