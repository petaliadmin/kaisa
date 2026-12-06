import '../../domain/models.dart';
import '../../domain/repositories.dart';

/// Authentification fictive : tout code à 6 chiffres est accepté, sauf
/// « 000000 » (pour voir le message d'erreur).
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.latency = const Duration(milliseconds: 600)});

  final Duration latency;

  @override
  Future<void> requestOtp(String phoneE164, OtpChannel channel) =>
      Future.delayed(latency);

  @override
  Future<bool> verifyOtp(String phoneE164, String code) async {
    await Future<void>.delayed(latency);
    return RegExp(r'^\d{6}$').hasMatch(code) && code != '000000';
  }
}
