import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:taskflow/services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  User? get currentUser => _authService.currentUser;

  Stream<User?> get authStateChanges => _authService.authStateChanges;

  bool get isLoggedIn => currentUser != null;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  String _getErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case "email-already-in-use":
        return "This email is already registered.";

      case "invalid-email":
        return "Please enter a valid email address.";

      case "weak-password":
        return "Password must be stronger.";

      case "user-not-found":
        return "No account found with this email.";

      case "wrong-password":
      case "invalid-credential":
        return "Incorrect email or password.";

      case "user-disabled":
        return "This account has been disabled.";

      case "too-many-requests":
        return "Too many attempts. Please try again later.";

      case "network-request-failed":
        return "Please check your Interne connection.";

      default:
        return "Something went wrong. Please try again.";
    }
  }

  Future<void> register(String email, String password, String fullName) async {
    try {
      _errorMessage = null;
      _isLoading = true;
      notifyListeners();
      await _authService.register(email, password, fullName);
    } on FirebaseAuthException catch (e) {
      _errorMessage = _getErrorMessage(e);
      rethrow;
    } catch (e) {
      _errorMessage = "Something went wrong. Please try again.";
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    try {
      _errorMessage = null;
      _isLoading = true;
      notifyListeners();
      await _authService.login(email, password);
    } on FirebaseAuthException catch (e) {
      _errorMessage = _getErrorMessage(e);
      rethrow;
    } catch (e) {
      _errorMessage = "Something went wrong. Please try again.";
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    try {
      _errorMessage = null;
      _isLoading = true;
      notifyListeners();
      await _authService.logout();
    } on FirebaseAuthException catch (e) {
      _errorMessage = _getErrorMessage(e);
      rethrow;
    } catch (e) {
      _errorMessage = "Something went wrong. Please try again later.";
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
