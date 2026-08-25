import 'package:url_launcher/url_launcher.dart';

/// Opens an attachment's backend-provided `fileUrl` in an external app
/// (device browser/media player/PDF viewer) so recordings can be listened
/// to and documents viewed — Flutter has no built-in audio/PDF player.
/// The URL is used exactly as returned by the backend; nothing is
/// constructed or guessed locally (CLAUDE.md Phase 10 Part H/J).
Future<bool> openAttachmentUrl(String fileUrl) {
  final uri = Uri.tryParse(fileUrl);
  if (uri == null) return Future.value(false);
  return launchUrl(uri, mode: LaunchMode.externalApplication);
}
