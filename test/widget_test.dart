import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobmate/app.dart';
import 'package:jobmate/features/giver/screens/job_applications_screen.dart';
import 'package:jobmate/features/giver/screens/select_worker_screen.dart';
import 'package:jobmate/navigation/app_router.dart';
import 'package:jobmate/navigation/route_table.dart';

import 'support/fake_data_layer.dart';

void main() {
  group('route table', () {
    test('resolves every declared route', () {
      const List<String> names = <String>[
        AppRoutes.splash,
        AppRoutes.onboarding,
        AppRoutes.login,
        AppRoutes.register,
        AppRoutes.otp,
        AppRoutes.profileSetup,
        AppRoutes.shell,
        AppRoutes.workerHome,
        AppRoutes.searchJobs,
        AppRoutes.jobDetails,
        AppRoutes.apply,
        AppRoutes.applications,
        AppRoutes.applicationDetails,
        AppRoutes.acceptedJob,
        AppRoutes.earnings,
        AppRoutes.giverHome,
        AppRoutes.createJob,
        AppRoutes.myJobs,
        AppRoutes.jobApplications,
        AppRoutes.selectWorker,
        AppRoutes.payment,
        AppRoutes.rateWorker,
        AppRoutes.messages,
        AppRoutes.chat,
        AppRoutes.notifications,
        AppRoutes.profile,
        AppRoutes.editProfile,
        AppRoutes.settings,
        AppRoutes.help,
        AppRoutes.faq,
        AppRoutes.reportProblem,
        AppRoutes.contactSupport,
        AppRoutes.verificationCentre,
        AppRoutes.workHistory,
        AppRoutes.forgotPassword,
      ];

      for (final String name in names) {
        final Route<dynamic>? route = RouteTable.onGenerateRoute(
          RouteSettings(name: name, arguments: 'JOB-1'),
        );
        expect(route, isNotNull, reason: '$name should resolve');
      }
    });

    test('returns null for unknown routes', () {
      expect(
        RouteTable.onGenerateRoute(const RouteSettings(name: '/nope')),
        isNull,
      );
    });

    test('the admin console routes are gone', () {
      for (final String name in <String>[
        '/admin/login',
        '/admin/shell',
        '/admin/dashboard',
        '/admin/verifications',
      ]) {
        expect(
          RouteTable.onGenerateRoute(RouteSettings(name: name)),
          isNull,
          reason: '$name should no longer resolve',
        );
      }
    });

    test('builds argument driven screens', () {
      final Route<dynamic>? chat = RouteTable.onGenerateRoute(
        const RouteSettings(name: AppRoutes.chat, arguments: 'c-1'),
      );
      expect(chat, isNotNull);

      final Route<dynamic>? payment = RouteTable.onGenerateRoute(
        const RouteSettings(
          name: AppRoutes.payment,
          arguments: <String, dynamic>{
            'jobId': 'JOB-1',
            'workerId': 'W-1',
            'workerName': 'Ravi Kumar',
          },
        ),
      );
      expect(payment, isNotNull);
    });

    testWidgets('job screens get the job id whether passed bare or in a map', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const SizedBox());
      final BuildContext context = tester.element(find.byType(SizedBox));
      Widget screenFor(String name, Object arguments) =>
          (RouteTable.onGenerateRoute(
                    RouteSettings(name: name, arguments: arguments),
                  )!
                  as MaterialPageRoute<dynamic>)
              .builder(context);

      // My jobs, Home and notifications pass the bare id; the applicants
      // screen passes a map to Select worker.
      for (final Object arguments in <Object>[
        'JOB-1',
        <String, dynamic>{'jobId': 'JOB-1', 'applicantId': 'A-1'},
      ]) {
        expect(
          (screenFor(AppRoutes.jobApplications, arguments)
                  as JobApplicationsScreen)
              .jobId,
          'JOB-1',
        );
        expect(
          (screenFor(AppRoutes.selectWorker, arguments) as SelectWorkerScreen)
              .jobId,
          'JOB-1',
        );
      }
    });
  });

  group('app', () {
    testWidgets('boots from the splash screen into the entry flow', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        JobmateApp(repositories: buildFakeRepositories()),
      );
      await tester.pump();
      expect(find.byType(MaterialApp), findsOneWidget);

      // The splash schedules the bootstrap delay; drain it so no timer leaks.
      await tester.pump(const Duration(seconds: 3));
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Jobmate'), findsWidgets);
    });
  });
}
