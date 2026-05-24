import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class RemoteConfigService {
  final _remoteConfig = FirebaseRemoteConfig.instance;

  // Single key set — same app, same build, covers both user & agent

  static const String _keyLatestBuild = 'latest_build_number';

  int get latestBuildNumber => _remoteConfig.getInt(_keyLatestBuild);

  Future<void> init() async {
    await _remoteConfig.setConfigSettings(
      RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 10),
        minimumFetchInterval: Duration.zero, // 🔥 always fetch fresh
      ),
    );

    await _remoteConfig.fetchAndActivate();
  }

  /// Called once on app start from App.initState — covers both user & agent.
  Future<void> checkForUpdate(BuildContext context) async {
    try {
      await init();

      final info = await PackageInfo.fromPlatform();

      final currentBuild = int.tryParse(info.buildNumber) ?? 0;

      debugPrint('Current Build: $currentBuild');

      debugPrint('Latest Build: $latestBuildNumber');

      final isBelowLatestVersion = currentBuild < latestBuildNumber;

      debugPrint('Optional Update: $isBelowLatestVersion');

      if (context.mounted && isBelowLatestVersion) {
        debugPrint('Showing update dialog');

        WidgetsBinding.instance.addPostFrameCallback((_) {
          _showUpdateDialog(
            context,
            info.packageName,
          );
        });
      }
    } catch (e, stack) {
      debugPrint('Update Error: $e');
      debugPrintStack(stackTrace: stack);
    }
  }

  void _showUpdateDialog(BuildContext context, String packageName) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          child: Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(32),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(.08),
                  blurRadius: 30,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                /// Top Gradient Circle
                Container(
                  height: 92,
                  width: 92,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        colorScheme.primary.withOpacity(.15),
                        colorScheme.primary.withOpacity(.05),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Icon(
                    Icons.system_update_alt_rounded,
                    size: 42,
                    color: colorScheme.primary,
                  ),
                ),

                const SizedBox(height: 28),

                /// Title
                Text(
                  'Update Available',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -.5,
                    color: colorScheme.onSurface,
                  ),
                ),

                const SizedBox(height: 14),

                /// Subtitle
                Text(
                  'A new version is available with improvements and bug fixes. Please update for the best experience.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    height: 1.6,
                  ),
                ),

                const SizedBox(height: 28),

                /// Update Button
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => _openStore(packageName),
                    style: FilledButton.styleFrom(
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: colorScheme.primary,
                      foregroundColor: colorScheme.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.download_rounded, size: 20),
                        SizedBox(width: 10),
                        Text(
                          'Update Now',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                /// Version label
                Text(
                  'New version available on Play Store',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colorScheme.outline,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _openStore(String packageName) async {
    final uri = Uri.parse(
      'https://play.google.com/store/apps/details?id=$packageName',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
