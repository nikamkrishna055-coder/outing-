import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:app/app/app.dart';
import 'package:app/features/auth/domain/auth_repository.dart';
import 'package:app/shared/domain/app_repository.dart';
import 'package:app/shared/domain/models.dart';
import 'package:app/shared/providers/app_providers.dart';

class _SignedInAuthRepository implements AuthRepository {
  @override
  bool get authenticated => true;

  @override
  Stream<bool> get authChanges => Stream.value(true);

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {}

  @override
  Future<void> createAccount({
    required String email,
    required String password,
  }) async {}

  @override
  Future<void> signOut() async {}
}

class _EmptyAppRepository implements AppRepository {
  @override
  bool get isDemo => false;

  @override
  Stream<void> get changes => const Stream.empty();

  @override
  Stream<void> watchEvent(String eventId) => const Stream.empty();

  @override
  Future<Workspace> loadWorkspace() async => const Workspace(
    user: UserProfile(id: 'test-user', name: 'Test User'),
  );

  @override
  void dispose() {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('signed-in empty workspace renders without demo fixtures', (
    tester,
  ) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final repository = _EmptyAppRepository();
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          repositoryProvider.overrideWithValue(repository),
          authRepositoryProvider.overrideWithValue(_SignedInAuthRepository()),
          preferencesProvider.overrideWithValue(preferences),
          themeModeProvider.overrideWith(
            (ref) => ThemeModeController(preferences),
          ),
        ],
        child: const AgreeGoApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text("What's the plan today?"), findsOneWidget);
    expect(repository.isDemo, isFalse);
    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();
    expect(find.text('Edit profile'), findsOneWidget);
  });
}
