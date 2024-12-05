import 'package:gearguard/services/auth_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:strava_client/strava_client.dart';

class StravaAuthService {
  static const String _tokenKey = 'strava_token';
  final StravaClient stravaClient;
  final SharedPreferences prefs;
  final AuthService authService;

  StravaAuthService({
    required this.stravaClient,
    required this.prefs,
    required this.authService
  }) 

  Future<TokenResponse?> authenticate(String redirectUrl) async {
    try {
      final token = await stravaClient.authentication.authenticate(
        scopes: [
          AuthenticationScope.profile_read_all,
          AuthenticationScope.read_all,
          AuthenticationScope.activity_read_all,
          AuthenticationScope.read,
        ],
        redirectUrl: redirectUrl,
        forceShowingApproval: true,
        callbackUrlScheme: "stravaflutter",
        preferEphemeral: false,
      );

      if (token != null) {
        await saveToken(token);
        return token;
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> saveTokenToUserModel(TokenResponse token) async {
    final user = authService.currentUser;
    if (user != null) {
      user.stravaAccessToken = token.accessToken;
      user.stravaTokenExpiration =
          DateTime.fromMillisecondsSinceEpoch(token.expiresAt * 1000);
      await _userRepository.updateUserStravaData(
          user.uid, token.accessToken, user.stravaTokenExpiration);
    }
  }

  Future<TokenResponse?> getStoredToken() async {
    final user = authService.currentUser;
    if (user != null &&
        user.stravaAccessToken != null &&
        user.stravaTokenExpiration != null &&
        user.stravaTokenExpiration!.isAfter(DateTime.now())) {
      return TokenResponse(
        accessToken: user.stravaAccessToken!,
        tokenType: 'Bearer',
        expiresAt: user.stravaTokenExpiration!.millisecondsSinceEpoch ~/ 1000,
      );
    }
    return null;
  }

  Future<void> saveToken(TokenResponse token) async {
    try {
      await prefs.setString(_tokenKey, token.accessToken);
      final savedToken = prefs.getString(_tokenKey);
      if (savedToken != null && savedToken == token.accessToken) {
        print('Token saved and verified in SharedPreferences');
      } else {
        throw Exception('Token save verification failed');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deauthorize() async {
    try {
      await stravaClient.authentication.deAuthorize();
      await clearToken();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> clearToken() async {
    try {
      await prefs.remove(_tokenKey);
    } catch (e) {
      rethrow;
    }
  }

  bool get isAuthenticated {
    return prefs.containsKey(_tokenKey);
  }

  String? get currentToken {
    return prefs.getString(_tokenKey);
  }
}
