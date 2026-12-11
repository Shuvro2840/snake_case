import '../domain/notice_model.dart';
import '../domain/notices_repository.dart';
import 'mock_notices_api.dart';

class NoticesRepositoryImpl implements NoticesRepository {
  NoticesRepositoryImpl(this._api);

  final MockNoticesApi _api;

  @override
  Future<NoticesPage> getNotices({
    bool unreadOnly = false,
    Duration delay = const Duration(milliseconds: 500),
  }) {
    return _api.fetchNotices(unreadOnly: unreadOnly, delay: delay);
  }

  @override
  Future<Notice> markAsRead(
    String id, {
    Duration delay = const Duration(milliseconds: 500),
  }) {
    return _api.markNoticeRead(id, delay: delay);
  }

  @override
  Future<int> markAllAsRead({
    Duration delay = const Duration(milliseconds: 500),
  }) {
    return _api.markAllNoticesRead(delay: delay);
  }

  @override
  void failNextLoadOnce() => _api.failNextLoadOnce();

  @override
  void failNextSaveOnce() => _api.failNextSaveOnce();
}
