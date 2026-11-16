import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../../../config/app_font.dart';
import '../manager/support_provider.dart';

class TicketDetailsScreen extends ConsumerStatefulWidget {
  final String ticketId;

  const TicketDetailsScreen({
    super.key,
    required this.ticketId,
  });

  @override
  ConsumerState<TicketDetailsScreen> createState() => _TicketDetailsScreenState();
}

class _TicketDetailsScreenState extends ConsumerState<TicketDetailsScreen> {
  final _replyController = TextEditingController();
  final _scrollController = ScrollController();
  bool _isSending = false;

  @override
  void dispose() {
    _replyController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendReply() async {
    final text = _replyController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _isSending = true;
    });

    try {
      final dataSource = ref.read(supportDataSourceProvider);
      await dataSource.replyToTicket(widget.ticketId, text);
      _replyController.clear();
      ref.invalidate(ticketDetailsProvider(widget.ticketId));

      Future.delayed(const Duration(milliseconds: 300), () {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    } catch (e) {
      Get.snackbar(
        'Error'.tr,
        'Failed to send reply'.tr,
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSending = false;
        });
      }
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
  Widget build(BuildContext context) {
    final ticketAsync = ref.watch(ticketDetailsProvider(widget.ticketId));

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
          'Ticket Details'.tr,
          style: AppFont.font18W700Black.copyWith(color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () {
              ref.invalidate(ticketDetailsProvider(widget.ticketId));
            },
          ),
        ],
      ),
      body: ticketAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Error loading ticket'.tr, style: AppFont.font14W500Black),
              const Gap(12),
              ElevatedButton(
                onPressed: () =>
                    ref.invalidate(ticketDetailsProvider(widget.ticketId)),
                child: Text('Retry'.tr),
              ),
            ],
          ),
        ),
        data: (ticket) {
          final isClosed = ticket.status.toUpperCase() == 'CLOSED';

          return Column(
            children: [
              // Ticket Header info card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    bottom: BorderSide(color: Colors.grey.shade200),
                  ),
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
                          ),
                        ),
                        const Gap(8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _getStatusColor(ticket.status).withOpacity(0.12),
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
                            ),
                          ),
                        ),
                        if (ticket.createdAt != null) ...[
                          const Gap(10),
                          Text(
                            DateFormat('yyyy-MM-dd HH:mm')
                                .format(ticket.createdAt!.toLocal()),
                            style: AppFont.font12w500Grey2,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),

              // Messages list
              Expanded(
                child: ticket.messages.isEmpty
                    ? Center(
                        child: Text(
                          'No messages yet'.tr,
                          style: AppFont.font14W500Grey2,
                        ),
                      )
                    : ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.all(16),
                        itemCount: ticket.messages.length,
                        itemBuilder: (context, index) {
                          final msg = ticket.messages[index];
                          final isStaff = msg.isStaff;

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: Align(
                              alignment: isStaff
                                  ? AlignmentDirectional.centerStart
                                  : AlignmentDirectional.centerEnd,
                              child: Container(
                                constraints: BoxConstraints(
                                  maxWidth: MediaQuery.of(context).size.width * 0.78,
                                ),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: isStaff
                                      ? Colors.white
                                      : AppColor.primary,
                                  borderRadius: BorderRadius.only(
                                    topLeft: const Radius.circular(14),
                                    topRight: const Radius.circular(14),
                                    bottomLeft: Radius.circular(isStaff ? 2 : 14),
                                    bottomRight: Radius.circular(isStaff ? 14 : 2),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.04),
                                      blurRadius: 6,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: isStaff
                                      ? CrossAxisAlignment.start
                                      : CrossAxisAlignment.end,
                                  children: [
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          isStaff
                                              ? Icons.support_agent
                                              : Icons.person_outline,
                                          size: 14,
                                          color: isStaff
                                              ? AppColor.primary
                                              : Colors.white70,
                                        ),
                                        const Gap(4),
                                        Text(
                                          isStaff ? 'Staff'.tr : 'You'.tr,
                                          style: AppFont.font12w500Grey2.copyWith(
                                            color: isStaff
                                                ? AppColor.primary
                                                : Colors.white70,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        if (msg.createdAt != null) ...[
                                          const Gap(8),
                                          Text(
                                            DateFormat('HH:mm').format(
                                                msg.createdAt!.toLocal()),
                                            style: AppFont.font12w500Grey2.copyWith(
                                              fontSize: 10,
                                              color: isStaff
                                                  ? AppColor.grey2
                                                  : Colors.white60,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    const Gap(6),
                                    Text(
                                      msg.body,
                                      style: isStaff
                                          ? AppFont.font14W500Black
                                          : AppFont.font14W500Black
                                              .copyWith(color: Colors.white),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),

              // Bottom reply area (if ticket is open)
              if (!isClosed)
                Container(
                  padding: EdgeInsets.only(
                    left: 16,
                    right: 16,
                    top: 10,
                    bottom: MediaQuery.of(context).padding.bottom + 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 8,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _replyController,
                          minLines: 1,
                          maxLines: 4,
                          decoration: InputDecoration(
                            hintText: 'Type your reply...'.tr,
                            hintStyle: AppFont.font14W500Grey2,
                            filled: true,
                            fillColor: const Color(0xFFF1F3F5),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      const Gap(10),
                      Container(
                        decoration: BoxDecoration(
                          color: AppColor.primary,
                          shape: BoxShape.circle,
                        ),
                        child: _isSending
                            ? const Padding(
                                padding: EdgeInsets.all(12.0),
                                child: SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                ),
                              )
                            : IconButton(
                                icon: const Icon(
                                  Icons.send,
                                  color: Colors.white,
                                  size: 20,
                                ),
                                onPressed: _sendReply,
                              ),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

