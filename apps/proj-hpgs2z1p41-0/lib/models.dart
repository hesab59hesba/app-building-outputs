import 'dart:typed_data';

import 'package:flutter/material.dart';

enum ExpenseCategory {
  food,
  housing,
  transport,
  entertainment,
  groceries,
  coffee,
  other,
}

extension ExpenseCategoryDetails on ExpenseCategory {
  String get label => switch (this) {
        ExpenseCategory.food => 'طعام',
        ExpenseCategory.housing => 'سكن',
        ExpenseCategory.transport => 'مواصلات',
        ExpenseCategory.entertainment => 'ترفيه',
        ExpenseCategory.groceries => 'تسوق',
        ExpenseCategory.coffee => 'قهوة',
        ExpenseCategory.other => 'أخرى',
      };

  IconData get icon => switch (this) {
        ExpenseCategory.food => Icons.restaurant_rounded,
        ExpenseCategory.housing => Icons.cottage_rounded,
        ExpenseCategory.transport => Icons.directions_car_filled_rounded,
        ExpenseCategory.entertainment => Icons.local_activity_rounded,
        ExpenseCategory.groceries => Icons.shopping_basket_rounded,
        ExpenseCategory.coffee => Icons.local_cafe_rounded,
        ExpenseCategory.other => Icons.receipt_long_rounded,
      };
}

class Member {
  const Member(
      {required this.id, required this.name, required this.colorIndex});

  final String id;
  final String name;
  final int colorIndex;

  String get initial {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return '؟';
    }
    return String.fromCharCode(trimmed.runes.first);
  }
}

class Expense {
  Expense({
    required this.id,
    required this.title,
    required this.amountCents,
    required this.payerId,
    required List<String> participantIds,
    required this.category,
    required this.createdAt,
    this.receiptBytes,
    this.receiptName,
  }) : participantIds = List.unmodifiable(participantIds);

  final String id;
  final String title;
  final int amountCents;
  final String payerId;
  final List<String> participantIds;
  final ExpenseCategory category;
  final DateTime createdAt;
  final Uint8List? receiptBytes;
  final String? receiptName;
}

class Settlement {
  const Settlement({
    required this.id,
    required this.fromId,
    required this.toId,
    required this.amountCents,
    required this.createdAt,
  });

  final String id;
  final String fromId;
  final String toId;
  final int amountCents;
  final DateTime createdAt;
}

class Transfer {
  const Transfer({
    required this.fromId,
    required this.toId,
    required this.amountCents,
  });

  final String fromId;
  final String toId;
  final int amountCents;
}

class MemberBalance {
  const MemberBalance({
    required this.member,
    required this.paidCents,
    required this.shareCents,
    required this.netCents,
  });

  final Member member;
  final int paidCents;
  final int shareCents;
  final int netCents;
}
