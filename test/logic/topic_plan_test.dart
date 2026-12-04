import 'package:flutter_test/flutter_test.dart';
import 'package:newsphone_competitions/logic/blocs/notifications/topic_plan.dart';

void main() {
  const ant1 = {'allTopic', 'CashTopic'};
  const open = {'14800_all', '14800_cash'};

  test('first start: all topics', () {
    final plan = TopicPlan.from(saved: {}, onServer: open, initialized: false);
    expect(plan.selected, open);
    expect(plan.drop, isEmpty);
    expect(plan.initialized, isTrue);
  });

  test('later starts keep the user choice', () {
    final plan = TopicPlan.from(
      saved: {'14800_cash'},
      onServer: open,
      initialized: true,
    );
    expect(plan.selected, {'14800_cash'});
    expect(plan.drop, isEmpty);
  });

  test('a user who turned notifications off stays off', () {
    final plan = TopicPlan.from(saved: {}, onServer: open, initialized: true);
    expect(plan.selected, isEmpty);
    expect(plan.drop, isEmpty);
  });

  test('a topic the server no longer lists is dropped', () {
    final plan = TopicPlan.from(
      saved: {'14800_all', 'oldTopic'},
      onServer: open,
      initialized: true,
    );
    expect(plan.selected, {'14800_all'});
    expect(plan.drop, {'oldTopic'});
  });

  test('another station\'s topics are dropped and replaced by this one\'s', () {
    // 14800 opened before the backend switch got 14614's topics.
    final plan = TopicPlan.from(saved: ant1, onServer: open, initialized: true);
    expect(plan.drop, ant1);
    expect(plan.selected, open);
  });

  test('a station with no topics yet: drop the old ones, ask again later', () {
    final now = TopicPlan.from(saved: ant1, onServer: {}, initialized: true);
    expect(now.drop, ant1);
    expect(now.selected, isEmpty);
    expect(now.initialized, isFalse);

    final later = TopicPlan.from(
      saved: now.selected,
      onServer: open,
      initialized: now.initialized,
    );
    expect(later.selected, open);
  });
}
