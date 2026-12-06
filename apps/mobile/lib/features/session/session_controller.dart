import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/phone.dart';
import '../../domain/models.dart';

enum SessionStage {
  /// Premier lancement ou après déconnexion : inscription / connexion.
  noAccount,

  /// Compte présent, code secret demandé.
  locked,

  /// Caisse ouverte.
  unlocked,
}

class OnboardingDraft {
  const OnboardingDraft({
    this.language = AppLanguage.fr,
    this.structureType,
    this.phoneDigits = '',
    this.channel = OtpChannel.sms,
    this.structureName = '',
    this.city = 'Dakar',
    this.ninea = '',
    this.methods = const {PaymentMethod.especes, PaymentMethod.wave},
  });

  final AppLanguage language;
  final StructureType? structureType;
  final String phoneDigits;
  final OtpChannel channel;
  final String structureName;
  final String city;
  final String ninea;
  final Set<PaymentMethod> methods;

  OnboardingDraft copyWith({
    AppLanguage? language,
    StructureType? structureType,
    String? phoneDigits,
    OtpChannel? channel,
    String? structureName,
    String? city,
    String? ninea,
    Set<PaymentMethod>? methods,
  }) =>
      OnboardingDraft(
        language: language ?? this.language,
        structureType: structureType ?? this.structureType,
        phoneDigits: phoneDigits ?? this.phoneDigits,
        channel: channel ?? this.channel,
        structureName: structureName ?? this.structureName,
        city: city ?? this.city,
        ninea: ninea ?? this.ninea,
        methods: methods ?? this.methods,
      );
}

class SessionState {
  const SessionState({
    required this.stage,
    this.draft = const OnboardingDraft(),
    this.profile,
    this.biometricsEnabled = false,
  });

  final SessionStage stage;
  final OnboardingDraft draft;
  final UserProfile? profile;
  final bool biometricsEnabled;

  SessionState copyWith({
    SessionStage? stage,
    OnboardingDraft? draft,
    UserProfile? profile,
    bool? biometricsEnabled,
  }) =>
      SessionState(
        stage: stage ?? this.stage,
        draft: draft ?? this.draft,
        profile: profile ?? this.profile,
        biometricsEnabled: biometricsEnabled ?? this.biometricsEnabled,
      );
}

/// Session et inscription (fictives).
///
/// En production : le code secret ne vit jamais en mémoire en clair ; il sert
/// à dériver la clé de la base locale chiffrée, stockée dans le Keystore
/// Android (flutter_secure_storage), et l'empreinte passe par local_auth.
class SessionController extends Notifier<SessionState> {
  static const demoPin = '1234';

  String? _pin;

  @override
  SessionState build() => const SessionState(stage: SessionStage.noAccount);

  void setLanguage(AppLanguage language) =>
      state = state.copyWith(draft: state.draft.copyWith(language: language));

  void chooseStructureType(StructureType type) =>
      state = state.copyWith(draft: state.draft.copyWith(structureType: type));

  Future<void> requestOtp(String digits, OtpChannel channel) async {
    state = state.copyWith(
      draft: state.draft.copyWith(phoneDigits: digits, channel: channel),
    );
    await ref
        .read(authRepositoryProvider)
        .requestOtp(SenegalPhone.toE164(digits), channel);
  }

  Future<bool> verifyOtp(String code) => ref
      .read(authRepositoryProvider)
      .verifyOtp(SenegalPhone.toE164(state.draft.phoneDigits), code);

  void saveStructure({
    required String name,
    required String city,
    required String ninea,
    required Set<PaymentMethod> methods,
  }) =>
      state = state.copyWith(
        draft: state.draft.copyWith(
          structureName: name,
          city: city,
          ninea: ninea,
          methods: methods,
        ),
      );

  /// Fin de l'inscription : la caisse s'ouvre directement.
  void completeOnboarding({required String pin, required bool biometrics}) {
    final d = state.draft;
    _pin = pin;
    state = SessionState(
      stage: SessionStage.unlocked,
      draft: d,
      biometricsEnabled: biometrics,
      profile: UserProfile(
        phone: d.phoneDigits,
        structureName: d.structureName.isEmpty ? 'Ma structure' : d.structureName,
        structureType: d.structureType ?? StructureType.commerce,
        role: TeamRole.gerant,
        city: d.city,
        ninea: d.ninea.isEmpty ? null : d.ninea,
        paymentMethods: d.methods,
      ),
    );
  }

  /// « J'ai déjà un compte » : compte de démonstration des maquettes.
  void useDemoAccount() {
    _pin = demoPin;
    state = const SessionState(
      stage: SessionStage.locked,
      biometricsEnabled: true,
      profile: UserProfile(
        displayName: 'Mariama Ndiaye',
        phone: '774121245',
        structureName: 'Boutique Ndiaye & Fils',
        structureType: StructureType.commerce,
        role: TeamRole.responsable,
        city: 'Marché Tilène, Dakar',
        ninea: '00123 4567 2G3',
        paymentMethods: {
          PaymentMethod.especes,
          PaymentMethod.wave,
          PaymentMethod.orangeMoney,
          PaymentMethod.freeMoney,
        },
      ),
    );
  }

  bool unlock(String pin) {
    if (state.stage != SessionStage.locked || pin != _pin) return false;
    state = state.copyWith(stage: SessionStage.unlocked);
    return true;
  }

  /// Simulation : en production, `local_auth` confirme l'empreinte.
  bool unlockWithBiometrics() {
    if (state.stage != SessionStage.locked || !state.biometricsEnabled) {
      return false;
    }
    state = state.copyWith(stage: SessionStage.unlocked);
    return true;
  }

  void lock() {
    if (state.stage == SessionStage.unlocked) {
      state = state.copyWith(stage: SessionStage.locked);
    }
  }

  /// Les opérations non envoyées restent sur le téléphone.
  void logout() {
    _pin = null;
    state = const SessionState(stage: SessionStage.noAccount);
  }
}

final sessionControllerProvider =
    NotifierProvider<SessionController, SessionState>(SessionController.new);
