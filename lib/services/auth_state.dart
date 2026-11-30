import 'package:material_ui/material_ui.dart';

import 'package:myportofolio_mobile/services/api_client.dart';

/// Holds the token of the current session. In memory only, so a restart of the
/// app signs the user out again.
class AuthState extends ChangeNotifier {
  AuthState(this._apiClient, {String? initialToken}) : _token = initialToken;

  final ApiClient _apiClient;
  String? _token;

  String? get token => _token;
  bool get isLoggedIn => _token != null;

  Future<void> login(String username, String password) async {
    _token = await _apiClient.obtainToken(username, password);
    notifyListeners();
  }

  Future<void> logout() async {
    final current = _token;
    if (current == null) return;

    try {
      await _apiClient.logout(token: current);
    } on ApiException catch (error) {
      // a server that refuses to revoke must not leave the user stuck signed in
      debugPrint('Revoking the token failed: $error');
    } finally {
      _token = null;
      notifyListeners();
    }
  }
}
