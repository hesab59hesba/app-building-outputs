import 'dart:collection';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'models.dart';

class AppStore extends ChangeNotifier {
  AppStore() {
    _seed();
  }

  final String groupName = 'رحلة الإجازة';
  final List<Member> _members = <Member>[];
  final List<Expense> _expenses = <Expense>[];
  final List<Settlement> _settlements = <Settlement>[];
  int _nextId = 100;

  UnmodifiableListView<Member> get members =>
      UnmodifiableListView<Member>(_members);

  UnmodifiableListView<Expense> get expenses =>
      UnmodifiableListView<Expense>(_expenses);

  UnmodifiableListView<Settlement> get settlements =>
      UnmodifiableListView<Settlement>(_settlements);

  List<Expense> get expensesSorted {
    final List<Expense> sorted = List<Expense>.of(_expenses);
    sorted.sort((Expense a, Expense b) {
      final int byDate = b.createdAt.compareTo(a.createdAt);
      if (byDate != 0) {
        return byDate;
      }
      return b.id.compareTo(a.id);
    });
    return sorted;
  }

  List<Settlement> get settlementsSorted {
    final List<Settlement> sorted = List<Settlement>.of(_settlements);
    sorted.sort((Settlement a, Settlement b) {
      final int byDate = b.createdAt.compareTo(a.createdAt);
      if (byDate != 0) {
        return byDate;
      }
      return b.id.compareTo(a.id);
    });
    return sorted;
  }

  int get totalSpentCents => _expenses.fold<int>(
      0, (int sum, Expense expense) => sum + expense.amountCents);

  int get receiptCount =>
      _expenses.where((Expense e) => e.receiptBytes != null).length;

  Member? memberById(String id) {
    for (final Member member in _members) {
      if (member.id == id) {
        return member;
      }
    }
    return null;
  }

  Map<String, int> splitShares(Expense expense) {
    final List<String> participants = expense.participantIds
        .where((String id) => memberById(id) != null)
        .toList();
    if (participants.isEmpty) {
      return <String, int>{};
    }
    final int base = expense.amountCents ~/ participants.length;
    int remainder = expense.amountCents % participants.length;
    final Map<String, int> shares = <String, int>{};
    for (final String id in participants) {
      final int extra = remainder > 0 ? 1 : 0;
      shares[id] = base + extra;
      remainder -= extra;
    }
    return shares;
  }

  List<MemberBalance> get balances {
    final Map<String, int> paid = <String, int>{
      for (final Member member in _members) member.id: 0,
    };
    final Map<String, int> shares = <String, int>{
      for (final Member member in _members) member.id: 0,
    };
    final Map<String, int> net = <String, int>{
      for (final Member member in _members) member.id: 0,
    };

    for (final Expense expense in _expenses) {
      if (net.containsKey(expense.payerId)) {
        paid[expense.payerId] = paid[expense.payerId]! + expense.amountCents;
        net[expense.payerId] = net[expense.payerId]! + expense.amountCents;
      }
      splitShares(expense).forEach((String memberId, int share) {
        shares[memberId] = shares[memberId]! + share;
        net[memberId] = net[memberId]! - share;
      });
    }

    for (final Settlement settlement in _settlements) {
      if (net.containsKey(settlement.fromId)) {
        net[settlement.fromId] =
            net[settlement.fromId]! + settlement.amountCents;
      }
      if (net.containsKey(settlement.toId)) {
        net[settlement.toId] = net[settlement.toId]! - settlement.amountCents;
      }
    }

    return <MemberBalance>[
      for (final Member member in _members)
        MemberBalance(
          member: member,
          paidCents: paid[member.id] ?? 0,
          shareCents: shares[member.id] ?? 0,
          netCents: net[member.id] ?? 0,
        ),
    ];
  }

  MemberBalance? balanceFor(String memberId) {
    for (final MemberBalance balance in balances) {
      if (balance.member.id == memberId) {
        return balance;
      }
    }
    return null;
  }

  List<Transfer> get transfers {
    final List<MemberBalance> allBalances = balances;
    final List<_OpenBalance> debtors = <_OpenBalance>[];
    final List<_OpenBalance> creditors = <_OpenBalance>[];

    for (int i = 0; i < allBalances.length; i++) {
      final MemberBalance balance = allBalances[i];
      if (balance.netCents < 0) {
        debtors.add(_OpenBalance(balance.member.id, -balance.netCents, i));
      } else if (balance.netCents > 0) {
        creditors.add(_OpenBalance(balance.member.id, balance.netCents, i));
      }
    }

    int compare(_OpenBalance a, _OpenBalance b) {
      final int byAmount = b.amountCents.compareTo(a.amountCents);
      if (byAmount != 0) {
        return byAmount;
      }
      return a.order.compareTo(b.order);
    }

    debtors.sort(compare);
    creditors.sort(compare);

    final List<Transfer> result = <Transfer>[];
    int debtorIndex = 0;
    int creditorIndex = 0;
    while (debtorIndex < debtors.length && creditorIndex < creditors.length) {
      final _OpenBalance debtor = debtors[debtorIndex];
      final _OpenBalance creditor = creditors[creditorIndex];
      final int amount = math.min(debtor.amountCents, creditor.amountCents);
      if (amount > 0) {
        result.add(
          Transfer(
            fromId: debtor.memberId,
            toId: creditor.memberId,
            amountCents: amount,
          ),
        );
      }
      debtor.amountCents -= amount;
      creditor.amountCents -= amount;
      if (debtor.amountCents == 0) {
        debtorIndex++;
      }
      if (creditor.amountCents == 0) {
        creditorIndex++;
      }
    }
    return result;
  }

