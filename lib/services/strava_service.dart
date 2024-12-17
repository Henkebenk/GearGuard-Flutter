import 'package:flutter/material.dart';
import 'package:strava_client/strava_client.dart';

class StravaService extends ChangeNotifier {
  final StravaClient stravaClient;
  bool _isAuthenticatedWithStrava = false;
  DetailedAthlete? _authorizedAthlete;
  TokenResponse? _currentToken;

  StravaService(this.stravaClient);

  bool get isAuthenticatedWithStrava => _isAuthenticatedWithStrava;
  DetailedAthlete? get authorizedAthlete => _authorizedAthlete;
  TokenResponse? get currentToken => _currentToken;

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

  Future<bool> disconnectFromStrava() async {
    try {
      await deauthorize();
      _isAuthenticatedWithStrava = false;
      _currentToken = null;
      _authorizedAthlete = null;
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> logOut() async {
    _isAuthenticatedWithStrava = false;
    _currentToken = null;
    _authorizedAthlete = null;
  }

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
