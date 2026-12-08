import 'package:heraj_meem/features/auth/presentation/view/widgets/add_phone_sheet.dart';
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';

import '../../../../main.dart';
import '../../domain/entities/fee_checkout_entity.dart';
import '../../domain/entities/payment_status_entity.dart';
import '../../domain/use_case/checkout_fees_use_case.dart';
import '../../domain/use_case/get_payment_status_use_case.dart';

enum FeesPaymentStep {
  form,
  confirming,
  completed,
  failed,
}

class FeesState {
  final FeesPaymentStep step;
  final bool isSubmitting;
  final FeeCheckoutEntity? checkoutResult;
  final PaymentStatusEntity? paymentStatus;
  final String? errorMessage;

  const FeesState({
    this.step = FeesPaymentStep.form,
    this.isSubmitting = false,
    this.checkoutResult,
    this.paymentStatus,
    this.errorMessage,
  });

  double get displayedAmount =>
      paymentStatus?.amount ?? checkoutResult?.feeAmount ?? 0;

  FeesState copyWith({
    FeesPaymentStep? step,
    bool? isSubmitting,
    FeeCheckoutEntity? checkoutResult,
    PaymentStatusEntity? paymentStatus,
    String? errorMessage,
    bool clearError = false,
    bool clearPaymentStatus = false,
  }) {
    return FeesState(
      step: step ?? this.step,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      checkoutResult: checkoutResult ?? this.checkoutResult,
      paymentStatus:
          clearPaymentStatus ? null : (paymentStatus ?? this.paymentStatus),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class FeesNotifier extends StateNotifier<FeesState> {
  final CheckoutFeesUseCase _checkoutFeesUseCase;
  final GetPaymentStatusUseCase _getPaymentStatusUseCase;

  Timer? _pollTimer;
  int _pollAttempts = 0;
  bool _isDisposed = false;

  static const int _maxPollAttempts = 30; // 60 seconds at 2s intervals
  static const Duration _pollInterval = Duration(seconds: 2);

  FeesNotifier({
    required CheckoutFeesUseCase checkoutFeesUseCase,
    required GetPaymentStatusUseCase getPaymentStatusUseCase,
  })  : _checkoutFeesUseCase = checkoutFeesUseCase,
        _getPaymentStatusUseCase = getPaymentStatusUseCase,
        super(const FeesState());

  Future<FeeCheckoutEntity?> checkout({
    required double saleAmount,
    String? adReference,
  }) async {
    if (state.isSubmitting) return null;

    _cancelPolling();
    state = state.copyWith(
      step: FeesPaymentStep.form,
      isSubmitting: true,
      clearError: true,
      clearPaymentStatus: true,
    );

    final result = await _checkoutFeesUseCase(
      CheckoutFeesParams(
        saleAmount: saleAmount,
        adReference: adReference,
      ),
    );

    if (_isDisposed) return null;

    return result.fold(
      (failure) {
        if (isPhoneVerificationRequired(failure)) showAddPhoneSheet();
        state = state.copyWith(
          isSubmitting: false,
          errorMessage: failure.message,
        );
        return null;
      },
      (checkoutEntity) {
        if (checkoutEntity.redirectUrl.isEmpty) {
          state = state.copyWith(
            isSubmitting: false,
            errorMessage: 'Could not start payment'.tr,
          );
          return null;
        }
        state = state.copyWith(
          isSubmitting: false,
          checkoutResult: checkoutEntity,
          clearError: true,
        );
        return checkoutEntity;
      },
    );
  }

  Future<void> startPolling(String paymentId) async {
    if (paymentId.isEmpty) return;

    _cancelPolling();
    _pollAttempts = 0;
    state = state.copyWith(
      step: FeesPaymentStep.confirming,
      clearError: true,
    );

    await _pollOnce(paymentId);
  }

  Future<void> _pollOnce(String paymentId) async {
    if (_isDisposed) return;

    _pollAttempts++;
    final result = await _getPaymentStatusUseCase(paymentId);

    if (_isDisposed) return;

    result.fold(
      (failure) {
        _cancelPolling();
        state = state.copyWith(
          step: FeesPaymentStep.form,
          errorMessage: failure.message,
        );
      },
      (statusEntity) {
        if (statusEntity.isCompleted) {
          _cancelPolling();
          state = state.copyWith(
            step: FeesPaymentStep.completed,
            paymentStatus: statusEntity,
            clearError: true,
          );
        } else if (statusEntity.isFailed) {
          _cancelPolling();
          state = state.copyWith(
            step: FeesPaymentStep.failed,
            paymentStatus: statusEntity,
            clearError: true,
          );
        } else if (_pollAttempts < _maxPollAttempts) {
          state = state.copyWith(
            step: FeesPaymentStep.confirming,
            paymentStatus: statusEntity,
            clearError: true,
          );
          _pollTimer = Timer(_pollInterval, () {
            _pollOnce(paymentId);
          });
        } else {
          // Timed out while still PENDING: return to form with info so user can retry.
          _cancelPolling();
          state = state.copyWith(
            step: FeesPaymentStep.form,
            paymentStatus: statusEntity,
            errorMessage:
                'Payment is not complete until Tap is verified by the server.'
                    .tr,
          );
        }
      },
    );
  }

  void resetToForm() {
    _cancelPolling();
    state = state.copyWith(
      step: FeesPaymentStep.form,
      isSubmitting: false,
      clearError: true,
      clearPaymentStatus: true,
    );
  }

  void _cancelPolling() {
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  @override
  void dispose() {
    _isDisposed = true;
    _cancelPolling();
    super.dispose();
  }
}

final feesProvider =
    StateNotifierProvider.autoDispose<FeesNotifier, FeesState>((ref) {
  return FeesNotifier(
    checkoutFeesUseCase: getIt<CheckoutFeesUseCase>(),
    getPaymentStatusUseCase: getIt<GetPaymentStatusUseCase>(),
  );
});
