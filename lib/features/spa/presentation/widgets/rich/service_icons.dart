import 'package:flutter/material.dart';

import '../../../domain/entities/spa_detail.dart';

/// The icon for a service, from its category or name.
IconData serviceIcon(SpaService service) {
  final s = '${service.category} ${service.name}'.toLowerCase();
  bool has(String word) => s.contains(word);
  if (has('facial') || has('skin')) return Icons.face_retouching_natural;
  if (has('hair')) return Icons.content_cut_rounded;
  if (has('mani') || has('pedi') || has('nail')) return Icons.brush_rounded;
  if (has('steam') || has('sauna') || has('bath')) return Icons.hot_tub_rounded;
  if (has('yoga') || has('medit')) return Icons.self_improvement_rounded;
  return Icons.spa_rounded;
}

/// The icon for something the spa says it has (Steam, Parking…).
IconData amenityIcon(String amenity) {
  final s = amenity.toLowerCase();
  bool has(String word) => s.contains(word);
  if (has('steam') || has('sauna') || has('jacuzzi')) {
    return Icons.hot_tub_rounded;
  }
  if (has('park')) return Icons.local_parking_rounded;
  if (has('shower')) return Icons.shower_rounded;
  if (has('wifi') || has('wi-fi')) return Icons.wifi_rounded;
  if (has('air') || s == 'ac') return Icons.ac_unit_rounded;
  if (has('pool')) return Icons.pool_rounded;
  if (has('lock')) return Icons.lock_rounded;
  if (has('tea') || has('coffee') || has('drink')) {
    return Icons.emoji_food_beverage_rounded;
  }
  if (has('music')) return Icons.music_note_rounded;
  if (has('wheel') || has('lift')) return Icons.accessible_rounded;
  return Icons.check_rounded;
}
