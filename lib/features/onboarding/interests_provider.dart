import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../auth/auth_provider.dart';

/// GET /interests — the static taxonomy (see interests.service.ts).
final interestsCatalogProvider = FutureProvider<Map<String, List<String>>>((ref) async {
  final res = await ApiClient().get('/interests');
  return {
    'interests': List<String>.from(res['interests'] as List),
    'topics': List<String>.from(res['topics'] as List),
  };
});

class InterestsSelectionState {
  const InterestsSelectionState({this.interests = const {}, this.topics = const {}});
  final Set<String> interests;
  final Set<String> topics;
}

class InterestsSelectionController extends Notifier<InterestsSelectionState> {
  @override
  InterestsSelectionState build() => const InterestsSelectionState();

  void toggleInterest(String v) {
    final next = Set<String>.from(state.interests);
    next.contains(v) ? next.remove(v) : next.add(v);
    state = InterestsSelectionState(interests: next, topics: state.topics);
  }

  void toggleTopic(String v) {
    final next = Set<String>.from(state.topics);
    next.contains(v) ? next.remove(v) : next.add(v);
    state = InterestsSelectionState(interests: state.interests, topics: next);
  }

  /// PUT /users/me/interests with the current selection.
  Future<void> save() async {
    final token = ref.read(authTokenProvider);
    await ApiClient(token: token).put('/users/me/interests', {
      'interests': state.interests.toList(),
      'topics': state.topics.toList(),
    });
  }
}

final interestsSelectionProvider =
    NotifierProvider<InterestsSelectionController, InterestsSelectionState>(
        InterestsSelectionController.new);
