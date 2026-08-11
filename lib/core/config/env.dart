import 'package:envied/envied.dart';

part 'env.g.dart';

@Envied(path: '.env', obfuscate: true)
abstract class Env {
  @EnviedField(varName: 'APPWRITE_ENDPOINT', obfuscate: true)
  static final String appwriteEndpoint = _Env.appwriteEndpoint;

  @EnviedField(varName: 'APPWRITE_PROJECT_ID', obfuscate: true)
  static final String appwriteProjectId = _Env.appwriteProjectId;
}
