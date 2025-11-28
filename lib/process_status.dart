enum ProcessingStatus {
  none('none'),
  draft('draft'),
  submitted('submitted'),
  waiting('waiting'),
  processed('processed'),
  confirmed('confirmed'),
  paid('paid'),
  paymentError('payment-error'),
  paymentPending('payment-pending'),
  canceled('canceled'),
  onHold('on-hold'),
  postponed('postponed');

  final String value;

  const ProcessingStatus(this.value);
}