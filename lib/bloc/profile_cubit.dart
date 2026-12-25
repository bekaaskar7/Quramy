import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/user_profile.dart';
import '../repositories/profile_repository.dart';
import '../utils/app_failure.dart';

enum ProfileStatus { loading, failed, ready, saving, saved }

class ProfileState extends Equatable {
  const ProfileState(
    this.status, {
    this.profile = const UserProfile(),
    this.failure,
  });

  final ProfileStatus status;
  final UserProfile profile;
  final AppFailure? failure;

  @override
  List<Object?> get props => [status, profile, failure];
}

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(this._repository)
      : super(const ProfileState(ProfileStatus.loading)) {
    load();
  }

  final ProfileRepository _repository;
  StreamSubscription<UserProfile>? _sub;

  void load() {
    _sub?.cancel();
    emit(const ProfileState(ProfileStatus.loading));
    try {
      _sub = _repository.watch().listen(
        (profile) {
          // Во время сохранения статус меняет только save().
          final saving = state.status == ProfileStatus.saving;
          emit(
            ProfileState(
              saving ? ProfileStatus.saving : ProfileStatus.ready,
              profile: profile,
            ),
          );
        },
        onError: _fail,
      );
    } catch (e) {
      _fail(e);
    }
  }

  void _fail(Object e) => emit(
        ProfileState(ProfileStatus.failed, failure: AppFailure.from(e)),
      );

  Future<void> save(UserProfile profile) async {
    emit(ProfileState(ProfileStatus.saving, profile: state.profile));
    try {
      await _repository.save(profile);
      if (!isClosed) emit(ProfileState(ProfileStatus.saved, profile: profile));
    } catch (e) {
      if (isClosed) return;
      emit(
        ProfileState(
          ProfileStatus.ready,
          profile: state.profile,
          failure: AppFailure.from(e),
        ),
      );
    }
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
