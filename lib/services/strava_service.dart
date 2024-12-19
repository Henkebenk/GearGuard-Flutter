import 'package:flutter/material.dart';
import 'package:strava_client/strava_client.dart';

/// Integrates strava api into the app
class StravaService extends ChangeNotifier {
  // Services and repositories
  final StravaClient stravaClient;

  // State
  bool _isAuthenticatedWithStrava = false;
  DetailedAthlete? _authorizedAthlete;
  TokenResponse? _currentToken;

  // Getters
  bool get isAuthenticatedWithStrava => _isAuthenticatedWithStrava;
  DetailedAthlete? get authorizedAthlete => _authorizedAthlete;
  TokenResponse? get currentToken => _currentToken;

  // Constructor
  StravaService(this.stravaClient);

  Future<bool> connectToStrava() async {
    try {
      final token = await authenticate([
        AuthenticationScope.profile_read_all,
        AuthenticationScope.read_all,
        AuthenticationScope.activity_read_all
      ], "stravaflutter://redirect");

      _currentToken = token;
      _isAuthenticatedWithStrava = true;
      await getAuthorizedAthlete();
      return true;
    } catch (e) {
      _isAuthenticatedWithStrava = false;
      _currentToken = null;
      _authorizedAthlete = null;
      return false;
    }
  }

  // Strava connection
  Future<bool> disconnectFromStrava() async {
    try {
      await deauthorize();
      clearStravaState();
      return true;
    } catch (e) {
      return false;
    }
  }

  void clearStravaState() {
    _isAuthenticatedWithStrava = false;
    _currentToken = null;
    _authorizedAthlete = null;
  }

  // Strava authentication flow
  Future<TokenResponse> authenticate(
      List<AuthenticationScope> scopes, String redirectUrl) async {
    return stravaClient.authentication.authenticate(
      scopes: scopes,
      redirectUrl: redirectUrl,
      forceShowingApproval: false,
      callbackUrlScheme: "stravaflutter",
      preferEphemeral: true,
    );
  }

  Future<void> deauthorize() {
    return stravaClient.authentication.deAuthorize();
  }

  // Utility methods
  Future<DetailedAthlete?> getAuthorizedAthlete() async {
    if (isAuthenticatedWithStrava) {
      _authorizedAthlete =
          await stravaClient.athletes.getAuthenticatedAthlete();
      return _authorizedAthlete;
    } else {
      return null;
    }
  }

  List<SummaryGear> getAthleteBikes() {
    if (_isAuthenticatedWithStrava && _authorizedAthlete != null) {
      return _authorizedAthlete!.bikes;
    } else {
      return [];
    }
  }
}
