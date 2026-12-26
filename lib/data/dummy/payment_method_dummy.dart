import '../models/payment_method.dart';

/// Available payment mode dropdown options.
const List<String> paymentModeChoicesDummy = [
  'Paytm',
  'Cash',
  'Card',
  'UPI',
  'PhonePe',
  'Google Pay',
  'Credit',
  'Swipe Card',
  'Cheque',
];

/// Initial dummy payment method records starting with `1: Paytm` (`N`) from the screenshot.
const List<PaymentMethod> initialPaymentMethodsDummy = [
  PaymentMethod(id: '1', modeName: 'Paytm', isAccepted: false),
  PaymentMethod(id: '2', modeName: 'Cash', isAccepted: true),
  PaymentMethod(id: '3', modeName: 'Card', isAccepted: true),
  PaymentMethod(id: '4', modeName: 'UPI', isAccepted: true),
  PaymentMethod(id: '5', modeName: 'PhonePe', isAccepted: true),
  PaymentMethod(id: '6', modeName: 'Google Pay', isAccepted: true),
];
