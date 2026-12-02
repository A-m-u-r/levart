part of 'change_password_bloc.dart';

abstract class ChangePasswordEvent extends Equatable {
  const ChangePasswordEvent();
}

class ChangePasswordLoadingEvent extends ChangePasswordEvent {
  @override
  List<Object?> get props => [];
}
