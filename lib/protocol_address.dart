/// The address shown in the network protocol for a request: only the kind of
/// page it was for. The host, path segments, IDs and query of the real address
/// never reach the protocol.
String protocolAddress(String raw) {
  final path = Uri.tryParse(raw)?.path.toLowerCase() ?? '';
  final parts = path.split('/').toSet();
  if (parts.contains('auth')) {
    return '/auth/login';
  }
  if (parts.contains('grade') ||
      parts.contains('grades') ||
      parts.contains('evaluation')) {
    return '/grades';
  }
  if (parts.contains('calendar') || parts.contains('timetable')) {
    return '/timetable';
  }
  if (parts.contains('absence') || parts.contains('absences')) {
    return '/absences';
  }
  if (parts.contains('notification') || parts.contains('notifications')) {
    return '/notifications';
  }
  if (parts.contains('dashboard') ||
      parts.contains('homework&klasse') ||
      parts.contains('homework')) {
    return '/homework';
  }
  if (parts.contains('message') || parts.contains('messages')) {
    return '/messages';
  }
  if (parts.contains('coursecontent') || parts.contains('materials')) {
    return '/materials';
  }
  if (parts.contains('certificate')) {
    return '/certificate';
  }
  return '/unknown';
}
