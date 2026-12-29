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
const _version = 12;

/// Null for a tag with no photo yet — callers fall back to the old
/// icon-circle treatment rather than showing a broken image.
String? categoryImageUrl(String tag) {
  final path = _categoryImagePaths[tag];
  return path == null ? null : '${apiUrl(path)}?v=$_version';
}

/// Separate, uncropped photo per centre d'intérêt for the onboarding grid
/// (InterestCardGrid) — the files above are pre-cropped to the home
/// content-card's ~2.8:1 strip, which looks badly cut off on the grid's much
/// taller card (direct feedback, 2026-12: "les images avaient été coupées
/// pour la page d'accueil, retrouve leur version originale pour cette
/// page"). Covers a few onboarding-only options (Spiritualité, Bénévolat,
/// Jeux de réflexion, Autre) that have no home content card at all.
const Map<String, String> _categoryTileImagePaths = {
  'Lecture': '/images/categories/lecture-tile.jpg',
  'Voyage': '/images/categories/voyage-tile.jpg',
  'Commerce': '/images/categories/commerce-tile.jpg',
  'Sport': '/images/categories/sport-tile.jpg',
  'Art & peinture': '/images/categories/art-peinture-tile.jpg',
  'Spiritualité': '/images/categories/spiritualite-tile.jpg',
  'Bénévolat': '/images/categories/benevolat-tile.jpg',
  'Jeux de réflexion': '/images/categories/jeux-de-reflexion-tile.jpg',
  'Santé': '/images/categories/sante-tile.jpg',
  'Informations': '/images/categories/informations-tile.jpg',
  'Autre': '/images/categories/autre-tile.jpg',
};

/// Null for Jardinage and Cuisine only — their originals (sent directly in
/// chat, never downloaded to a file) were lost when the scratchpad was
/// cleared between sessions, before a full-size copy could be saved under
/// public/. They fall back to the icon tile until re-sent. See
/// _categoryImagePaths above for the home-card equivalents, unaffected by
/// this.
String? categoryTileImageUrl(String tag) {
  final path = _categoryTileImagePaths[tag];
  return path == null ? null : '${apiUrl(path)}?v=$_version';
}
