import 'package:freezed_annotation/freezed_annotation.dart';

part 'notice_model.freezed.dart';
part 'notice_model.g.dart';

enum NoticeFilter { all, unread }

enum NoticeCategoryFilter { all, classes, exams, general }

@freezed
abstract class Notice with _$Notice {
  const Notice._();

  const factory Notice({
    required String id,
    required String category,
    @JsonKey(name: 'title_en') required String titleEn,
    @JsonKey(name: 'title_bn') required String titleBn,
    @JsonKey(name: 'body_en') required String bodyEn,
    @JsonKey(name: 'body_bn') required String bodyBn,
    @JsonKey(name: 'published_at') required String publishedAt,
    @JsonKey(name: 'is_read') required bool isRead,
  }) = _Notice;

  factory Notice.fromJson(Map<String, dynamic> json) => _$NoticeFromJson(json);

  String titleForLocale(String languageCode) =>
      languageCode == 'bn' ? titleBn : titleEn;

  String bodyForLocale(String languageCode) =>
      languageCode == 'bn' ? bodyBn : bodyEn;
}
