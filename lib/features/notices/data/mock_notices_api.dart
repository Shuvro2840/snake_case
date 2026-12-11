import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/notice_model.dart';
import '../domain/notices_repository.dart';
import 'local_read_storage.dart';

class NoticeApiException implements Exception {
  const NoticeApiException(this.message);
  final String message;

  @override
  String toString() => message;
}

class MockNoticesApi {
  MockNoticesApi({
    required LocalReadStorage storage,
    this.assetPath = 'assets/data/notices.json',
  }) : _storage = storage;

  final LocalReadStorage _storage;
  final String assetPath;

  List<Notice>? _noticesCache;
  bool _failNextLoad = false;
  bool _failNextSave = false;

  void failNextLoadOnce() {
    _failNextLoad = true;
  }

  void failNextSaveOnce() {
    _failNextSave = true;
  }

  Future<void> _ensureLoaded() async {
    if (_noticesCache != null) return;

    final raw = await rootBundle.loadString(assetPath);
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final rawList = (decoded['notices'] as List<dynamic>? ?? const []);
    final persistedReadIds = _storage.loadReadIds();

    _noticesCache = rawList.map((item) {
      final notice = Notice.fromJson(item as Map<String, dynamic>);
      final isRead = notice.isRead || persistedReadIds.contains(notice.id);
      return notice.copyWith(isRead: isRead);
    }).toList();
  }

  Future<void> _persistReadIds() async {
    final cache = _noticesCache ?? const <Notice>[];
    final readIds = cache.where((n) => n.isRead).map((n) => n.id).toSet();
    await _storage.saveReadIds(readIds);
  }

  /// Simulates `GET /notices` and `GET /notices?filter=unread`.
  Future<NoticesPage> fetchNotices({
    bool unreadOnly = false,
    Duration delay = const Duration(milliseconds: 500),
  }) async {
    await Future<void>.delayed(delay);

    if (_failNextLoad) {
      _failNextLoad = false;
      throw const NoticeApiException('Failed to fetch notices');
    }

    await _ensureLoaded();
    final all = _noticesCache ?? const <Notice>[];
    final filtered = unreadOnly
        ? all.where((n) => !n.isRead).toList()
        : List<Notice>.of(all);

    return NoticesPage(
      serverTime: DateTime.now().toUtc().toIso8601String(),
      notices: filtered,
    );
  }

  /// Simulates `POST /notices/{id}/read`.
  Future<Notice> markNoticeRead(
    String id, {
    Duration delay = const Duration(milliseconds: 500),
  }) async {
    await Future<void>.delayed(delay);

    if (_failNextSave) {
      _failNextSave = false;
      throw const NoticeApiException('Failed to mark notice as read');
    }

    await _ensureLoaded();
    final list = _noticesCache!;
    final index = list.indexWhere((n) => n.id == id);
    if (index == -1) {
      throw const NoticeApiException('Notice not found');
    }

    final updated = list[index].copyWith(isRead: true);
    list[index] = updated;
    await _persistReadIds();
    return updated;
  }

  /// Simulates `POST /notices/read-all`.
  Future<int> markAllNoticesRead({
    Duration delay = const Duration(milliseconds: 500),
  }) async {
    await Future<void>.delayed(delay);

    if (_failNextSave) {
      _failNextSave = false;
      throw const NoticeApiException('Failed to mark all notices as read');
    }

    await _ensureLoaded();
    final list = _noticesCache!;
    var updatedCount = 0;

    for (var i = 0; i < list.length; i++) {
      if (!list[i].isRead) {
        list[i] = list[i].copyWith(isRead: true);
        updatedCount++;
      }
    }

    if (updatedCount > 0) {
      await _persistReadIds();
    }
    return updatedCount;
  }
}
