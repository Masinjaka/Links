import 'package:flutter/material.dart';

/// Calm family for headlines that sit over pictures, like the link details
/// title (regular and 600 only).
const linkVaultTitleFamily = 'NunitoSans';

/// Type scale modelled on Spotify's: 32 page titles, 24 screen titles,
/// 18 sheet and card titles, 16 primary text, 14 secondary text, 12
/// metadata and 11 for the smallest labels.
TextTheme buildLinkVaultTextTheme({
  required Color ink,
  required Color secondary,
}) {
  const bodyFamily = 'Nunito';
  const displayFamily = 'Oswald';
  return TextTheme(
    displayLarge: TextStyle(
      fontFamily: displayFamily,
      fontSize: 32,
      fontWeight: FontWeight.w700,
      height: 1,
      color: ink,
    ),
    displayMedium: TextStyle(
      fontFamily: displayFamily,
      fontSize: 28,
      fontWeight: FontWeight.w500,
      height: 1,
      color: ink,
    ),
    headlineLarge: TextStyle(
      fontFamily: bodyFamily,
      fontSize: 24,
      fontWeight: FontWeight.w700,
      height: 1.1,
      color: ink,
    ),
    headlineMedium: TextStyle(
      fontFamily: bodyFamily,
      fontSize: 22,
      fontWeight: FontWeight.w700,
      height: 1.15,
      color: ink,
    ),
    headlineSmall: TextStyle(
      fontFamily: bodyFamily,
      fontSize: 18,
      fontWeight: FontWeight.w700,
      height: 1.2,
      color: ink,
    ),
    titleLarge: TextStyle(
      fontFamily: bodyFamily,
      fontSize: 18,
      fontWeight: FontWeight.w700,
      height: 1.2,
      color: ink,
    ),
    titleMedium: TextStyle(
      fontFamily: bodyFamily,
      fontSize: 16,
      fontWeight: FontWeight.w700,
      height: 1.25,
      color: ink,
    ),
    titleSmall: TextStyle(
      fontFamily: bodyFamily,
      fontSize: 14,
      fontWeight: FontWeight.w700,
      height: 1.25,
      color: ink,
    ),
    bodyLarge: TextStyle(
      fontFamily: bodyFamily,
      fontSize: 16,
      fontWeight: FontWeight.w400,
      height: 1.4,
      color: ink,
    ),
    bodyMedium: TextStyle(
      fontFamily: bodyFamily,
      fontSize: 14,
      fontWeight: FontWeight.w400,
      height: 1.45,
      color: ink,
    ),
    bodySmall: TextStyle(
      fontFamily: bodyFamily,
      fontSize: 13,
      fontWeight: FontWeight.w400,
      height: 1.4,
      color: secondary,
    ),
    labelLarge: TextStyle(
      fontFamily: bodyFamily,
      fontSize: 14,
      fontWeight: FontWeight.w600,
      height: 1.2,
      color: ink,
    ),
    labelMedium: TextStyle(
      fontFamily: bodyFamily,
      fontSize: 12,
      fontWeight: FontWeight.w600,
      height: 1.2,
      color: ink,
    ),
    labelSmall: TextStyle(
      fontFamily: bodyFamily,
      fontSize: 11,
      fontWeight: FontWeight.w600,
      height: 1.1,
      color: ink,
    ),
  );
}
