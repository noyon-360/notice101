import 'package:freezed_annotation/freezed_annotation.dart';

import 'notice_category.dart';

part 'notice.freezed.dart';

/// One notice as the app uses it. Immutable: changes go through [copyWith].
/// It carries both languages so switching EN/BN needs no new fetch.
@freezed
abstract class Notice with _$Notice {
  const Notice._();

  const factory Notice({
    required String id,
    required NoticeCategory category,
    required String titleEn,
    required String titleBn,
    required String bodyEn,
    required String bodyBn,
    required DateTime publishedAt,
    required bool isRead,
    String? link,
  }) = _Notice;

  String title(String languageCode) => languageCode == 'bn' ? titleBn : titleEn;

  String body(String languageCode) => languageCode == 'bn' ? bodyBn : bodyEn;
}
