import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../screens/document/document_viewer_screen.dart';

/// DocumentLauncher
/// -----------------
/// Opens Cloudinary-hosted documents (PDFs, images) from their secureUrl,
/// e.g. when a user taps a document_list_tile / document_upload_tile.
///
/// Returns false instead of throwing if the URL can't be launched
/// (no matching app, invalid URL, etc), so callers can show a snackbar
/// like "Couldn't open document" without a try/catch at every call site.
class DocumentLauncher {
  /// Opens the given Cloudinary secureUrl in the device's default handler
  /// (browser for PDFs/images, unless a native viewer is registered).
  static Future<bool> open(String secureUrl) async {
    final uri = Uri.tryParse(secureUrl.trim());
    if (uri == null || !uri.hasScheme) return false;

    // canLaunchUrl() returns false on Android 11+ unless the manifest
    // declares <queries>, so try launching directly instead of checking.
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        return true;
      }
    } catch (_) {
      // Fall through to the platform default below.
    }
    try {
      return await launchUrl(uri, mode: LaunchMode.platformDefault);
    } catch (_) {
      return false;
    }
  }

  /// Opens the document inside the app with [DocumentViewerScreen].
  /// PDFs, images and .xlsx files render in-app on phone, web and desktop,
  /// so no external app is needed. Other file types show an
  /// "Open in Browser" button inside the viewer.
  static Future<void> view(BuildContext context,
      {required String url, String? name}) async {
    final cleanUrl = url.trim();
    if (cleanUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('This document has no file link')));
      return;
    }
    var title = (name ?? '').trim();
    if (title.isEmpty) {
      final uri = Uri.tryParse(cleanUrl);
      final segments = uri?.pathSegments ?? const <String>[];
      title = segments.isNotEmpty
          ? Uri.decodeComponent(segments.last)
          : 'Document';
    }
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => DocumentViewerScreen(name: title, url: cleanUrl),
    ));
  }

  /// Opens a document record's URL directly from the Map returned by
  /// DocumentService.getDocument() / streamDocuments().
  static Future<bool> openDocument(Map<String, dynamic> document) {
    final url = document['secureUrl'] as String?;
    if (url == null || url.isEmpty) {
      return Future.value(false);
    }
    return open(url);
  }
}