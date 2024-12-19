import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

/// Converts a timestamp to a localized "time ago" string.
String getTimeAgo(DateTime timeThen, BuildContext context) {
  final DateTime timeNow = DateTime.now();
  final Duration difference = timeNow.difference(timeThen);

  final int minutesAgo = difference.inMinutes;
  final int hoursAgo = difference.inHours;
  final int daysAgo = difference.inDays;

  if (minutesAgo <= 1) {
    return AppLocalizations.of(context)!.time_just_now;
  } else if (minutesAgo < 60) {
    return AppLocalizations.of(context)!.time_min_ago(minutesAgo);
  } else if (hoursAgo < 24) {
    return AppLocalizations.of(context)!.time_hour_ago(hoursAgo);
  } else if (daysAgo < 30) {
    return AppLocalizations.of(context)!.time_days_ago(daysAgo);
  } else if (daysAgo < 365) {
    final int monthsAgo = (daysAgo / 30).floor();
    return AppLocalizations.of(context)!.time_months_ago(monthsAgo);
  } else {
    final int yearsAgo = (daysAgo / 365).floor();
    return AppLocalizations.of(context)!.time_years_ago(yearsAgo);
  }
}
