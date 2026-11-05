import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:url_launcher/url_launcher_string.dart';
import '../../../../config/app_font.dart';
import '../manager/support_provider.dart';
import 'create_ticket_screen.dart';
import 'ticket_details_screen.dart';

class HelpSupportScreen extends ConsumerWidget {
  const HelpSupportScreen({super.key});

  Future<void> _launchPhone(String phone) async {
    final cleanPhone = phone.replaceAll(RegExp(r'\s+'), '');
    final uri = 'tel:$cleanPhone';
    if (await canLaunchUrlString(uri)) {
      await launchUrlString(uri);
    }
  }

  Future<void> _launchEmail(String email) async {
    final uri = 'mailto:$email?subject=Baho%20Support%20Request';
    if (await canLaunchUrlString(uri)) {
      await launchUrlString(uri);
    }
  }

  String _formatCategory(String category) {
    switch (category.toLowerCase()) {
      case 'ads':
        return 'Ads'.tr;
      case 'payment':
        return 'Payment'.tr;
      case 'verification':
        return 'Verification'.tr;
      case 'other':
      default:
        return 'Other'.tr;
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toUpperCase()) {
      case 'OPEN':
        return Colors.green.shade600;
      case 'CLOSED':
        return Colors.grey.shade600;
      case 'IN_PROGRESS':
        return Colors.orange.shade700;
      default:
        return AppColor.primary;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contactAsync = ref.watch(publicContactProvider);
    final ticketsAsync = ref.watch(supportTicketsProvider);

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
          'Help & Support'.tr,
          style: AppFont.font18W700Black.copyWith(color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () {
              ref.invalidate(publicContactProvider);
              ref.invalidate(supportTicketsProvider);
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColor.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text(
          'Create Ticket'.tr,
          style: AppFont.font14W500Black.copyWith(color: Colors.white),
        ),
        onPressed: () {
          Get.to(() => const CreateTicketScreen());
        },
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(publicContactProvider);
          ref.invalidate(supportTicketsProvider);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Contact Information Header
              Text(
                'Contact Information'.tr,
                style: AppFont.font16W700Black,
              ),
              const Gap(12),

              // Contact Information Card
              contactAsync.when(
                loading: () => Container(
                  height: 90,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Center(child: CircularProgressIndicator()),
                ),
                error: (error, _) => Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.contact_support_outlined, color: AppColor.primary),
                      const Gap(12),
                      Expanded(
                        child: Text(
                          'Direct Contact'.tr,
                          style: AppFont.font14W500Black,
                        ),
                      ),
                    ],
                  ),
                ),
                data: (contact) {
                  return Container(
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
                    child: Column(
                      children: [
                        if (contact.phone.isNotEmpty)
                          ListTile(
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.green.shade50,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.phone_outlined,
                                color: Colors.green.shade700,
                                size: 22,
                              ),
                            ),
                            title: Text(
                              contact.phone,
                              style: AppFont.font14W700Black,
                              textDirection: TextDirection.ltr,
                            ),
                            subtitle: Text(
                              'Phone'.tr,
                              style: AppFont.font12w500Grey2,
                            ),
                            trailing: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.green.shade50,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Icon(
                                Icons.call,
                                size: 18,
                                color: Colors.green.shade700,
                              ),
                            ),
                            onTap: () => _launchPhone(contact.phone),
                          ),
                        if (contact.phone.isNotEmpty && contact.email.isNotEmpty)
                          Divider(height: 1, color: Colors.grey.shade200),
                        if (contact.email.isNotEmpty)
                          ListTile(
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColor.primary.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.email_outlined,
                                color: AppColor.primary,
                                size: 22,
                              ),
                            ),
                            title: Text(
                              contact.email,
                              style: AppFont.font14W700Black,
                            ),
                            subtitle: Text(
                              'Email'.tr,
                              style: AppFont.font12w500Grey2,
                            ),
                            trailing: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColor.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Icon(
                                Icons.mail_outline,
                                size: 18,
                                color: AppColor.primary,
                              ),
                            ),
                            onTap: () => _launchEmail(contact.email),
                          ),
                      ],
                    ),
                  );
                },
              ),

              const Gap(28),

              // My Tickets Section Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'My Tickets'.tr,
                    style: AppFont.font16W700Black,
                  ),
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      foregroundColor: AppColor.primary,
                    ),
                    icon: const Icon(Icons.add, size: 18),
                    label: Text(
                      'Create Ticket'.tr,
                      style: AppFont.font12w500Grey2.copyWith(
                        color: AppColor.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    onPressed: () {
                      Get.to(() => const CreateTicketScreen());
                    },
                  ),
                ],
              ),
              const Gap(8),

              // Tickets List
              ticketsAsync.when(
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: CircularProgressIndicator(),
                  ),
                ),
                error: (error, _) => Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      Icon(Icons.error_outline, size: 40, color: Colors.red.shade300),
                      const Gap(12),
                      Text(
                        'Failed to load tickets'.tr,
                        style: AppFont.font14W500Black,
                      ),
                      const Gap(12),
                      ElevatedButton(
                        onPressed: () => ref.invalidate(supportTicketsProvider),
                        child: Text('Retry'.tr),
                      ),
                    ],
                  ),
                ),
                data: (tickets) {
                  if (tickets.isEmpty) {
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(32),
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
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColor.primary.withOpacity(0.08),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.confirmation_number_outlined,
                              size: 48,
                              color: AppColor.primary,
                            ),
                          ),
                          const Gap(16),
                          Text(
                            'No tickets yet'.tr,
                            style: AppFont.font16W700Black,
                          ),
                          const Gap(8),
                          Text(
                            'You have not submitted any support tickets yet'.tr,
                            style: AppFont.font12w500Grey2,
                            textAlign: TextAlign.center,
                          ),
                          const Gap(20),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColor.primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 12,
                              ),
                            ),
                            icon: const Icon(Icons.add),
                            label: Text('Open Ticket'.tr),
                            onPressed: () {
                              Get.to(() => const CreateTicketScreen());
                            },
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: tickets.length,
                    separatorBuilder: (_, __) => const Gap(12),
                    itemBuilder: (context, index) {
                      final ticket = tickets[index];
                      final lastMessage = ticket.messages.isNotEmpty
                          ? ticket.messages.last.body
                          : '';

                      return InkWell(
                        onTap: () {
                          Get.to(() => TicketDetailsScreen(ticketId: ticket.id));
                        },
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.04),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Text(
                                      ticket.subject,
                                      style: AppFont.font16W700Black,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const Gap(8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _getStatusColor(ticket.status)
                                          .withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      ticket.status.tr,
                                      style: AppFont.font12w500Grey2.copyWith(
                                        color: _getStatusColor(ticket.status),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const Gap(8),
                              if (lastMessage.isNotEmpty)
                                Text(
                                  lastMessage,
                                  style: AppFont.font14W500Grey2,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              const Gap(10),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColor.primary.withOpacity(0.08),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      _formatCategory(ticket.category),
                                      style: AppFont.font12w500Grey2.copyWith(
                                        color: AppColor.primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  const Spacer(),
                                  if (ticket.createdAt != null)
                                    Text(
                                      DateFormat('yyyy-MM-dd')
                                          .format(ticket.createdAt!.toLocal()),
                                      style: AppFont.font12w500Grey2,
                                    ),
                                  const Gap(4),
                                  Icon(
                                    Icons.arrow_forward_ios,
                                    size: 12,
                                    color: AppColor.grey2,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),

              const Gap(80),
            ],
          ),
        ),
      ),
    );
  }
}
