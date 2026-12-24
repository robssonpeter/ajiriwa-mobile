import 'package:ajiriwa/features/assistant/domain/assistant_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the locked cover letter writer can be bought for the job right in the chat', () {
    final card = AssistantCard.fromJson({'type': 'upgrade', 'feature': 'cover_letter_assistance', 'job_id': 42});
    expect(card, isA<UpgradeCard>());
    expect((card as UpgradeCard).buyableForJob, isTrue);
    expect(card.jobId, 42);
  });

  test('other locked features still go to the plans', () {
    final card = AssistantCard.fromJson({'type': 'upgrade', 'feature': 'cv_assistant'}) as UpgradeCard;
    expect(card.buyableForJob, isFalse);
    expect((AssistantCard.fromJson({'type': 'upgrade'}) as UpgradeCard).buyableForJob, isFalse);
  });
}
