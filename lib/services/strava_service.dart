import 'package:strava_client/strava_client.dart';

class StravaService {
  final StravaClient stravaClient;
  bool _isAuthenticatedWithStrava = false;
  DetailedAthlete? _authorizedAthlete;

  StravaService(this.stravaClient);

  bool get isAuthenticatedWithStrava => _isAuthenticatedWithStrava;

  Future<TokenResponse> authenticate(
      List<AuthenticationScope> scopes, String redirectUrl) async {
    var token = stravaClient.authentication.authenticate(
        scopes: scopes,
        redirectUrl: redirectUrl,
        forceShowingApproval: false,
        callbackUrlScheme: "stravaflutter",
        preferEphemeral: true);

    _isAuthenticatedWithStrava = true;
    await getAuthorizedAthlete();
    return token;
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
