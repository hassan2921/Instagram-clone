import 'package:flutter/widgets.dart';
import 'package:instagram_clone/models/user.dart';
import 'package:instagram_clone/resources/auth_methods.dart';

class UserProvider with ChangeNotifier {
  User? _user;
  final bool _isLoading = false;
  final AuthMethods _authMethods = AuthMethods();

  // Expose nullable user
  User? get getUser => _user;

  // Expose loading state
  bool get isLoading => _isLoading;

  // Initialize or refresh user safely
  Future<void> refreshUser() async {
    try {
      final userDetails = await _authMethods.getUserDetails();
      if (userDetails != null) {
        _user = userDetails;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('User refresh failed: $e'); // prevents Web crash
    }
  }
}
