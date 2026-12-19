import 'package:google_sign_in/google_sign_in.dart';

/// ID de cliente Web do projeto "Komi" no Google Cloud (público, não é segredo).
const kGoogleWebClientId =
    '613686723933-48r6c4kq750m0i0rkuqn15t1i3c2qjp9.apps.googleusercontent.com';

/// Escopo mínimo: pasta oculta do app no Drive (sincronização opcional).
const kDriveAppDataScope = 'https://www.googleapis.com/auth/drive.appdata';

/// Resultado do login: só o que o app guarda (o token fica com o Play Services).
class GoogleUser {
  const GoogleUser({required this.sub, required this.email, this.name});
  final String sub;
  final String email;
  final String? name;
}

/// Login com Google e autorização do Drive numa ação só.
class GoogleAuth {
  GoogleAuth([GoogleSignIn? instance]) : _g = instance ?? GoogleSignIn.instance;
  final GoogleSignIn _g;
  bool _ready = false;

  Future<void> _init() async {
    if (_ready) return;
    await _g.initialize(serverClientId: kGoogleWebClientId);
    _ready = true;
  }

  /// Abre o seletor de contas e, em seguida, pede o acesso à pasta do app.
  Future<GoogleUser> signIn() async {
    await _init();
    final acc = await _g.authenticate();
    await acc.authorizationClient.authorizeScopes([kDriveAppDataScope]);
    return GoogleUser(sub: acc.id, email: acc.email, name: acc.displayName);
  }

  /// Token de acesso do Drive, sem nova tela se já foi autorizado; senão nulo.
  Future<String?> driveToken() async {
    await _init();
    final auth = await _g.authorizationClient.authorizationForScopes([
      kDriveAppDataScope,
    ]);
    return auth?.accessToken;
  }

  Future<void> signOut() async {
    await _init();
    await _g.signOut();
  }
}
