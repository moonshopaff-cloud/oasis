import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oasis/services/supabase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _MockSupabaseClient extends Mock implements SupabaseClient {}

void main() {
  setUp(() {
    SupabaseService.resetForTesting();
  });

  test('dataList safely casts lists of maps', () {
    expect(SupabaseService.dataList(null), isEmpty);
    expect(SupabaseService.dataList(const []), isEmpty);

    final list = [
      {'id': 1},
      {'id': 2},
    ];
    expect(SupabaseService.dataList(list), list);
  });

  test('dataMap returns null when payload is not a map', () {
    expect(SupabaseService.dataMap(null), isNull);
    expect(SupabaseService.dataMap({'id': 1}), {'id': 1});
  });

  test('injectClient enables custom clients for tests', () {
    final mockClient = _MockSupabaseClient();
    SupabaseService.injectClient(mockClient, simulated: true);

    expect(SupabaseService.isSimulated, isTrue);
    expect(SupabaseService.clientOrNull, mockClient);
  });
}
