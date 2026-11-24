import 'package:flutter/material.dart';

/// Material icon per centre d'intérêt / sujet à débattre option — simple,
/// monochrome, consistent with the rest of the app (nav bar, Forum format
/// icons), not a photo/avatar. Shared between Centres d'intérêt (onboarding)
/// and the Profil screen, which both show these chips.
IconData? chipIconFor(String option) {
  switch (option) {
    case 'Sport':
      return Icons.sports_soccer;
    case 'Art & peinture':
      return Icons.palette_outlined;
    case 'Lecture':
      return Icons.menu_book_outlined;
    case 'Cuisine':
      return Icons.restaurant_outlined;
    case 'Jardinage':
      return Icons.grass_outlined;
    case 'Spiritualité':
      return Icons.self_improvement_outlined;
    case 'Voyage':
      return Icons.flight_outlined;
    case 'Bénévolat':
      return Icons.volunteer_activism_outlined;
    case 'Jeux de réflexion':
      return Icons.extension_outlined;
    case 'Santé':
      return Icons.health_and_safety_outlined;
    case 'Informations':
      return Icons.newspaper_outlined;
    case 'Mariage':
      return Icons.favorite_outline;
    case 'Baptême':
      return Icons.water_drop_outlined;
    case 'Commerce':
      return Icons.storefront_outlined;
    case 'Bien-être':
      return Icons.spa_outlined;
    case 'Autre':
      return Icons.more_horiz;
    default:
      return null;
  }
}
