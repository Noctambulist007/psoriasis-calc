import 'package:app/domain/model/auth/user_session.dart';
import 'package:app/domain/model/patient/patient.dart';

sealed class DoctorUiState {
  const DoctorUiState();

  const factory DoctorUiState.unauthenticated() = _Unauthenticated;
  const factory DoctorUiState.loading() = _Loading;
  const factory DoctorUiState.authenticated({
    required UserSession doctor,
    required List<Patient> patients,
    String? searchQuery,
  }) = _Authenticated;
  const factory DoctorUiState.error(String message) = _Error;

  T when<T>({
    required T Function() unauthenticated,
    required T Function() loading,
    required T Function(UserSession doctor, List<Patient> patients, String? searchQuery) authenticated,
    required T Function(String message) error,
  }) {
    if (this is _Unauthenticated) return unauthenticated();
    if (this is _Loading) return loading();
    if (this is _Authenticated) {
      final state = this as _Authenticated;
      return authenticated(state.doctor, state.patients, state.searchQuery);
    }
    if (this is _Error) return error((this as _Error).message);
    throw StateError('Unknown DoctorUiState: $this');
  }

  T? whenOrNull<T>({
    T Function()? unauthenticated,
    T Function()? loading,
    T Function(UserSession doctor, List<Patient> patients, String? searchQuery)? authenticated,
    T Function(String message)? error,
  }) {
    if (this is _Unauthenticated) return unauthenticated?.call();
    if (this is _Loading) return loading?.call();
    if (this is _Authenticated) {
      final state = this as _Authenticated;
      return authenticated?.call(state.doctor, state.patients, state.searchQuery);
    }
    if (this is _Error) return error?.call((this as _Error).message);
    return null;
  }
}

class _Unauthenticated extends DoctorUiState {
  const _Unauthenticated();
}

class _Loading extends DoctorUiState {
  const _Loading();
}

class _Authenticated extends DoctorUiState {
  final UserSession doctor;
  final List<Patient> patients;
  final String? searchQuery;

  const _Authenticated({
    required this.doctor,
    required this.patients,
    this.searchQuery,
  });
}

class _Error extends DoctorUiState {
  final String message;
  const _Error(this.message);
}
