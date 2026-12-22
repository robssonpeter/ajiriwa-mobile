import 'package:flutter/material.dart';

/// Colours offered for a CV beyond a template's own palette.
const List<String> cvPresetColors = [
  '#10b981', // emerald
  '#0ea5e9', // sky
  '#6366f1', // indigo
  '#a855f7', // purple
  '#ec4899', // pink
  '#ef4444', // red
  '#f97316', // orange
  '#14b8a6', // teal
  '#475569', // slate
];

final _hex = RegExp(r'^#[0-9a-fA-F]{6}$');

/// "#10b981" as a Color; null when it is not a #rrggbb colour.
Color? colorFromHex(String? hex) {
  if (hex == null || !_hex.hasMatch(hex)) return null;
  return Color(0xFF000000 | int.parse(hex.substring(1), radix: 16));
}

/// A Color as "#rrggbb".
String hexFromColor(Color color) {
  String two(double channel) => (channel * 255).round().toRadixString(16).padLeft(2, '0');
  return '#${two(color.r)}${two(color.g)}${two(color.b)}';
}

/// The colours to offer: the template's own palette first, the current colours (so a custom one
/// stays visible), then the presets; no duplicates, only valid #rrggbb values.
List<String> cvColorChoices({List<dynamic> palette = const [], List<dynamic> current = const []}) {
  final out = <String>[];
  for (final c in [...palette, ...current, ...cvPresetColors]) {
    if (c is! String || !_hex.hasMatch(c)) continue;
    final lower = c.toLowerCase();
    if (!out.contains(lower)) out.add(lower);
  }
  return out;
}
