import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../auth/auth_provider.dart';

class ProfileView {
  ProfileView({
    required this.fullName,
    required this.username,
    required this.country,
    required this.region,
    required this.locality,
    required this.profession,
    required this.spiritualPractice,
    required this.interests,
    required this.topics,
  });

  final String? fullName;
  final String? username;
  final String? country;
  final String? region;
  final String? locality;
  final String? profession;
  final String? spiritualPractice;
  final List<String> interests;
  final List<String> topics;

  String get initials {
    final name = fullName?.trim();
    if (name == null || name.isEmpty) return '?';
    final parts = name.split(RegExp(r'\s+'));
    final first = parts.first.isNotEmpty ? parts.first[0] : '';
    final last = parts.length > 1 && parts.last.isNotEmpty ? parts.last[0] : '';
    return (first + last).toUpperCase();
  }

  factory ProfileView.fromJson(Map<String, dynamic> json) => ProfileView(
        fullName: json['fullName'] as String?,
        username: json['username'] as String?,
        country: json['country'] as String?,
        region: json['region'] as String?,
        locality: json['locality'] as String?,
        profession: json['profession'] as String?,
        spiritualPractice: json['spiritualPractice'] as String?,
        interests: (json['interests'] as List?)?.cast<String>() ?? const [],
        topics: (json['topics'] as List?)?.cast<String>() ?? const [],
      );
}

/// GET /users/me — the signed-in user's own profile, for the Profil tab.
final profileViewProvider = FutureProvider<ProfileView>((ref) async {
  final token = ref.watch(authTokenProvider);
  final res = await ApiClient(token: token).get('/users/me');
  return ProfileView.fromJson(res);
});
