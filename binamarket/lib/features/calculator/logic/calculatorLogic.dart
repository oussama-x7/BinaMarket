import 'package:flutter/material.dart';

/// Pure UI visual metadata for material cards.
class MaterialEstimate {
  final String id;
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  final String title;
  final String subtitle;
  final String tagText;
  final String quantityText;
  final String priceRangeText;

  const MaterialEstimate({
    required this.id,
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    required this.title,
    required this.subtitle,
    required this.tagText,
    required this.quantityText,
    required this.priceRangeText,
  });
}
