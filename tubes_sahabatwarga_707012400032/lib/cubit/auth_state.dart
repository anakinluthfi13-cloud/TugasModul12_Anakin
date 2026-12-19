import '../models/user_model.dart';

class AuthState {
  const AuthState({
    this.user,
    this.isLoading = false,
    this.isChecking = false,
    this.message,
    this.isError = false,
  });

  final UserModel? user;
  final bool isLoading;
  final bool isChecking;
  final String? message;
  final bool isError;

  bool get isLoggedIn => user != null;
}
