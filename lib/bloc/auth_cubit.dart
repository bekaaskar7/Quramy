import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/user_profile.dart';
import '../repositories/auth_repository.dart';
import '../repositories/profile_repository.dart';
import '../services/push_service.dart';
import '../utils/app_failure.dart';

enum AuthStatus { unknown, signedOut, signedIn }

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.email = '',
    this.busy = false,
    this.failure,
  });

  final AuthStatus status;
  final String email;
  final bool busy;
  final AppFailure? failure;

  @override
  List<Object?> get props => [status, email, busy, failure];
}

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._auth, this._profile, this._push) : super(const AuthState()) {
    _sub = _auth.emailChanges.listen((email) {
      emit(
        email == null
            ? const AuthState(status: AuthStatus.signedOut)
            : AuthState(status: AuthStatus.signedIn, email: email),
      );
    });
  }

  final AuthRepository _auth;
  final ProfileRepository _profile;
  final PushService _push;
  late final StreamSubscription<String?> _sub;

  Future<void> signIn(String email, String password) =>
      _run(() => _auth.signIn(email, password));

  Future<void> register(String name, String email, String password) =>
      _run(() async {
        await _auth.register(email, password);
        await _profile.save(UserProfile(name: name));
      });

  Future<void> signOut() => _run(() async {
        await _push.stop();
        await _auth.signOut();
      });

  Future<void> _run(Future<void> Function() action) async {
    emit(AuthState(status: state.status, email: state.email, busy: true));
    AppFailure? failure;
    try {
      await action();
    } catch (e) {
      failure = AppFailure.from(e);
    }
    if (isClosed) return;
    emit(AuthState(status: state.status, email: state.email, failure: failure));
  }

  @override
  Future<void> close() {
    _sub.cancel();
    return super.close();
  }
}