  int get totalOutstandingCents => transfers.fold<int>(
      0, (int sum, Transfer transfer) => sum + transfer.amountCents);

  Member addMember(String name) {
    final String clean = name.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (clean.isEmpty) {
      throw ArgumentError('اسم العضو مطلوب');
    }
    final bool duplicated = _members.any(
      (Member member) => member.name.toLowerCase() == clean.toLowerCase(),
    );
    if (duplicated) {
      throw StateError('هذا الاسم موجود بالفعل');
    }
    final Member member = Member(
      id: 'm${++_nextId}',
      name: clean,
      colorIndex: _members.length,
    );
    _members.add(member);
    notifyListeners();
    return member;
  }

  Expense addExpense({
    required String title,
    required int amountCents,
    required String payerId,
    required List<String> participantIds,
    required ExpenseCategory category,
    Uint8List? receiptBytes,
    String? receiptName,
    DateTime? createdAt,
  }) {
    final String cleanTitle = title.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (cleanTitle.isEmpty) {
      throw ArgumentError('وصف المصروف مطلوب');
    }
    if (amountCents <= 0) {
      throw ArgumentError('المبلغ يجب أن يكون أكبر من صفر');
    }
    if (memberById(payerId) == null) {
      throw ArgumentError('الدافع غير موجود');
    }
    final List<String> uniqueParticipants = <String>[];
    for (final String id in participantIds) {
      if (memberById(id) != null && !uniqueParticipants.contains(id)) {
        uniqueParticipants.add(id);
      }
    }
    if (uniqueParticipants.isEmpty) {
      throw ArgumentError('اختر شخصاً واحداً على الأقل');
    }

    final Expense expense = Expense(
      id: 'e${++_nextId}',
      title: cleanTitle,
      amountCents: amountCents,
      payerId: payerId,
      participantIds: uniqueParticipants,
      category: category,
      createdAt: createdAt ?? DateTime.now(),
      receiptBytes: receiptBytes,
      receiptName: receiptName,
    );
    _expenses.add(expense);
    notifyListeners();
    return expense;
  }

  void removeExpense(String expenseId) {
    final int before = _expenses.length;
    _expenses.removeWhere((Expense expense) => expense.id == expenseId);
    if (_expenses.length != before) {
      notifyListeners();
    }
  }

  Settlement addSettlement({
    required String fromId,
    required String toId,
    required int amountCents,
    DateTime? createdAt,
  }) {
    if (fromId == toId) {
      throw ArgumentError('اختر شخصين مختلفين');
    }
    if (memberById(fromId) == null || memberById(toId) == null) {
      throw ArgumentError('أحد الأعضاء غير موجود');
    }
    if (amountCents <= 0) {
      throw ArgumentError('المبلغ يجب أن يكون أكبر من صفر');
    }
    final Settlement settlement = Settlement(
      id: 's${++_nextId}',
      fromId: fromId,
      toId: toId,
      amountCents: amountCents,
      createdAt: createdAt ?? DateTime.now(),
    );
    _settlements.add(settlement);
    notifyListeners();
    return settlement;
  }

  void _seed() {
    final DateTime now = DateTime.now();
    _members.addAll(
      const <Member>[
        Member(id: 'm1', name: 'سارة', colorIndex: 0),
        Member(id: 'm2', name: 'أحمد', colorIndex: 1),
        Member(id: 'm3', name: 'خالد', colorIndex: 2),
        Member(id: 'm4', name: 'ليلى', colorIndex: 3),
      ],
    );

    const List<String> everyone = <String>['m1', 'm2', 'm3', 'm4'];
    _expenses.addAll(
      <Expense>[
        Expense(
          id: 'e1',
          title: 'إيجار الشاليه',
          amountCents: 120000,
          payerId: 'm1',
          participantIds: everyone,
          category: ExpenseCategory.housing,
          createdAt: now.subtract(const Duration(days: 3, hours: 2)),
        ),
        Expense(
          id: 'e2',
          title: 'عشاء بحري',
          amountCents: 56000,
          payerId: 'm2',
          participantIds: everyone,
          category: ExpenseCategory.food,
          createdAt: now.subtract(const Duration(days: 2, hours: 5)),
        ),
        Expense(
          id: 'e3',
          title: 'وقود السيارة',
          amountCents: 28000,
          payerId: 'm3',
          participantIds: everyone,
          category: ExpenseCategory.transport,
          createdAt: now.subtract(const Duration(days: 2, hours: 1)),
        ),
        Expense(
          id: 'e4',
          title: 'تذاكر الأكواريل',
          amountCents: 40000,
          payerId: 'm4',
          participantIds: everyone,
          category: ExpenseCategory.entertainment,
          createdAt: now.subtract(const Duration(days: 1, hours: 6)),
        ),
        Expense(
          id: 'e5',
          title: 'طلبات السوبر ماركت',
          amountCents: 32000,
          payerId: 'm2',
          participantIds: everyone,
          category: ExpenseCategory.groceries,
          createdAt: now.subtract(const Duration(hours: 20)),
        ),
        Expense(
          id: 'e6',
          title: 'قهوة وكرواسون',
          amountCents: 16000,
          payerId: 'm1',
          participantIds: const <String>['m1', 'm4'],
          category: ExpenseCategory.coffee,
          createdAt: now.subtract(const Duration(hours: 4)),
        ),
      ],
    );
    _nextId = 100;
  }
}

class _OpenBalance {
  _OpenBalance(this.memberId, this.amountCents, this.order);

  final String memberId;
  int amountCents;
  final int order;
}
