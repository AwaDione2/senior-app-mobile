import 'api_client.dart';

/// One representative photo per content tag (not per item) — replaces the
/// abstract format icon on content cards per direct feedback from a product
/// presentation: seniors respond to a real photo that "jumps to the eye"
/// (e.g. a sport photo for Sport) more than an icon + label. Hosted by the
/// API (public/images/categories/) since these are fixed, reused assets —
/// same pattern as the Club lecture book PDFs.
const Map<String, String> _categoryImagePaths = {
  'Santé': '/images/categories/sante.jpg',
  'Lecture': '/images/categories/lecture.jpg',
  'Jardinage': '/images/categories/jardinage.jpg',
  'Voyage': '/images/categories/voyage.jpg',
  'Commerce': '/images/categories/commerce.jpg',
  'Informations': '/images/categories/informations.jpg',
  'Cuisine': '/images/categories/cuisine.jpg',
  'Sport': '/images/categories/sport.jpg',
  'Art & peinture': '/images/categories/art-peinture.jpg',
};

/// Bump this when a file under public/images/categories/ is swapped for a
/// different photo (same filename) — otherwise Flutter's in-memory image
/// cache keeps showing the old one until the app is fully restarted, since
/// it never re-checks a URL it has already fetched (caught live, 2026-12:
/// a Railway deploy with new photos didn't change what was on screen).
const _version = 10;

/// Null for a tag with no photo yet — callers fall back to the old
/// icon-circle treatment rather than showing a broken image.
String? categoryImageUrl(String tag) {
  final path = _categoryImagePaths[tag];
  return path == null ? null : '${apiUrl(path)}?v=$_version';
}
