import 'package:flutter_test/flutter_test.dart';
import 'package:heraj_meem/features/fees/data/models/fee_checkout_model.dart';
import 'package:heraj_meem/features/fees/data/models/payment_status_model.dart';
import 'package:heraj_meem/features/fees/presentation/view/fees_payment_screen.dart';

void main() {
  group('calculateSiteFee', () {
    test('returns 0 for zero, negative, and non-finite amounts', () {
      expect(calculateSiteFee(0), 0);
      expect(calculateSiteFee(-500), 0);
      expect(calculateSiteFee(double.nan), 0);
      expect(calculateSiteFee(double.infinity), 0);
    });

    test('computes 1% rounded to 2 decimal places', () {
      expect(calculateSiteFee(70000), 700.0);
      expect(calculateSiteFee(10000), 100.0);
      expect(calculateSiteFee(1234.5), 12.35);
      expect(calculateSiteFee(99), 0.99);
    });
  });

  group('FeeCheckoutModel.fromJson', () {
    test('parses wrapped checkout API response', () {
      final json = {
        'success': true,
        'data': {
          'paymentId': 'cmx35l1k90021ciax3dklpfh3',
          'feeAmount': 700,
          'currency': 'SAR',
          'redirectUrl':
              'https://checkout.tap.company/?mode=page&themeMode=&language=en&token=abc',
          'status': 'PENDING',
        },
      };

      final model = FeeCheckoutModel.fromJson(json);

      expect(model.paymentId, 'cmx35l1k90021ciax3dklpfh3');
      expect(model.feeAmount, 700.0);
      expect(model.currency, 'SAR');
      expect(model.redirectUrl, contains('checkout.tap.company'));
      expect(model.status, 'PENDING');
    });

    test('parses flat checkout payload', () {
      final model = FeeCheckoutModel.fromJson({
        'paymentId': 'pay_123',
        'feeAmount': '150.5',
        'currency': 'SAR',
        'redirectUrl': 'https://checkout.tap.company/test',
        'status': 'PENDING',
      });

      expect(model.paymentId, 'pay_123');
      expect(model.feeAmount, 150.5);
    });
  });

  group('PaymentStatusModel.fromJson', () {
    test('parses COMPLETED, PENDING, and FAILED statuses', () {
      final completed = PaymentStatusModel.fromJson({
        'data': {
          'id': 'cmx35l1k90021ciax3dklpfh3',
          'status': 'COMPLETED',
          'amount': 700,
          'currency': 'SAR',
        },
      });
      expect(completed.isCompleted, isTrue);
      expect(completed.isPending, isFalse);
      expect(completed.isFailed, isFalse);
      expect(completed.amount, 700.0);

      final pending = PaymentStatusModel.fromJson({
        'paymentId': 'pay_1',
        'status': 'PENDING',
        'feeAmount': '50',
      });
      expect(pending.isPending, isTrue);
      expect(pending.amount, 50.0);

      final failed = PaymentStatusModel.fromJson({
        'paymentId': 'pay_2',
        'status': 'FAILED',
        'amount': 50,
      });
      expect(failed.isFailed, isTrue);
    });
  });
}
