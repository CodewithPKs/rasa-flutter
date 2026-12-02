import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/app/api/api_response.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/services/networking/endpoints.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/features/reviews/data/datasources/reviews_remote_data_source.dart';
import 'package:rasa/features/reviews/data/models/review_models.dart';
import 'package:rasa/features/reviews/data/repositories/reviews_repository_impl.dart';
import 'package:rasa/features/reviews/domain/entities/review_entities.dart';
import 'package:rasa/features/reviews/domain/repositories/reviews_repository.dart';
import 'package:rasa/features/reviews/domain/usecases/reviews_usecases.dart';
import 'package:rasa/features/reviews/presentation/rate/bloc/rate_bloc.dart';
import 'package:rasa/features/reviews/presentation/rate/widgets/rate_sheet.dart';
import 'package:rasa/features/reviews/presentation/reviews_list/bloc/reviews_bloc.dart';
import 'package:rasa/features/reviews/presentation/reviews_list/pages/reviews_page.dart';
import 'package:rasa/features/reviews/presentation/reviews_list/widgets/reviews_section.dart';

import '../../helpers/fake_networking.dart';
import '../../helpers/fake_reviews.dart';

SuccessResponse _ok(Object data) => SuccessResponse(
  successMessage: '',
  statusCode: '201',
  rawData: {'success': true, 'data': data},
  data: data,
);

