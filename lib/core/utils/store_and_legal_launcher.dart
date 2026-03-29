import 'dart:io';

import 'package:flutter/material.dart';
import 'package:tambola_master_house/core/constants/app_legal_urls.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens [url] in the user’s browser. Does not use [canLaunchUrl] first — on
/// Android 11+ it often returns false even when a browser is installed.
Future<void> launchPrivacyPolicy(BuildContext context) =>
    _openExternalUrl(context, HostedLegalUrls.privacyPolicy);

Future<void> launchTermsOfService(BuildContext context) =>
    _openExternalUrl(context, HostedLegalUrls.termsOfService);

Future<void> _openExternalUrl(BuildContext context, String url) async {
  final uri = Uri.tryParse(url);
  if (uri == null || !(uri.isScheme('https') || uri.isScheme('http'))) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid link configuration.')),
      );
    }
    return;
  }

  try {
    final ok = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No app found to open this link. Install a browser.'),
        ),
      );
    }
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open link: $e')),
      );
    }
  }
}

Future<void> launchStoreListing(BuildContext context) async {
  Future<bool> tryOpen(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  if (Platform.isAndroid) {
    final id = AppStoreListing.androidApplicationId;
    final market = Uri.parse('market://details?id=$id');
    final web = Uri.parse(AppStoreListing.playStoreListingUrl);
    final search = Uri.parse(AppStoreListing.playStoreSearchUrl);
    if (await tryOpen(market)) return;
    if (await tryOpen(web)) return;
    if (await tryOpen(search)) return;
  } else {
    final iosId = AppStoreListing.iosAppStoreId.trim();
    if (iosId.isNotEmpty) {
      final appUri = Uri.parse('itms-apps://itunes.apple.com/app/id$iosId');
      final webUri = Uri.parse('https://apps.apple.com/app/id$iosId');
      if (await tryOpen(appUri)) return;
      if (await tryOpen(webUri)) return;
    } else {
      final search =
          Uri.parse(AppStoreListing.iosAppStoreSearchUrl);
      if (await tryOpen(search)) return;
    }
  }

  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Could not open the store. On Android, install Google Play or use a browser.',
        ),
      ),
    );
  }
}
