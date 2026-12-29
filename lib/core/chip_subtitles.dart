/// One short descriptive line per centre d'intérêt, shown under the title
/// on the onboarding grid cards (see InterestCardGrid) — same idea as a
/// photo app's category tiles, so a senior recognizes the activity even
/// faster than from the label alone.
String? chipSubtitleFor(String option) {
  switch (option) {
    case 'Sport':
      return 'Activités physiques et bien-être';
    case 'Art & peinture':
      return 'Créativité et expression';
    case 'Lecture':
      return 'Livres et littérature';
    case 'Cuisine':
      return 'Recettes et gastronomie';
    case 'Jardinage':
      return 'Plantes et potager';
    case 'Voyage':
      return 'Découvertes et escapades';
    case 'Santé':
      return 'Prévention et vitalité';
    case 'Informations':
      return 'Actualité et savoir';
    case 'Spiritualité':
      return 'Foi et sérénité';
    case 'Bénévolat':
      return 'Partage et solidarité';
    case 'Jeux de réflexion':
      return 'Mémoire et stratégie';
    case 'Autre':
      return 'Un autre centre d\'intérêt';
    default:
      return null;
  }
}
