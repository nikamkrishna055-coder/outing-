import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/data/auth_repositories.dart';
import '../../features/auth/domain/auth_repository.dart';
import '../../features/home/data/firebase_app_repository.dart';
import '../../shared/domain/app_repository.dart';
import '../../shared/domain/models.dart';

final repositoryProvider = Provider<AppRepository>((ref) {
  throw StateError('The repository has not been configured.');
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  throw StateError('The auth repository has not been configured.');
});

final preferencesProvider = Provider<SharedPreferences>((ref) {
  throw StateError('Preferences have not been configured.');
});

final workspaceProvider = AsyncNotifierProvider<WorkspaceController, Workspace>(
  WorkspaceController.new,
);

class WorkspaceController extends AsyncNotifier<Workspace> {
  AppRepository get _repository => ref.read(repositoryProvider);

  @override
  Future<Workspace> build() {
    final repository = _repository;
    final subscription = repository.changes.listen((_) async {
      state = await AsyncValue.guard(repository.loadWorkspace);
    });
    ref.onDispose(subscription.cancel);
    return repository.loadWorkspace();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_repository.loadWorkspace);
  }

  Future<void> mutate(
    Future<void> Function(AppRepository repository) action,
  ) async {
    await action(_repository);
    state = AsyncData(await _repository.loadWorkspace());
  }
}

final isDemoProvider = Provider<bool>(
  (ref) => ref.watch(repositoryProvider).isDemo,
);

final themeModeProvider = StateNotifierProvider<ThemeModeController, ThemeMode>(
  (ref) {
    throw StateError('The theme controller has not been configured.');
  },
);

class ThemeModeController extends StateNotifier<ThemeMode> {
  ThemeModeController(this.preferences)
    : super(
        ThemeMode.values.firstWhere(
          (mode) => mode.name == preferences.getString('theme.mode'),
          orElse: () => ThemeMode.system,
        ),
      );

  final SharedPreferences preferences;

  Future<void> setMode(ThemeMode mode) async {
    state = mode;
    await preferences.setString('theme.mode', mode.name);
  }
}

final eventProvider = FutureProvider.family<PlanEvent, String>((
  ref,
  eventId,
) async {
  final workspace = await ref.watch(workspaceProvider.future);
  return workspace.events.firstWhere((event) => event.id == eventId);
});

final groupProvider = FutureProvider.family<Group, String>((
  ref,
  groupId,
) async {
  final workspace = await ref.watch(workspaceProvider.future);
  return workspace.groups.firstWhere((group) => group.id == groupId);
});

final sessionProvider = ChangeNotifierProvider<SessionController>(
  (ref) => SessionController(ref, ref.read(preferencesProvider)),
);

class SessionController extends ChangeNotifier {
  SessionController(this._ref, this.preferences) {
    profileComplete = preferences.getBool('session.profileComplete') ?? false;
  }
  final Ref _ref;
  final SharedPreferences preferences;
  bool profileComplete = false;
  String? pendingDestination;

  String takeDestination() {
    final destination = pendingDestination ?? '/home';
    pendingDestination = null;
    return destination;
  }

  AuthRepository get _auth => _ref.read(authRepositoryProvider);

  Future<void> signIn(String email, String password) async {
    await _auth.signIn(email: email, password: password);
    profileComplete = preferences.getBool('session.profileComplete') ?? false;
    notifyListeners();
  }

  Future<void> createAccount(String email, String password) async {
    await _auth.createAccount(email: email, password: password);
    profileComplete = false;
    await preferences.remove('session.profileComplete');
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    notifyListeners();
  }

  Future<void> saveProfile(String name, String upiId) async {
    await _ref.read(repositoryProvider).saveProfile(name, upiId);
    profileComplete = true;
    await preferences.setBool('session.profileComplete', true);
    notifyListeners();
  }
}

Future<ProviderContainer> createAppContainer() async {
  final firebaseAuth = FirebaseAuth.instance;
  final preferences = await SharedPreferences.getInstance();
  final repository = FirebaseAppRepository(
    FirebaseFirestore.instance,
    FirebaseFunctions.instance,
    FirebaseStorage.instance,
    firebaseAuth,
  );
  final auth = FirebaseAuthRepository(firebaseAuth);
  return ProviderContainer(
    overrides: [
      repositoryProvider.overrideWithValue(repository),
      authRepositoryProvider.overrideWithValue(auth),
      preferencesProvider.overrideWithValue(preferences),
      themeModeProvider.overrideWith((ref) => ThemeModeController(preferences)),
    ],
  );
}
