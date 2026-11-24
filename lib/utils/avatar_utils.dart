import 'package:flutter/material.dart';

class AvatarUtils {
  static const List<IconData> availableAvatars = [
    Icons.person_rounded,
    Icons.face_rounded,
    Icons.face_retouching_natural_rounded,
    Icons.spa_rounded,
    Icons.favorite_rounded,
  ];

  static IconData getAvatarIcon(int index) {
    if (index >= 0 && index < availableAvatars.length) {
      return availableAvatars[index];
    }
    return availableAvatars[0];
  }
}