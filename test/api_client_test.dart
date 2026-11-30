import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/models/project.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';

void main() {
  group('Model JSON serialization', () {
    test('Experience.fromJson handles snake_case fields and null defaults', () {
      final experience = Experience.fromJson({
        'id': 'exp-uuid-1',
        'title': 'Software Engineer Intern',
        'description': 'Built REST APIs and mobile screens.',
        'category': 'internship',
        'category_display': 'Internship',
        'thumbnail': null,
        'organization': null,
        'started_at_string': '2026-06-01',
        'ended_at_string': null,
        'is_ongoing': true,
        'likes_count': 3,
        'is_liked': false,
        'liked_by_names': 'alice, bob',
      });

      expect(experience.id, 'exp-uuid-1');
      expect(experience.title, 'Software Engineer Intern');
      expect(experience.category, 'internship');
      expect(experience.categoryDisplay, 'Internship');
      expect(experience.thumbnail, '');
      expect(experience.organization, '');
      expect(experience.startedAtString, '2026-06-01');
      expect(experience.endedAtString, '');
      expect(experience.isOngoing, isTrue);
      expect(experience.likesCount, 3);
      expect(experience.likedByNames, 'alice, bob');
    });

    test('Experience.toJson uses snake_case and excludes read-only fields', () {
      const experience = Experience(
        id: 'server-id-ignored',
        title: 'Teaching Assistant',
        description: 'Assisted PBP lab sessions.',
        category: 'part-time',
        categoryDisplay: 'Part-Time',
        organization: 'Fasilkom UI',
        startedAtString: '2026-09-01',
        endedAtString: '2026-12-20',
        thumbnail: 'https://example.com/thumb.png',
        isOngoing: false,
        likesCount: 10,
      );

      final json = experience.toJson();

      expect(json, {
        'title': 'Teaching Assistant',
        'description': 'Assisted PBP lab sessions.',
        'category': 'part-time',
        'thumbnail': 'https://example.com/thumb.png',
        'organization': 'Fasilkom UI',
        'started_at_string': '2026-09-01',
        'ended_at_string': '2026-12-20',
      });
      expect(json.containsKey('id'), isFalse);
      expect(json.containsKey('category_display'), isFalse);
      expect(json.containsKey('is_ongoing'), isFalse);
      expect(json.containsKey('likes_count'), isFalse);
    });

    test('Project.fromJson and toJson match DRF ProjectSerializer schema', () {
      final project = Project.fromJson({
        'id': 'proj-uuid-1',
        'title': 'MyPortfolio',
        'description': 'Mobile portfolio app',
        'tech_stack': 'Flutter, Django',
        'link': 'https://github.com/alpallel/portofolio-mobile',
        'thumbnail': null,
        'star_count': 5,
        'is_starred': true,
        'starred_by_names': 'alpallel',
      });

      expect(project.id, 'proj-uuid-1');
      expect(project.techStack, 'Flutter, Django');
      expect(project.thumbnail, '');
      expect(project.starCount, 5);

      final json = project.toJson();
      expect(json.containsKey('id'), isFalse);
      expect(json.containsKey('star_count'), isFalse);
      expect(json['tech_stack'], 'Flutter, Django');
      expect(json['link'], 'https://github.com/alpallel/portofolio-mobile');
    });
  });

  group('ApiClient with MockClient', () {
    test('getExperiences fetches and decodes public experience list', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/v1/experiences/');
        expect(request.headers['Accept'], 'application/json');

        return http.Response(
          jsonEncode([
            {
              'id': '1111',
              'title': 'Backend Intern',
              'description': 'Worked on DRF endpoints.',
              'category': 'internship',
              'category_display': 'Internship',
              'organization': 'Tech Corp',
              'started_at_string': '2026-01-10',
              'ended_at_string': '',
              'is_ongoing': true,
              'likes_count': 2,
            },
          ]),
          200,
        );
      });

      final apiClient = ApiClient(
        client: mockClient,
        baseUrl: 'http://localhost:8000',
      );
      final experiences = await apiClient.getExperiences();

      expect(experiences, hasLength(1));
      expect(experiences.first.id, '1111');
      expect(experiences.first.title, 'Backend Intern');
      expect(experiences.first.isOngoing, isTrue);
    });

    test(
      'createExperience sends token header and snake_case JSON body',
      () async {
        final mockClient = MockClient((request) async {
          expect(request.method, 'POST');
          expect(request.url.path, '/api/v1/experiences/');
          expect(request.headers['Authorization'], 'Token secret-token');
          expect(request.headers['Content-Type'], contains('application/json'));

          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['title'], 'Research Assistant');
          expect(body['started_at_string'], '2026-02-01');
          expect(body.containsKey('id'), isFalse);

          return http.Response(
            jsonEncode({
              'id': 'generated-uuid',
              ...body,
              'category_display': 'Research',
              'is_ongoing': true,
              'likes_count': 0,
            }),
            201,
          );
        });

        final apiClient = ApiClient(
          client: mockClient,
          baseUrl: 'http://localhost:8000',
        );
        final created = await apiClient.createExperience(
          const Experience(
            title: 'Research Assistant',
            description: 'Explored mobile architectures.',
            category: 'research',
            organization: 'Lab UI',
            startedAtString: '2026-02-01',
          ),
          token: 'secret-token',
        );

        expect(created.id, 'generated-uuid');
        expect(created.categoryDisplay, 'Research');
      },
    );

    test(
      'deleteExperience sends authenticated DELETE and accepts 204',
      () async {
        final mockClient = MockClient((request) async {
          expect(request.method, 'DELETE');
          expect(request.url.path, '/api/v1/experiences/exp-123/');
          expect(request.headers['Authorization'], 'Token secret-token');
          return http.Response('', 204);
        });

        final apiClient = ApiClient(
          client: mockClient,
          baseUrl: 'http://localhost:8000',
        );
        await expectLater(
          apiClient.deleteExperience('exp-123', token: 'secret-token'),
          completes,
        );
      },
    );

    test(
      'throws ApiException on non-2xx responses instead of returning null',
      () async {
        final mockClient = MockClient((request) async {
          return http.Response('{"detail": "Invalid token."}', 401);
        });

        final apiClient = ApiClient(
          client: mockClient,
          baseUrl: 'http://localhost:8000',
        );

        await expectLater(
          apiClient.createExperience(
            const Experience(
              title: 'Unauthorized Entry',
              description: 'Should fail with 401.',
            ),
            token: 'expired-token',
          ),
          throwsA(
            isA<ApiException>().having((e) => e.statusCode, 'statusCode', 401),
          ),
        );
      },
    );

    test('obtainToken and logout interact with DRF auth endpoints', () async {
      final mockClient = MockClient((request) async {
        if (request.url.path == '/api/v1/auth/token/') {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['username'], 'admin');
          expect(body['password'], 'pass123');
          return http.Response(jsonEncode({'token': 'abc-token'}), 200);
        }
        if (request.url.path == '/api/v1/auth/logout/') {
          expect(request.headers['Authorization'], 'Token abc-token');
          return http.Response('', 204);
        }
        return http.Response('Not found', 404);
      });

      final apiClient = ApiClient(
        client: mockClient,
        baseUrl: 'http://localhost:8000',
      );
      final token = await apiClient.obtainToken('admin', 'pass123');
      expect(token, 'abc-token');

      await expectLater(apiClient.logout(token: token), completes);
    });
  });

  group('AuthState', () {
    test(
      'login sets token and logout clears local token even on 401',
      () async {
        final mockClient = MockClient((request) async {
          if (request.url.path == '/api/v1/auth/token/') {
            return http.Response(jsonEncode({'token': 'live-token'}), 200);
          }
          if (request.url.path == '/api/v1/auth/logout/') {
            return http.Response('{"detail": "Invalid token."}', 401);
          }
          return http.Response('', 404);
        });

        final authState = AuthState(
          ApiClient(client: mockClient, baseUrl: 'http://localhost:8000'),
        );

        expect(authState.isLoggedIn, isFalse);

        await authState.login('admin', 'password');
        expect(authState.isLoggedIn, isTrue);
        expect(authState.token, 'live-token');

        await authState.logout();
        expect(authState.isLoggedIn, isFalse);
        expect(authState.token, isNull);
      },
    );
  });
}
