import 'package:eafind/services/notification_token_sync.dart';
import 'package:eafind/services/push_notification_service.dart';
import 'package:eafind/theme/app_palette.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart' show openAppSettings;
import 'package:shared_preferences/shared_preferences.dart';

/// Push notifications are optional. The app never asks at launch: after
/// sign-in it explains once what notifications are for, and only shows the
/// system prompt if the user chooses "Turn on". The menu's Notifications
/// entry lets them change their mind later.
class NotificationConsent {
  NotificationConsent._();

  static const _askedKey = 'notification_consent_asked_v1';

  /// Once per install, after sign-in. Already allowed: just syncs the token.
  /// Already refused, or asked before: does nothing.
  static Future<void> maybeAsk(BuildContext context, {String? userId}) async {
    if (kIsWeb) return;
    try {
      final permission = await PushNotificationService.permission();
      if (permission == NotificationPermission.granted) {
        if (userId != null) await NotificationTokenSync.syncOnce(userId);
        return;
      }
      if (permission == NotificationPermission.denied) return;

      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool(_askedKey) ?? false) return;
      await prefs.setBool(_askedKey, true);

      if (!context.mounted) return;
      final turnOn = await _explain(context);
      if (turnOn == true) await _enable(userId);
    } catch (e) {
      debugPrint('NotificationConsent.maybeAsk failed: $e');
    }
  }

  /// The menu's Notifications entry. Not asked yet: shows the system
  /// prompt. Otherwise opens Settings, where the user can switch them on or
  /// off. Only ever runs because the user tapped it.
  static Future<void> openFromMenu(BuildContext context,
      {String? userId}) async {
    if (kIsWeb) return;
    final permission = await PushNotificationService.permission();
    if (permission == NotificationPermission.notAsked) {
      await _enable(userId);
    } else {
      await openAppSettings();
    }
  }

  static Future<void> _enable(String? userId) async {
    final allowed = await PushNotificationService.askUserPermission();
    if (allowed && userId != null) {
      await NotificationTokenSync.syncOnce(userId);
    }
  }

  static Future<bool?> _explain(BuildContext context) {
    final palette = context.palette;
    return showModalBottomSheet<bool>(
      context: context,
      backgroundColor: palette.paper,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: palette.inkMuted.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: palette.primaryFill.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.notifications_active_rounded,
                    color: palette.accent, size: 26),
              ),
              const SizedBox(height: 14),
              Text(
                'Stay in the loop',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: palette.ink),
              ),
              const SizedBox(height: 8),
              Text(
                'Get notified about new messages, inspection updates and '
                'homes that match your search alerts. You can change this '
                'any time in the menu.',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 14, height: 1.45, color: palette.inkSoft),
              ),
              const SizedBox(height: 22),
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: palette.primaryFill,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('Turn on notifications',
                      style:
                          TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                ),
              ),
              const SizedBox(height: 6),
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text('Not now',
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: palette.inkSoft)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
