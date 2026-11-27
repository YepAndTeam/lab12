import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object> get props => const [];
}

final class AuthInitial extends AuthState {
  const AuthInitial();
}

final class AuthLoading extends AuthState {
  const AuthLoading();
}

final class AuthSuccess extends AuthState {
  final String username, email;
  const AuthSuccess(this.username, this.email);
  @override
  List<Object> get props => [username, email];
}

final class AuthError extends AuthState {
  final String message;
  const AuthError(this.message);
  @override
  List<Object> get props => [message];
}

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(const AuthInitial());
  Future<void> login(String email, String password) async {
    if (state is AuthLoading) return;
    emit(const AuthLoading());
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (isClosed) return;
    final address = email.trim().toLowerCase();
    if (address == 'student@narxoz.kz' && password == '123456') {
      emit(AuthSuccess('Student', address));
    } else {
      emit(const AuthError('Incorrect email or password.'));
    }
  }
}
