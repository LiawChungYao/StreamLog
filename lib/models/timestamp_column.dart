import 'package:flutter/material.dart';

import 'column_type.dart';
import 'log_column.dart';

class TimestampColumn extends ColumnType {
  const TimestampColumn();

  @override
  String get name => 'timestamp';

  @override
  String get displayName => 'Timestamp';

  @override
  String? validate(dynamic value) {
    if (value == null) {
      return null;
    }

    if (value is DateTime) {
      return null;
    }

    if (DateTime.tryParse(value.toString()) == null) {
      return 'Value must be a valid timestamp';
    }

    return null;
  }

  dynamic convert(dynamic value) {
    if (value == null) {
      return null;
    }

    if (value is DateTime) {
      return value;
    }

    return DateTime.tryParse(value.toString());
  }

  @override
  TimestampColumn fromSchemaValues(Map<String, dynamic> values) {
    return const TimestampColumn();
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
    final currentValue = convert(value) as DateTime?;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          onTap: () async {
            final initial = currentValue ?? DateTime.now();

            final date = await showDatePicker(
              context: context,
              initialDate: initial,
              firstDate: DateTime(2000),
              lastDate: DateTime(2100),
            );

            if (date == null || !context.mounted) {
              return;
            }

            final time = await showTimePicker(
              context: context,
              initialTime: TimeOfDay.fromDateTime(initial),
            );

            if (time == null) {
              return;
            }

            onChanged(
              DateTime(
                date.year,
                date.month,
                date.day,
                time.hour,
                time.minute,
              ),
            );
          },
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: column.name,
              border: const OutlineInputBorder(),
            ),
            child: Text(
              currentValue == null
                  ? 'Select date and time'
                  : _format(currentValue),
            ),
          ),
        ),

        const SizedBox(height: 8),

        OutlinedButton.icon(
          onPressed: () {
            onChanged(DateTime.now());
          },
          icon: const Icon(Icons.access_time),
          label: const Text('Now'),
        ),
      ],
    );
  }

  String _format(DateTime value) {
    return '${value.year.toString().padLeft(4, '0')}-'
        '${value.month.toString().padLeft(2, '0')}-'
        '${value.day.toString().padLeft(2, '0')} '
        '${value.hour.toString().padLeft(2, '0')}:'
        '${value.minute.toString().padLeft(2, '0')}';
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

    DateTime? from = currentFilter['from'] as DateTime?;
    DateTime? to = currentFilter['to'] as DateTime?;

    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: from ?? DateTime.now(),
                firstDate: DateTime(2000),
                lastDate: DateTime(2100),
              );

              if (date == null) return;

              final updated = Map<String, dynamic>.from(currentFilter);
              updated['from'] = date;
              onChanged(updated);
            },
            child: Text(
              from == null ? 'From date' : _format(from),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: OutlinedButton(
            onPressed: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: to ?? DateTime.now(),
                firstDate: DateTime(2000),
                lastDate: DateTime(2100),
              );

              if (date == null) return;

              final updated = Map<String, dynamic>.from(currentFilter);
              updated['to'] = date;
              onChanged(updated);
            },
            child: Text(
              to == null ? 'To date' : _format(to),
            ),
          ),
        ),
        IconButton(
          tooltip: 'Clear date range',
          onPressed: from == null && to == null
              ? null
              : () => onChanged(null),
          icon: const Icon(Icons.clear),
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

    final from = filter['from'] as DateTime?;
    final to = filter['to'] as DateTime?;

    if (from == null && to == null) {
      return true;
    }

    final timestamp = convert(value) as DateTime?;

    if (timestamp == null) {
      return false;
    }

    if (from != null) {
      final startOfDay = DateTime(from.year, from.month, from.day);

      if (timestamp.isBefore(startOfDay)) {
        return false;
      }
    }

    if (to != null) {
      final endOfDay = DateTime(to.year, to.month, to.day)
          .add(const Duration(days: 1));

      if (!timestamp.isBefore(endOfDay)) {
        return false;
      }
    }

    return true;
  }
}