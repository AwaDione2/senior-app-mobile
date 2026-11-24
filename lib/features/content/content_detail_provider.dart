import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../auth/auth_provider.dart';
import '../home/home_provider.dart';

/// GET /content/:id — the single item behind a tap on a `_ContentCard`.
final contentDetailProvider =
    FutureProvider.family<ContentItem, String>((ref, id) async {
  final token = ref.watch(authTokenProvider);
  final res = await ApiClient(token: token).get('/content/$id');
  return ContentItem.fromJson(res);
});
