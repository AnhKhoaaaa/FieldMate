import 'package:app/platform/push.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('tên topic theo contracts/README.md', () {
    expect(topicFor('thua-mau'), 'field-thua-mau');
  });

  group('tin "có dữ liệu mới"', () {
    Future<(bool, int)> run(Map<String, dynamic> data) async {
      var calls = 0;
      final handled = await handlePush(data, fieldId: 'thua-mau', onDataUpdated: () async => calls++);
      return (handled, calls);
    }

    test('đúng thửa: tải lại đúng một lần', () async {
      expect(await run({'type': 'data_updated', 'field_id': 'thua-mau', 'date': '2026-11-10'}), (true, 1));
    });

    test('không ghi thửa: coi là cho mọi thửa', () async {
      expect(await run({'type': 'data_updated'}), (true, 1));
    });

    test('thửa khác: bỏ qua', () async {
      expect(await run({'type': 'data_updated', 'field_id': 'thua-khac'}), (false, 0));
    });

    test('loại tin lạ hoặc tin rỗng: bỏ qua', () async {
      expect(await run({'type': 'quang_cao'}), (false, 0));
      expect(await run({}), (false, 0));
    });
  });
}
