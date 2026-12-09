import 'package:freezed_annotation/freezed_annotation.dart';

import '../domain/notice.dart';
import '../domain/notice_category.dart';

part 'notice_dto.freezed.dart';
part 'notice_dto.g.dart';

/// A notice exactly as the API sends it (snake_case JSON).
/// Kept apart from [Notice] so API changes stay inside the data layer.
@freezed
abstract class NoticeDto with _$NoticeDto {
  const NoticeDto._();

  const factory NoticeDto({
    required String id,
    required String category,
    @JsonKey(name: 'title_en') required String titleEn,
    @JsonKey(name: 'title_bn') required String titleBn,
    @JsonKey(name: 'body_en') required String bodyEn,
    @JsonKey(name: 'body_bn') required String bodyBn,
    @JsonKey(name: 'published_at') required DateTime publishedAt,
    @JsonKey(name: 'is_read') required bool isRead,
    String? link,
  }) = _NoticeDto;

  factory NoticeDto.fromJson(Map<String, dynamic> json) =>
      _$NoticeDtoFromJson(json);

  Notice toEntity() => Notice(
    id: id,
    // Unknown categories from the server fall back to "general".
    category:
        NoticeCategory.values.asNameMap()[category] ?? NoticeCategory.general,
    titleEn: titleEn,
    titleBn: titleBn,
    bodyEn: bodyEn,
    bodyBn: bodyBn,
    publishedAt: publishedAt,
    isRead: isRead,
    link: link,
  );
}

/// Body of `GET /notices`.
@freezed
abstract class NoticesResponseDto with _$NoticesResponseDto {
  const factory NoticesResponseDto({
    @JsonKey(name: 'server_time') required DateTime serverTime,
    required List<NoticeDto> notices,
  }) = _NoticesResponseDto;

  factory NoticesResponseDto.fromJson(Map<String, dynamic> json) =>
      _$NoticesResponseDtoFromJson(json);
}
