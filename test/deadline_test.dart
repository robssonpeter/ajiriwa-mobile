import 'package:ajiriwa/core/utils/deadline.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 21, 15, 30);

  test('a deadline in the past has passed', () {
    expect(isDeadlinePassed('2026-12-05', now: now), isTrue);
    expect(isDeadlinePassed('2026-12-20 23:59:59', now: now), isTrue);
  });

  test('the job stays open through its deadline day', () {
    expect(isDeadlinePassed('2026-12-21', now: now), isFalse);
    expect(isDeadlinePassed('2026-12-22', now: now), isFalse);
  });

  test('a missing or unreadable deadline never hides an open job', () {
    expect(isDeadlinePassed(null, now: now), isFalse);
    expect(isDeadlinePassed('', now: now), isFalse);
    expect(isDeadlinePassed('soon', now: now), isFalse);
  });
}
