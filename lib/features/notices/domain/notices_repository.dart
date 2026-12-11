import 'notice_model.dart';

class NoticesPage {
  const NoticesPage({required this.serverTime, required this.notices});

  final String serverTime;
  final List<Notice> notices;
}

abstract class NoticesRepository {
  Future<NoticesPage> getNotices({
    bool unreadOnly = false,
    Duration delay = const Duration(milliseconds: 500),
  });

  Future<Notice> markAsRead(
    String id, {
    Duration delay = const Duration(milliseconds: 500),
  });

  Future<int> markAllAsRead({
    Duration delay = const Duration(milliseconds: 500),
  });

  void failNextLoadOnce();
  void failNextSaveOnce();
}
