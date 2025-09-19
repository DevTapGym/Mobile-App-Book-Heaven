import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'auth_event.dart';
import 'auth_state.dart';
import '../../services/auth_service.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthService authService;
  final FlutterSecureStorage secureStorage = const FlutterSecureStorage();

  AuthBloc(this.authService) : super(AuthInitial()) {
    on<LoginRequested>((event, emit) async {
      emit(AuthLoading());
      try {
        final result = await authService.login(event.username, event.password);

        final token = result['token'] as String;
        final account = result['account'] as Map<String, dynamic>;

        await secureStorage.write(key: 'access_token', value: token);

        emit(AuthSuccess(token: token, account: account));
      } catch (e) {
        emit(AuthFailure(e.toString()));
      }
    });
  }
}
