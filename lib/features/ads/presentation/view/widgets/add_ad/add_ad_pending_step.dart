part of '../../add_ad_screen.dart';

class _AddAdPendingStep extends StatefulWidget {
  const _AddAdPendingStep({
    required this.createdAdId,
    required this.publishing,
    required this.onViewAd,
    required this.onPublish,
    this.hidePledge = false,
  });

  final ValueNotifier<String?> createdAdId;
  final ValueNotifier<bool> publishing;
  final bool hidePledge;
  final VoidCallback onViewAd;
  final VoidCallback onPublish;

  @override
  State<_AddAdPendingStep> createState() => _AddAdPendingStepState();
}

class _AddAdPendingStepState extends State<_AddAdPendingStep> {
  bool _accepted = false;

  ValueNotifier<String?> get createdAdId => widget.createdAdId;
  ValueNotifier<bool> get publishing => widget.publishing;
  bool get hidePledge => widget.hidePledge;
  VoidCallback get onViewAd => widget.onViewAd;
  VoidCallback get onPublish => widget.onPublish;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.hourglass_empty, size: 120, color: AppColor.primary),
            const Gap(32),
            Text(
              'Your new ad has been successfully uploaded'.tr,
              style: AppFont.font18W700Black,
              textAlign: TextAlign.center,
            ),
            const Gap(8),
            Text(
              'Please wait for approval'.tr,
              style: AppFont.font14W600Black.copyWith(color: AppColor.grey2),
              textAlign: TextAlign.center,
            ),
            const Gap(48),
            ValueListenableBuilder<String?>(
              valueListenable: createdAdId,
              builder: (context, adId, _) {
                final canAct = adId != null && adId.isNotEmpty;
                return ValueListenableBuilder<bool>(
                  valueListenable: publishing,
                  builder: (context, isPublishing, _) {
                    return Column(
                      children: [
                        CustomOutlinedButton(
                          text: 'Leave it draft & view it'.tr,
                          textColor: AppColor.primary,
                          onPressed: !canAct || isPublishing ? null : onViewAd,
                        ),
                        const Gap(16),
                        if (!hidePledge) ...[
                          InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () => setState(() => _accepted = !_accepted),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColor.primary.withValues(alpha: 0.07),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                    color: AppColor.primary
                                        .withValues(alpha: 0.3)),
                              ),
                              child: Row(
                                textDirection: TextDirection.rtl,
                                children: [
                                  Checkbox(
                                    value: _accepted,
                                    activeColor: AppColor.primary,
                                    onChanged: (v) =>
                                        setState(() => _accepted = v ?? false),
                                  ),
                                  Expanded(
                                    child: Text(
                                      'ad_pledge_text'.tr,
                                      style: AppFont.font14W600Black,
                                      textAlign: TextAlign.right,
                                      textDirection: TextDirection.rtl,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const Gap(12),
                        ],
                        CustomFilledButton(
                          text: 'Publish the ad'.tr,
                          isLoading: isPublishing,
                          onPressed: !canAct ||
                                  isPublishing ||
                                  (!hidePledge && !_accepted)
                              ? null
                              : onPublish,
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
