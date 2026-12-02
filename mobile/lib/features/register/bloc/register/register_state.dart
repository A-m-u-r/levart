part of 'register_bloc.dart';

class RegisterState extends Equatable {
  final RequestStatus status;
  final String? error;

  const RegisterState({this.status = RequestStatus.initial, this.error});

  RegisterState copyWith({
    RequestStatus? status,
    String? error,
  }) {
    return RegisterState(
      status: status ?? this.status,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [status, error];
}
