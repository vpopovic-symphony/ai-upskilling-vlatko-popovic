import 'package:flutter/material.dart';

/// Centralized icon definitions
/// NEVER hardcode icons in widgets - always reference these
abstract class AppIcons {
  // Navigation
  static const IconData home = Icons.home;
  static const IconData back = Icons.arrow_back;
  static const IconData menu = Icons.menu;
  static const IconData close = Icons.close;

  // Actions
  static const IconData add = Icons.add;
  static const IconData edit = Icons.edit;
  static const IconData delete = Icons.delete;
  static const IconData save = Icons.save;
  static const IconData cancel = Icons.cancel;
  static const IconData check = Icons.check;
  static const IconData search = Icons.search;

  // Status
  static const IconData error = Icons.error;
  static const IconData warning = Icons.warning;
  static const IconData info = Icons.info;
  static const IconData success = Icons.check_circle;

  // Arrows
  static const IconData arrowForward = Icons.arrow_forward;
  static const IconData arrowDown = Icons.arrow_downward;
  static const IconData arrowUp = Icons.arrow_upward;

  // More
  static const IconData more = Icons.more_vert;
  static const IconData settings = Icons.settings;
}
