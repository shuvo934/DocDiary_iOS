import 'package:flutter/material.dart';

import 'native_dynamic_rx_controls.dart';
import 'native_dynamic_rx_icons.dart';

class NativeDynamicHistorySearchField extends StatelessWidget {
  const NativeDynamicHistorySearchField({
    super.key,
    required this.controller,
    required this.enabled,
    required this.onChanged,
  });

  final TextEditingController controller;
  final bool enabled;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final m = DynamicRxMetrics(context);
    return NativeDynamicRxField(
      id: 'history_code_search',
      label: 'Search by prescription code',
      controller: controller,
      enabled: enabled,
      fontSize: 9,
      fontWeight: FontWeight.w400,
      onChanged: onChanged,
      suffix:
          enabled && controller.text.isNotEmpty
              ? IconButton(
                key: const Key('dy_history_code_clear'),
                tooltip: 'Clear text',
                onPressed: () {
                  controller.clear();
                  onChanged('');
                },
                icon: NativeDynamicRxIcon(
                  DynamicRxGlyph.close,
                  size: m.d(16),
                  color: DynamicRxColors.secondary,
                ),
              )
              : null,
    );
  }
}
