import 'package:flutter/material.dart';

import '../config/app_environment.dart';
import '../main.dart' show TrackTheme;
import '../services/haptics.dart';

/// Shared Android alert used across screens (Settings, tracker detail).
Future<void> showTrackDialog(BuildContext context, {required String title, required String body}) {
  Haptics.warning();
  final dark = Theme.of(context).brightness == Brightness.dark;
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: TrackTheme.surface(dark),
      surfaceTintColor: Colors.transparent,
      title: Text(title, style: TextStyle(color: TrackTheme.label(dark))),
      content: SingleChildScrollView(
        child: Text(body, style: TextStyle(fontSize: 13, height: 1.4, color: TrackTheme.label2(dark))),
      ),
      actions: [FilledButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('OK'))],
    ),
  );
}

/// Bundled Privacy Policy and Terms disclosures, shown when the build has no
/// external URL configured (`TRACK_PRIVACY_URL` / `TRACK_TERMS_URL`) or when the
/// device cannot open a browser. Never invents a URL that does not exist.
Future<void> showLegalSheet(BuildContext context, {required String kind}) {
  final isTerms = kind == 'terms';
  final title = isTerms ? 'Terms & Disclosures' : 'Privacy & Data Flow';
  final sections = isTerms ? _termsSections : _privacySections;
  final configuredUrl = isTerms ? AppEnvironment.termsUrl.trim() : AppEnvironment.privacyUrl.trim();
  final dark = Theme.of(context).brightness == Brightness.dark;

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * .82),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        decoration: BoxDecoration(
          color: TrackTheme.surface(dark),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(TrackTheme.radiusSheet)),
          border: Border.all(color: TrackTheme.separator(dark), width: .5),
        ),
        child: Material(
          color: Colors.transparent,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(color: TrackTheme.label3(dark), borderRadius: BorderRadius.circular(4)),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: TrackTheme.label(dark)),
                    ),
                  ),
                  TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Done')),
                ],
              ),
              Text(
                configuredUrl.isEmpty
                    ? 'In-app disclosure · no external policy URL is configured in this build'
                    : 'Configured URL: $configuredUrl',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: TrackTheme.label3(dark)),
              ),
              const SizedBox(height: 12),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: sections.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (_, i) {
                    final (heading, body) = sections[i];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          heading,
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: TrackTheme.label(dark)),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          body,
                          style: TextStyle(
                            fontSize: 12.5,
                            height: 1.45,
                            fontWeight: FontWeight.w500,
                            color: TrackTheme.label2(dark),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

const List<(String, String)> _privacySections = <(String, String)>[
  (
    'Local-first storage, no cloud backup',
    'Routines, tracker entries, focus sessions and settings are stored inside the app on this device. '
        'Android backup is turned off, so your health and habit data is never copied to Google Drive '
        'without your explicit action.',
  ),
  (
    'Health Connect (optional, read-only)',
    'When you connect Health Connect in Settings, Track Pro reads Steps, Sleep, and Weight for the last '
        '30 days to fill those trackers. Track Pro never writes to Health Connect, never reads in the '
        'background, and never overwrites a value you typed yourself.',
  ),
  (
    'Android Usage Access & Overlays (optional)',
    'Used only when you enable automatic Screen time or Focus Lock app covering. Only foreground duration '
        'or the active foreground package name is read on-device; no app content, messages, or notifications '
        'are ever read, stored, or transmitted.',
  ),
  (
    'No accounts, no analytics, no purchases',
    'Track Pro is free and has no subscriptions, in-app purchases or advertisements. It sends nothing to a '
        'server: there is no account, no purchase verification endpoint and no third-party analytics SDK. '
        'The only network use is opening links you tap (store listing, policy pages).',
  ),
  (
    'Export & complete deletion',
    'You can export your recorded history as JSON or CSV, or permanently delete all recorded user data '
        '(trackers, routines, focus sessions, and preferences) at any time from Settings → Your data.',
  ),
];

const List<(String, String)> _termsSections = <(String, String)>[
  (
    'Free application',
    'Track Pro is provided free of charge. Every feature — trackers, routines, insights, Focus Lock, '
        'widgets, exports and Health Connect sync — is available to every user, and the app contains no '
        'subscriptions, in-app purchases or trials. If a future release ever adds paid features, its terms '
        'will be updated before that release ships.',
  ),
  (
    'Informational use, not medical advice',
    'All measurements, sleep and weight trends, and cycle predictions are informational summaries computed '
        'from the numbers you log or sync. Track Pro is not a medical device and does not provide medical '
        'advice, diagnosis, or contraception.',
  ),
  (
    'Focus Lock best-effort disclosure',
    'Android does not let an ordinary app stop another app from launching. Focus Lock covers selected '
        'apps on a best-effort basis using the permissions you grant, and never covers the phone dialer, '
        'emergency call screens, or system settings.',
  ),
];
