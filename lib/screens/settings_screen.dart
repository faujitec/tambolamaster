import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tambola_master_house/core/utils/store_and_legal_launcher.dart';
import 'package:tambola_master_house/core/utils/ui_feedback.dart';
import 'package:tambola_master_house/providers/settings_provider.dart';
import 'package:tambola_master_house/widgets/app_banner_ad.dart';
import 'package:tambola_master_house/widgets/neu_surface.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const double _rowMinHeight = 48;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        const Center(child: AppBannerAd()),
        const SizedBox(height: 10),
        _ToggleRow(
          title: 'VOICE ANNOUNCEMENTS',
          value: settings.voiceAnnouncement,
          onChanged: (v) => settings.setVoiceAnnouncement(v),
          minHeight: _rowMinHeight,
        ),
        const SizedBox(height: 10),
        _ToggleRow(
          title: 'DARK MODE',
          value: settings.darkMode,
          onChanged: (v) => settings.setDarkMode(v),
          minHeight: _rowMinHeight,
        ),
        const SizedBox(height: 10),
        NeuSurface(
          style: NeuStyle.raised,
          borderRadius: BorderRadius.circular(14),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _rowMinHeight),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Expanded(
                  child: Text(
                    'AUTO INTERVAL',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                DropdownButton<int>(
                  value: settings.autoIntervalSeconds,
                  items: const [
                    DropdownMenuItem(value: 3, child: Text('3s')),
                    DropdownMenuItem(value: 5, child: Text('5s')),
                    DropdownMenuItem(value: 10, child: Text('10s')),
                  ],
                  onChanged: (v) {
                    if (v == null) return;
                    playUiClick();
                    settings.setAutoIntervalSeconds(v);
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        _ExternalLinkRow(
          title: 'PRIVACY POLICY',
          minHeight: _rowMinHeight,
          onTap: () => launchPrivacyPolicy(context),
        ),
        const SizedBox(height: 10),
        _ExternalLinkRow(
          title: 'TERMS OF SERVICE',
          minHeight: _rowMinHeight,
          onTap: () => launchTermsOfService(context),
        ),
        const SizedBox(height: 10),
        _ExternalLinkRow(
          title: 'RATE THE APP',
          minHeight: _rowMinHeight,
          onTap: () => launchStoreListing(context),
        ),
      ],
    );
  }
}

class _ExternalLinkRow extends StatelessWidget {
  const _ExternalLinkRow({
    required this.title,
    required this.onTap,
    required this.minHeight,
  });

  final String title;
  final VoidCallback onTap;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurface.withValues(
          alpha: 0.45,
        );
    return NeuSurface(
      style: NeuStyle.raised,
      borderRadius: BorderRadius.circular(14),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            playUiClick();
            onTap();
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: minHeight),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, size: 24, color: muted),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.title,
    required this.value,
    required this.onChanged,
    required this.minHeight,
  });

  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    return NeuSurface(
      style: NeuStyle.raised,
      borderRadius: BorderRadius.circular(14),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            Switch.adaptive(
            value: value,
            onChanged: (v) {
              playUiClick();
              onChanged(v);
            },
          ),
          ],
        ),
      ),
    );
  }
}
