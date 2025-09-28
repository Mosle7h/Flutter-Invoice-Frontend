import 'package:flutter/material.dart';

enum InvoiceStatus {
  draft,
  sent,
  paid,
  overdue,
}

extension InvoiceStatusExtension on InvoiceStatus {
  String get label {
    switch (this) {
      case InvoiceStatus.draft:
        return "Draft";
      case InvoiceStatus.sent:
        return "Sent";
      case InvoiceStatus.paid:
        return "Paid";
      case InvoiceStatus.overdue:
        return "Overdue";
    }
  }

  Color get color {
    switch (this) {
      case InvoiceStatus.draft:
        return Colors.grey;
      case InvoiceStatus.sent:
        return Colors.blue;
      case InvoiceStatus.paid:
        return Colors.green;
      case InvoiceStatus.overdue:
        return Colors.red;
    }
  }
}
