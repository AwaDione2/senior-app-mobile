import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../auth/auth_provider.dart';

/// Étape 1 sur 2 (Ecran2-Profil.dc.html) — mirrors UpdateProfileDto on
/// the api/ side (see src/users/dto/update-profile.dto.ts).
class ProfileFormState {
  const ProfileFormState({
    this.fullName = '',
    this.username = '',
    this.country = 'Sénégal',
    this.region = 'Dakar',
    this.locality = 'Médina, Dakar',
    this.ageRange,
    this.education,
    this.profession,
    this.spiritualPractice,
    this.countryOther = '',
    this.regionOther = '',
    this.educationOther = '',
    this.professionOther = '',
  });

  final String fullName;
  final String username;
  final String country;
  final String region;
  final String locality;
  final String? ageRange;
  final String? education;
  final String? profession;
  /// Optional and never required to finish onboarding — used only to
  /// pick which spiritual reading (Coran ou Bible) a user sees in
  /// "Comment bien passer sa journée", never to show both by default.
  final String? spiritualPractice;
  // Free-text precision shown only when the field above is 'Autre' —
  // what's actually sent to the API in place of the literal "Autre"
  // (see effectiveCountry/effectiveEducation/effectiveProfession).
  final String countryOther;
  final String regionOther;
  final String educationOther;
  final String professionOther;

  ProfileFormState copyWith({
    String? fullName,
    String? username,
    String? country,
    String? region,
    String? locality,
    String? ageRange,
    String? education,
    String? profession,
    String? spiritualPractice,
    String? countryOther,
    String? regionOther,
    String? educationOther,
    String? professionOther,
  }) {
    return ProfileFormState(
      fullName: fullName ?? this.fullName,
      username: username ?? this.username,
      country: country ?? this.country,
      region: region ?? this.region,
      locality: locality ?? this.locality,
      ageRange: ageRange ?? this.ageRange,
      education: education ?? this.education,
      profession: profession ?? this.profession,
      spiritualPractice: spiritualPractice ?? this.spiritualPractice,
      countryOther: countryOther ?? this.countryOther,
      regionOther: regionOther ?? this.regionOther,
      educationOther: educationOther ?? this.educationOther,
      professionOther: professionOther ?? this.professionOther,
    );
  }

  bool get _countryOk => country != 'Autre' || countryOther.trim().isNotEmpty;
  bool get _regionOk => region != 'Autre' || regionOther.trim().isNotEmpty;
  bool get _educationOk => education != 'Autre' || educationOther.trim().isNotEmpty;
  bool get _professionOk => profession != 'Autre' || professionOther.trim().isNotEmpty;

  String get effectiveCountry => country == 'Autre' ? countryOther.trim() : country;
  String get effectiveRegion => region == 'Autre' ? regionOther.trim() : region;
  String? get effectiveEducation =>
      education == 'Autre' ? educationOther.trim() : education;
  String? get effectiveProfession =>
      profession == 'Autre' ? professionOther.trim() : profession;

  bool get isComplete =>
      fullName.isNotEmpty &&
      username.isNotEmpty &&
      locality.isNotEmpty &&
      ageRange != null &&
      education != null &&
      profession != null &&
      _countryOk &&
      _regionOk &&
      _educationOk &&
      _professionOk;
}

class ProfileFormController extends Notifier<ProfileFormState> {
  @override
  ProfileFormState build() => const ProfileFormState();

  void setFullName(String v) => state = state.copyWith(fullName: v);
  void setUsername(String v) => state = state.copyWith(username: v);
  void setLocality(String v) => state = state.copyWith(locality: v);
  void setCountry(String v) => state = state.copyWith(country: v);
  void setRegion(String v) => state = state.copyWith(region: v);
  void setAgeRange(String v) => state = state.copyWith(ageRange: v);
  void setEducation(String v) => state = state.copyWith(education: v);
  void setProfession(String v) => state = state.copyWith(profession: v);
  void setSpiritualPractice(String v) => state = state.copyWith(spiritualPractice: v);
  void setCountryOther(String v) => state = state.copyWith(countryOther: v);
  void setRegionOther(String v) => state = state.copyWith(regionOther: v);
  void setEducationOther(String v) => state = state.copyWith(educationOther: v);
  void setProfessionOther(String v) => state = state.copyWith(professionOther: v);

  /// PATCH /users/me with the form's current values — the free-text
  /// "Autre" precisions replace the literal "Autre" where chosen (see
  /// ProfileFormState.effective*).
  Future<void> save() async {
    final token = ref.read(authTokenProvider);
    final s = state;
    await ApiClient(token: token).patch('/users/me', {
      'fullName': s.fullName,
      'username': s.username,
      'country': s.effectiveCountry,
      'region': s.effectiveRegion,
      'locality': s.locality,
      'ageRange': s.ageRange,
      'education': s.effectiveEducation,
      'profession': s.effectiveProfession,
      'spiritualPractice': s.spiritualPractice,
    });
  }
}

final profileFormProvider =
    NotifierProvider<ProfileFormController, ProfileFormState>(ProfileFormController.new);