void main() {
  group('models round-trip', () {
    test('a spa review with the owner reply', () {
      const json = {
        'id': 'r1',
        'rating': 5,
        'comment': 'Calm place',
        'tags': ['clean', 'skilled'],
        'authorName': 'Priya',
        'createdAt': '2026-12-01T10:00:00.000Z',
        'ownerReply': 'Thank you!',
        'ownerReplyAt': '2026-12-01T12:00:00.000Z',
        'publishedAt': null,
      };
      final e = ReviewModel.fromJson(json).toEntity();
      expect(e.tags, ['clean', 'skilled']);
      expect(ReviewModel.fromEntity(e).toJson(), json);
    });

    test('a page keeps the summary, star counts and top tags', () {
      const json = {
        'items': <Map<String, dynamic>>[],
        'summary': {
          'avg': 4.5,
          'count': 2,
          'stars': {'1': 0, '2': 0, '3': 0, '4': 1, '5': 1},
          'topTags': [
            {'tag': 'clean', 'count': 2},
          ],
        },
        'page': 1,
        'pages': 1,
      };
      final e = ReviewPageModel.fromJson(json).toEntity();
      expect(e.summary.stars, [0, 0, 0, 1, 1]);
      expect(e.hasMore, isFalse);
      expect(ReviewPageModel.fromEntity(e).toJson(), json);
    });

    test('a stay review state with both sides', () {
      const json = {
        'canReview': false,
        'openUntil': '2026-12-14T18:30:00.000Z',
        'mine': {
          'id': 'a',
          'rating': 5,
          'comment': '',
          'tags': <String>[],
          'authorName': 'Me',
          'createdAt': '2026-12-02T10:00:00.000Z',
          'ownerReply': '',
          'ownerReplyAt': null,
          'publishedAt': '2026-12-02T11:00:00.000Z',
        },
        'theirs': null,
      };
      final e = StayReviewStateModel.fromJson(json).toEntity();
      expect(e.mine!.rating, 5);
      expect(StayReviewStateModel.fromEntity(e).toJson(), json);
    });
  });

  group('data source', () {
    late FakeNetworking net;
    late ReviewsRepository repo;
    setUp(() {
      net = FakeNetworking();
      repo = ReviewsRepositoryImpl(
        remote: ReviewsRemoteDataSourceImpl(networking: net),
      );
    });

    test('each kind of review goes to its own address', () async {
      net.response = _ok({'id': 'x', 'rating': 4});
      const draft = ReviewDraft(
        rating: 4,
        comment: '  Nice  ',
        tags: ['clean'],
      );
      await repo.submit(ReviewTarget.spaVisit, 'b1', draft);
      expect(net.lastCall.endpoint, Endpoints.reviewSpaVisit);
      expect(net.lastCall.pathParameters, {'id': 'b1'});
      expect(net.lastCall.data, {
        'rating': 4,
        'comment': 'Nice',
        'tags': ['clean'],
      });
      await repo.submit(ReviewTarget.stay, 't1', draft);
      expect(net.lastCall.endpoint, Endpoints.reviewStay);
      await repo.submit(ReviewTarget.guest, 'h1', draft);
      expect(net.lastCall.endpoint, Endpoints.reviewGuest);
    });

    test('the server’s reason comes back as the failure message', () async {
      net.response = const ErrorResponse(
        errorMessage: 'bad',
        errorCode: '400',
        rawData: {
          'success': false,
          'error': {
            'code': 'CONTACT_INFO',
            'message': 'Please leave out phone numbers, emails and links',
          },
        },
        data: null,
      );
      final res = await repo.submit(
        ReviewTarget.spaVisit,
        'b1',
        const ReviewDraft(rating: 3),
      );
      final f = res.getLeft().toNullable();
      expect(f, isA<ServerFailure>());
      expect(f!.message, contains('phone numbers'));
    });

    test('a spa’s reviews are read page by page', () async {
      net.response = _ok({'items': [], 'page': 2, 'pages': 3});
      final res = await repo.placeReviews(ReviewPlace.spa, 's1', page: 2);
      expect(res.getOrElse((_) => const ReviewPage()).hasMore, isTrue);
      expect(net.lastCall.endpoint, Endpoints.spaReviews);
      expect(net.lastCall.queryParameters, {'page': 2, 'limit': 20});
    });
  });

  group('RateBloc', () {
    late FakeReviewsRepository repo;
    setUp(() => repo = FakeReviewsRepository());

    test('needs a star before it can send; sends stars and tags', () async {
      final bloc = RateBloc(submitReview: SubmitReview(repo))
        ..add(const RateStarted(ReviewTarget.spaVisit, 'b1'));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.canSubmit, isFalse);
      bloc
        ..add(const RateStarred(4))
        ..add(const RateTagToggled('clean'))
        ..add(const RateTagToggled('skilled'))
        ..add(const RateTagToggled('skilled'))
        ..add(const RateSubmitted());
      final s = await bloc.stream.firstWhere((s) => s.savedTick == 1);
      expect(s.saved!.rating, 4);
      expect(repo.submitted.single, 'spaVisit:b1:4:clean');
      await bloc.close();
    });

    test('a refusal stays on the sheet with the reason', () async {
      repo.submitFailure = ServerFailure(
        errorCode: 'ALREADY_REVIEWED',
        message: 'You’ve already reviewed this visit',
      );
      final bloc = RateBloc(submitReview: SubmitReview(repo))
        ..add(const RateStarted(ReviewTarget.spaVisit, 'b1'))
        ..add(const RateStarred(5))
        ..add(const RateSubmitted());
      final s = await bloc.stream.firstWhere((s) => s.failure != null);
      expect(s.failure!.message, contains('already'));
      expect(s.submitting, isFalse);
      await bloc.close();
    });
  });

  test('ReviewsBloc loads the next page onto the list', () async {
    final repo = FakeReviewsRepository();
    final bloc = ReviewsBloc(getPlaceReviews: GetPlaceReviews(repo))
      ..add(const ReviewsRequested(ReviewPlace.spa, 's1'));
    await bloc.stream.firstWhere((s) => s.status == ReviewsStatus.ready);
    expect(bloc.state.hasMore, isTrue);
    bloc.add(const ReviewsMoreRequested());
    final s = await bloc.stream.firstWhere((s) => s.items.length == 4);
    expect(s.hasMore, isFalse);
    await bloc.close();
  });

  group('widgets', () {
    late FakeReviewsRepository repo;
    setUp(() {
      repo = FakeReviewsRepository();
      sl.registerSingleton<ReviewsRepository>(repo);
      registerReviewsFeature();
    });
    tearDown(sl.reset);

    Future<void> pump(WidgetTester tester, Widget child) async {
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(body: child),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
    }

    testWidgets('the section shows the summary, three reviews and see-all', (
      tester,
    ) async {
      await pump(
        tester,
        const SingleChildScrollView(
          child: ReviewsSection(place: ReviewPlace.spa, id: 's1'),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('reviews_summary')), findsOneWidget);
      expect(find.text('Priya'), findsOneWidget);
      expect(find.text('Thank you, come again!'), findsOneWidget);
      expect(find.text('See all 4 reviews'), findsOneWidget);
    });

    testWidgets('no reviews says only real visits can review', (tester) async {
      repo.first = const ReviewPage();
      await pump(
        tester,
        const ReviewsSection(place: ReviewPlace.spa, id: 's1'),
      );
      expect(find.byKey(const Key('reviews_empty')), findsOneWidget);
    });

    testWidgets('the full page loads more', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: const ReviewsPage(place: ReviewPlace.stay, id: 'st1'),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.scrollUntilVisible(
        find.byKey(const Key('reviews_more')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const Key('reviews_more')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('reviews_more')), findsNothing);
    });

    testWidgets('the rate sheet sends stars and tags and closes', (
      tester,
    ) async {
      Review? result;
      await pump(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await RateSheet.show(
              context,
              target: ReviewTarget.stay,
              id: 't1',
              title: 'How was it?',
            ),
            child: const Text('open'),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('rate_doubleBlind')), findsOneWidget);
      await tester.tap(find.byKey(const Key('rate_star_5')));
      await tester.pump();
      expect(find.text('Loved it'), findsOneWidget);
      await tester.tap(find.byKey(const Key('rate_tag_quiet')));
      await tester.pump();
      await tester.ensureVisible(find.byKey(const Key('rate_submit')));
      await tester.tap(find.byKey(const Key('rate_submit')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(result?.rating, 5);
      expect(repo.submitted.single, 'stay:t1:5:quiet');
    });
  });
}
