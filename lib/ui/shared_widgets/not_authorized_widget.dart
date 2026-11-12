import 'package:flutter/material.dart';

import 'guest/guest_empty_state.dart';

/// Kept for existing call sites; shows the guest-mode empty state.
class NotAuthorizedWidget extends StatelessWidget {
  const NotAuthorizedWidget({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return const GuestEmptyState();
  }
}
