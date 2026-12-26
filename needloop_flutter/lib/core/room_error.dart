import 'package:needloop_client/needloop_client.dart';

/// Converts endpoint and stream errors into concise messages safe for UI display.
String formatNeedloopError(Object error) {
  if (error is NeedloopException) {
    return error.message;
  }
  if (error is ServerpodClientException) {
    final msg = error.message.trim();
    if (msg.isNotEmpty) {
      return msg;
    }
    return 'Cannot reach the needloop server. Check that it is running.';
  }
  final raw = error.toString();
  if (raw.contains('SocketException') || raw.contains('Failed to fetch')) {
    return 'Connection lost. Check your network and try again.';
  }
  return 'Something went wrong. Please try again.';
}
