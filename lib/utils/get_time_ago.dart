import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

String getTimeAgo(DateTime timeThen, BuildContext context) {
  DateTime timeNow = DateTime.now();
  int timeAgo = timeNow.difference(timeThen).inMinutes;

  if (timeAgo <= 1) {
    return AppLocalizations.of(context)!.time_just_now;
  } else if (timeAgo < 60) {
    return "$timeAgo ${AppLocalizations.of(context)!.time_min_ago}";
  } else if (timeAgo < 1440) {
    return "${(timeAgo / 60).round()} ${AppLocalizations.of(context)!.time_hour_ago}";
  } else if (timeAgo < 43829.0639) {
    return "${(timeAgo / 60).round()} ${AppLocalizations.of(context)!.time_days_ago}";
  } else if (timeAgo < 525948.766) {
    return "${(timeAgo / 43829.0639).round()} ${AppLocalizations.of(context)!.time_months_ago}";
  } else {
    return "${(timeAgo / 525948.766).round()} ${AppLocalizations.of(context)!.time_years_ago}";
  }
}
