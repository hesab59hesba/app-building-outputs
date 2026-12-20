import 'package:flutter/material.dart';

(Color, Color) toneColors(ColorScheme scheme, int tone) {
  return switch (tone % 3) {
    0 => (scheme.primaryContainer, scheme.onPrimaryContainer),
    1 => (scheme.secondaryContainer, scheme.onSecondaryContainer),
    _ => (scheme.tertiaryContainer, scheme.onTertiaryContainer),
  };
}
