import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

class AuthRepository {
  AuthRepository(this._supabaseClient);

  final SupabaseClient _supabaseClient;

  User? get currentUser => _supabaseClient.auth.currentUser;

  Stream<User?> get authStateChanges =>
      _supabaseClient.auth.onAuthStateChange.map((state) => state.session?.user);

  Future<User> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _supabaseClient.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      final user = response.user;
      if (user == null) {
        throw const AuthFailure('Đăng nhập thất bại. Vui lòng thử lại.');
      }
      return user;
    } on AuthException catch (e) {
      throw AuthFailure(_mapAuthException(e));
    } on SocketException {
      throw const AuthFailure(
        'Không có kết nối mạng. Vui lòng kiểm tra lại Internet.',
      );
    } catch (e) {
      if (e is AuthFailure) rethrow;
      throw const AuthFailure('Đã xảy ra lỗi không xác định khi đăng nhập.');
    }
  }

  Future<User> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _supabaseClient.auth.signUp(
        email: email.trim(),
        password: password,
      );
      final user = response.user;
      if (user == null) {
        throw const AuthFailure('Đăng ký thất bại. Vui lòng thử lại.');
      }
      return user;
    } on AuthException catch (e) {
      throw AuthFailure(_mapAuthException(e));
    } on SocketException {
      throw const AuthFailure(
        'Không có kết nối mạng. Vui lòng kiểm tra lại Internet.',
      );
    } catch (e) {
      if (e is AuthFailure) rethrow;
      throw const AuthFailure('Đã xảy ra lỗi không xác định khi đăng ký.');
    }
  }

  Future<void> signOut() async {
    try {
      await _supabaseClient.auth.signOut();
    } on AuthException catch (e) {
      throw AuthFailure(_mapAuthException(e));
    } on SocketException {
      throw const AuthFailure(
        'Không có kết nối mạng. Vui lòng kiểm tra lại Internet.',
      );
    } catch (e) {
      if (e is AuthFailure) rethrow;
      throw const AuthFailure('Đã xảy ra lỗi khi đăng xuất.');
    }
  }

  String _mapAuthException(AuthException e) {
    final code = e.code?.toLowerCase() ?? '';
    final message = e.message.toLowerCase();

    if (code == 'invalid_credentials' ||
        message.contains('invalid login credentials')) {
      return 'Email hoặc mật khẩu không chính xác.';
    }
    if (code == 'email_not_confirmed' ||
        message.contains('email not confirmed')) {
      return 'Email chưa được xác nhận. Vui lòng kiểm tra hộp thư của bạn.';
    }
    if (code == 'user_already_exists' ||
        message.contains('user already registered')) {
      return 'Email này đã được đăng ký. Vui lòng sử dụng email khác.';
    }
    if (code == 'weak_password' ||
        message.contains('password should be at least')) {
      return 'Mật khẩu quá yếu. Vui lòng nhập ít nhất 6 ký tự.';
    }
    if (code == 'invalid_email' ||
        message.contains('unable to validate email')) {
      return 'Địa chỉ email không hợp lệ.';
    }
    if (code == 'over_email_send_rate_limit' ||
        e.statusCode == '429' ||
        message.contains('rate limit')) {
      return 'Bạn đã thực hiện quá nhiều yêu cầu. Vui lòng thử lại sau ít phút.';
    }
    if (code == 'signup_disabled') {
      return 'Chức năng đăng ký hiện đang tạm khóa.';
    }
    if (code == 'user_not_found') {
      return 'Không tìm thấy tài khoản với email này.';
    }

    return 'Lỗi xác thực: ${e.message}';
  }
}
