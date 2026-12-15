import 'package:flutter/material.dart';

import 'column_type.dart';
import 'log_column.dart';

class NumberColumn extends ColumnType {
  const NumberColumn();

  @override
  String get name => 'number';

  @override
  String get displayName => 'Number';

  @override
  String? validate(dynamic value) {
    if (value == null || value.toString().isEmpty) {
      return null;
    }

    if (value is num) {
      return null;
    }

    if (num.tryParse(value.toString()) == null) {
      return 'Value must be a number';
    }

    return null;
  }

  @override
  NumberColumn fromSchemaValues(Map<String, dynamic> values) {
    return const NumberColumn();
  }

  @override
  Widget buildConfiguration({
    required BuildContext context,
    required LogColumn column,
    required ValueChanged<ColumnType> onChanged,
  }) {
    return const SizedBox.shrink();
  }

  @override
  Widget buildInput({
    required BuildContext context,
    required LogColumn column,
    required dynamic value,
    required ValueChanged<dynamic> onChanged,
  }) {
    return TextFormField(
      initialValue: value?.toString() ?? '',
      keyboardType: const TextInputType.numberWithOptions(
        decimal: true,
        signed: true,
      ),
      onChanged: (text) {
        if (text.isEmpty) {
          onChanged(null);
          return;
        }

        final number = num.tryParse(text);

        if (number != null) {
          onChanged(number);
        }
      },
      decoration: InputDecoration(
        labelText: column.name,
        border: const OutlineInputBorder(),
      ),
    );
  }

    @override
  Widget buildFilter({
    required BuildContext context,
    required LogColumn column,
    required dynamic filter,
    required ValueChanged<dynamic> onChanged,
  }) {
    final currentFilter = filter is Map
        ? filter
        : <String, dynamic>{};

    return Row(
      children: [
        Expanded(
          child: TextFormField(
            key: ValueKey('${column.id}_min'),
            initialValue: currentFilter['min']?.toString() ?? '',
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
              signed: true,
            ),
            decoration: const InputDecoration(
              labelText: 'Minimum',
              border: OutlineInputBorder(),
              isDense: true,
            ),
            onChanged: (text) {
              final updated = Map<String, dynamic>.from(currentFilter);
              updated['min'] = num.tryParse(text);
              onChanged(updated);
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TextFormField(
            key: ValueKey('${column.id}_max'),
            initialValue: currentFilter['max']?.toString() ?? '',
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
              signed: true,
            ),
            decoration: const InputDecoration(
              labelText: 'Maximum',
              border: OutlineInputBorder(),
              isDense: true,
            ),
            onChanged: (text) {
              final updated = Map<String, dynamic>.from(currentFilter);
              updated['max'] = num.tryParse(text);
              onChanged(updated);
            },
          ),
        ),
      ],
    );
  }

  @override
  bool matchesFilter({
    required dynamic value,
    required dynamic filter,
  }) {
    if (filter is! Map) {
      return true;
    }

    final min = filter['min'] as num?;
    final max = filter['max'] as num?;

    if (min == null && max == null) {
      return true;
    }

    final number = value is num
        ? value
        : num.tryParse(value?.toString() ?? '');

    if (number == null) {
      return false;
    }

    if (min != null && number < min) {
      return false;
    }

    if (max != null && number > max) {
      return false;
    }

    return true;
  }
}