import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import '../../../../config/app_font.dart';
import '../../../../ui/shared_widgets/custom_filled_button.dart';
import '../manager/support_provider.dart';

class CreateTicketScreen extends ConsumerStatefulWidget {
  const CreateTicketScreen({super.key});

  @override
  ConsumerState<CreateTicketScreen> createState() => _CreateTicketScreenState();
}

class _CreateTicketScreenState extends ConsumerState<CreateTicketScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();

  String _selectedCategory = 'ads';
  bool _isLoading = false;

  final List<Map<String, String>> _categories = const [
    {'value': 'ads', 'labelKey': 'Ads'},
    {'value': 'payment', 'labelKey': 'Payment'},
    {'value': 'verification', 'labelKey': 'Verification'},
    {'value': 'other', 'labelKey': 'Other'},
  ];

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submitTicket() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final dataSource = ref.read(supportDataSourceProvider);
      await dataSource.createTicket(
        subject: _subjectController.text.trim(),
        category: _selectedCategory,
        body: _messageController.text.trim(),
        priority: 'MEDIUM',
      );

      // Invalidate tickets provider to refresh list
      ref.invalidate(supportTicketsProvider);

      Get.back();
      Get.snackbar(
        'Success'.tr,
        'Ticket created successfully'.tr,
        backgroundColor: Colors.green.shade600,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
    } catch (e) {
      Get.snackbar(
        'Error'.tr,
        'Failed to create ticket'.tr,
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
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
          'Create Ticket'.tr,
          style: AppFont.font18W700Black.copyWith(color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColor.primary.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.support_agent_outlined,
                        color: AppColor.primary,
                        size: 28,
                      ),
                    ),
                    const Gap(14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Open Ticket'.tr,
                            style: AppFont.font16W700Black,
                          ),
                          const Gap(4),
                          Text(
                            'Send a support ticket — admin replies appear here'.tr,
                            style: AppFont.font12w500Grey2,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const Gap(24),

              // Subject Field
              Text(
                'Subject'.tr,
                style: AppFont.font14W700Black,
              ),
              const Gap(8),
              TextFormField(
                controller: _subjectController,
                decoration: InputDecoration(
                  hintText: 'e.g. Login issue'.tr,
                  hintStyle: AppFont.font14W500Grey2,
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: AppColor.grey1.withOpacity(0.5)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: AppColor.primary, width: 1.5),
                  ),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter a subject'.tr;
                  }
                  return null;
                },
              ),

              const Gap(20),

              // Department Dropdown
              Text(
                'Department'.tr,
                style: AppFont.font14W700Black,
              ),
              const Gap(8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedCategory,
                    isExpanded: true,
                    icon: Icon(Icons.keyboard_arrow_down, color: AppColor.grey2),
                    items: _categories.map((cat) {
                      return DropdownMenuItem<String>(
                        value: cat['value'],
                        child: Text(
                          cat['labelKey']!.tr,
                          style: AppFont.font14W500Black,
                        ),
                      );
                    }).toList(),
                    onChanged: (newVal) {
                      if (newVal != null) {
                        setState(() {
                          _selectedCategory = newVal;
                        });
                      }
                    },
                  ),
                ),
              ),

              const Gap(20),

              // Message Field
              Text(
                'Message'.tr,
                style: AppFont.font14W700Black,
              ),
              const Gap(8),
              TextFormField(
                controller: _messageController,
                maxLines: 5,
                decoration: InputDecoration(
                  hintText: 'Write your message here...'.tr,
                  hintStyle: AppFont.font14W500Grey2,
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.all(16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: AppColor.grey1.withOpacity(0.5)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: AppColor.primary, width: 1.5),
                  ),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter your message'.tr;
                  }
                  return null;
                },
              ),

              const Gap(32),

              // Submit Button
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : CustomFilledButton(
                      text: 'Send Ticket'.tr,
                      fontColor: Colors.white,
                      color: AppColor.primary,
                      onPressed: _submitTicket,
                    ),
            ],
          ),
        ),
      ),
    );
  }
}

