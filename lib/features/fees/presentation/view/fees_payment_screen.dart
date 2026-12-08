import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../config/app_font.dart';
import '../../../../ui/shared_widgets/custom_filled_button.dart';
import '../../../../ui/shared_widgets/guest/guest_prompt.dart';
import '../manager/fees_provider.dart';
import 'tap_checkout_webview_screen.dart';

/// Calculates the 1% platform fee rounded to 2 decimal places,
/// matching the website formula: `Math.round(0.01 * saleAmount * 100) / 100`.
double calculateSiteFee(double saleAmount) {
  if (!saleAmount.isFinite || saleAmount <= 0) return 0;
  return (saleAmount * 0.01 * 100).round() / 100;
}

class FeesPaymentScreen extends ConsumerStatefulWidget {
  const FeesPaymentScreen({
    super.key,
    this.initialAdReference,
    this.initialPaymentId,
  });

  final String? initialAdReference;
  final String? initialPaymentId;

  @override
  ConsumerState<FeesPaymentScreen> createState() => _FeesPaymentScreenState();
}

class _FeesPaymentScreenState extends ConsumerState<FeesPaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _adRefController;
  final TextEditingController _saleAmountController = TextEditingController();

  double _saleAmount = 0;

  double get _feeAmount => calculateSiteFee(_saleAmount);

  @override
  void initState() {
    super.initState();
    _adRefController = TextEditingController(text: widget.initialAdReference);
    if (widget.initialPaymentId != null &&
        widget.initialPaymentId!.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(feesProvider.notifier).startPolling(widget.initialPaymentId!);
      });
    }
  }

  @override
  void dispose() {
    _adRefController.dispose();
    _saleAmountController.dispose();
    super.dispose();
  }

  void _onSaleAmountChanged(String value) {
    final parsed = double.tryParse(value.trim()) ?? 0;
    setState(() {
      _saleAmount = parsed;
    });
  }

  String _formatAmount(double amount) {
    if (amount <= 0) return '—';
    return NumberFormat('#,##0.##').format(amount);
  }

  Future<void> _handleSubmit() async {
    final feesState = ref.read(feesProvider);
    if (_feeAmount <= 0 || feesState.isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (!await requireAccount(GuestAction.account)) return;
    if (!mounted) return;

    FocusScope.of(context).unfocus();

    final adRef = _adRefController.text.trim();
    final optionalAdRef = adRef.isEmpty ? null : adRef;

    final notifier = ref.read(feesProvider.notifier);
    final checkout = await notifier.checkout(
      saleAmount: _saleAmount,
      adReference: optionalAdRef,
    );

    if (!mounted || checkout == null) return;

    final returnedPaymentId = await Get.to<String?>(
      () => TapCheckoutWebViewScreen(redirectUrl: checkout.redirectUrl),
    );

    if (!mounted) return;

    final paymentIdToVerify =
        (returnedPaymentId != null && returnedPaymentId.isNotEmpty)
            ? returnedPaymentId
            : checkout.paymentId;

    if (paymentIdToVerify.isNotEmpty) {
      await notifier.startPolling(paymentIdToVerify);
    }
  }

  @override
  Widget build(BuildContext context) {
    final feesState = ref.watch(feesProvider);
    final hasFee = _feeAmount > 0;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: AppColor.primary,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Pay Site Fees'.tr,
          style: AppFont.font18W700Black.copyWith(color: Colors.white),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColor.grey1.withValues(alpha: 0.7)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header section matching website
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: AppColor.primary.withValues(alpha: 0.08),
                      border: Border(
                        bottom: BorderSide(
                          color: AppColor.grey1.withValues(alpha: 0.7),
                        ),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.credit_card_outlined,
                              color: AppColor.primary,
                              size: 22,
                            ),
                            const Gap(8),
                            Expanded(
                              child: Text(
                                'Pay Site Fees'.tr,
                                style: AppFont.font18W700Priamry,
                              ),
                            ),
                          ],
                        ),
                        const Gap(6),
                        Text(
                          'Platform fee is 1% of the sale amount after the deal is completed'
                              .tr,
                          style: AppFont.font13W600Grey2.copyWith(
                            fontWeight: FontWeight.w400,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Body section
                  Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // 10-day notice banner
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: AppColor.primary.withValues(alpha: 0.06),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColor.primary.withValues(alpha: 0.25),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(top: 1),
                                child: Icon(
                                  Icons.info_outline_rounded,
                                  color: AppColor.primary,
                                  size: 18,
                                ),
                              ),
                              const Gap(10),
                              Expanded(
                                child: Text(
                                  'Pay within 10 days of receiving the full sale amount. Your obligation ends only after payment.'
                                      .tr,
                                  style: AppFont.font12w400Black.copyWith(
                                    height: 1.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const Gap(20),

                        if (feesState.step == FeesPaymentStep.completed)
                          _buildCompletedCard(feesState)
                        else if (feesState.step == FeesPaymentStep.confirming)
                          _buildConfirmingCard()
                        else
                          _buildForm(feesState, hasFee),

                        if (feesState.errorMessage != null &&
                            feesState.step != FeesPaymentStep.completed &&
                            feesState.step != FeesPaymentStep.confirming) ...[
                          const Gap(14),
                          _buildErrorBanner(feesState.errorMessage!),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCompletedCard(FeesState feesState) {
    final paidAmount =
        feesState.displayedAmount > 0 ? feesState.displayedAmount : _feeAmount;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      decoration: BoxDecoration(
        color: const Color(0xFFECFDF5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFA7F3D0)),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.check_circle_rounded,
            color: Color(0xFF059669),
            size: 44,
          ),
          const Gap(10),
          Text(
            'Payment completed'.tr,
            style: AppFont.font16W700Black.copyWith(
              color: const Color(0xFF065F46),
            ),
            textAlign: TextAlign.center,
          ),
          const Gap(6),
          Text(
            '${'Amount paid'.tr}: ${_formatAmount(paidAmount)} ${'SAR'.tr}',
            style: AppFont.font13W600Grey2,
            textAlign: TextAlign.center,
          ),
          const Gap(18),
          CustomFilledButton(
            text: 'Back to my account'.tr,
            radius: 12,
            height: 46,
            onPressed: () => Get.back(),
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmingCard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 26),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColor.grey1),
      ),
      child: Column(
        children: [
          const SizedBox(
            width: 30,
            height: 30,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              color: AppColor.primary,
            ),
          ),
          const Gap(14),
          Text(
            'Confirming payment'.tr,
            style: AppFont.font15W700Black,
            textAlign: TextAlign.center,
          ),
          const Gap(6),
          Text(
            'Payment is not complete until Tap is verified by the server.'.tr,
            style: AppFont.font12w500Grey2.copyWith(height: 1.5),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorBanner(String message) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFECACA)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(
              Icons.error_outline_rounded,
              color: Color(0xFFB91C1C),
              size: 18,
            ),
          ),
          const Gap(10),
          Expanded(
            child: Text(
              message,
              style: AppFont.font13W600Grey2.copyWith(
                color: const Color(0xFFB91C1C),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForm(FeesState feesState, bool hasFee) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (feesState.step == FeesPaymentStep.failed) ...[
            _buildErrorBanner('Payment failed. You can try again.'.tr),
            const Gap(16),
          ],

          // Ad reference (optional)
          Text(
            'Ad reference (optional)'.tr,
            style: AppFont.font14W600Black,
          ),
          const Gap(8),
          TextFormField(
            controller: _adRefController,
            textInputAction: TextInputAction.next,
            style: AppFont.font14W500Black,
            decoration: _inputDecoration(
              hintText: 'Ad number or link'.tr,
            ),
          ),

          const Gap(18),

          // Sale amount (required)
          Text(
            'Sale amount'.tr,
            style: AppFont.font14W600Black,
          ),
          const Gap(8),
          TextFormField(
            controller: _saleAmountController,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
            ),
            textInputAction: TextInputAction.done,
            inputFormatters: [
              FilteringTextInputFormatter.allow(
                RegExp(r'^\d*\.?\d{0,2}'),
              ),
            ],
            onChanged: _onSaleAmountChanged,
            style: AppFont.font14W600Black,
            validator: (value) {
              final parsed = double.tryParse((value ?? '').trim()) ?? 0;
              if (parsed <= 0) {
                return 'Please enter a valid sale amount'.tr;
              }
              return null;
            },
            decoration: _inputDecoration(
              hintText: '0',
              prefixIcon: const Icon(
                Icons.payments_outlined,
                color: AppColor.primary,
                size: 20,
              ),
              suffixIcon: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Center(
                  widthFactor: 1,
                  child: Text(
                    'SAR'.tr,
                    style: AppFont.font13W600Primary,
                  ),
                ),
              ),
            ),
          ),

          const Gap(18),

          // Live Site fee (1%) display
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFF8F9FA),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: hasFee
                    ? AppColor.primary.withValues(alpha: 0.45)
                    : AppColor.grey1,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.percent_rounded,
                      size: 18,
                      color: AppColor.primary,
                    ),
                    const Gap(8),
                    Text(
                      'Site fee (1%)'.tr,
                      style: AppFont.font14W600Black,
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      _formatAmount(_feeAmount),
                      style: AppFont.font16W900Primary.copyWith(
                        fontFeatures: const [
                          FontFeature.tabularFigures(),
                        ],
                      ),
                    ),
                    const Gap(4),
                    Text(
                      'SAR'.tr,
                      style: AppFont.font12W600Grey2,
                    ),
                  ],
                ),
              ],
            ),
          ),

          const Gap(22),

          // Continue to pay button
          CustomFilledButton(
            text: feesState.isSubmitting
                ? 'Redirecting...'.tr
                : 'Continue to pay'.tr,
            isLoading: feesState.isSubmitting,
            isValid: hasFee,
            ignorePressOnNotValid: true,
            radius: 12,
            height: 50,
            onPressed: _handleSubmit,
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hintText,
    Widget? prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: AppFont.hintTextField,
      filled: true,
      fillColor: const Color(0xFFF8F9FA),
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColor.grey1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColor.grey1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColor.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColor.danger),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColor.danger, width: 1.5),
      ),
    );
  }
}
