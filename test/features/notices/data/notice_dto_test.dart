import 'package:flutter_test/flutter_test.dart';
import 'package:notice101/features/notices/data/notice_dto.dart';
import 'package:notice101/features/notices/domain/notice_category.dart';

void main() {
  Map<String, dynamic> json({String category = 'exams', String? link}) => {
    'id': 'n01',
    'category': category,
    'title_en': 'Exam routine published',
    'title_bn': 'পরীক্ষার রুটিন প্রকাশিত হয়েছে',
    'body_en': 'Body',
    'body_bn': 'বিবরণ',
    'published_at': '2026-12-09T10:00:00+06:00',
    'is_read': false,
    'link': ?link,
  };

  test('maps snake_case JSON to the Notice entity', () {
    final notice = NoticeDto.fromJson(json(link: 'https://example.com/a'))
        .toEntity();

    expect(notice.id, 'n01');
    expect(notice.category, NoticeCategory.exams);
    expect(notice.isRead, isFalse);
    expect(notice.link, 'https://example.com/a');
    expect(notice.publishedAt, DateTime.utc(2026, 12, 9, 4));
  });

  test('picks the title and body for the language', () {
    final notice = NoticeDto.fromJson(json()).toEntity();

    expect(notice.title('en'), 'Exam routine published');
    expect(notice.title('bn'), 'পরীক্ষার রুটিন প্রকাশিত হয়েছে');
    expect(notice.body('bn'), 'বিবরণ');
  });

  test('link is optional', () {
    expect(NoticeDto.fromJson(json()).toEntity().link, isNull);
  });

  test('an unknown category falls back to general', () {
    final notice = NoticeDto.fromJson(json(category: 'sports')).toEntity();

    expect(notice.category, NoticeCategory.general);
  });
}
