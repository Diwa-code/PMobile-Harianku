import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/budget_model.dart';
import '../models/transaction_model.dart';

class SupabaseService {
  SupabaseService(this._client);

  final SupabaseClient _client;

  Future<String> getProfileName() async {
    final user = _client.auth.currentUser;
    if (user == null) return 'Pengguna';

    try {
      final row = await _client
          .from('profiles')
          .select('full_name')
          .eq('id', user.id)
          .maybeSingle();
      final dbName = (row?['full_name'] as String?)?.trim();
      if (dbName != null && dbName.isNotEmpty) return dbName;
    } catch (_) {
      // Fallback ke metadata auth jika tabel profiles belum tersedia.
    }

    final metaName = (user.userMetadata?['full_name'] as String?)?.trim();
    if (metaName != null && metaName.isNotEmpty) return metaName;

    final email = user.email?.trim() ?? '';
    if (email.contains('@')) return email.split('@').first;

    return 'Pengguna';
  }

  Future<List<TransactionModel>> getTransactions() async {
    final rows = await _client
        .from('transactions')
        .select()
        .order('transaction_date', ascending: false)
        .order('created_at', ascending: false);

    return rows.map((row) => _transactionFromRow(row)).toList();
  }

  Future<void> insertTransaction(TransactionModel transaction) async {
    await _client.from('transactions').insert(_transactionPayload(transaction));
  }

  Future<void> updateTransaction(TransactionModel transaction) async {
    await _client
        .from('transactions')
        .update(_transactionPayload(transaction))
        .eq('id', transaction.id);
  }

  Future<void> deleteTransaction(String id) async {
    await _client.from('transactions').delete().eq('id', id);
  }

  Future<bool> budgetExists(String categoryId, int month, int year) async {
    final row = await _client
        .from('budget_categories')
        .select('id')
        .eq('category', categoryId)
        .eq('month', month)
        .eq('year', year)
        .maybeSingle();
    return row != null;
  }

  Future<List<BudgetModel>> getBudgetsByPeriod(int month, int year) async {
    final rows = await _client
        .from('budget_categories')
        .select()
        .eq('month', month)
        .eq('year', year)
        .order('category');

    return rows.map((row) {
      return BudgetModel(
        id: row['id'] as String,
        categoryId: row['category'] as String,
        limitAmount: (row['limit_amount'] as num).toDouble(),
        month: row['month'] as int,
        year: row['year'] as int,
      );
    }).toList();
  }

  Future<void> insertBudget(BudgetModel budget) async {
    await _client
        .from('budget_categories')
        .upsert(
          _budgetPayload(budget),
          onConflict: 'user_id,month,year,category',
        );
  }

  Future<void> updateBudget(BudgetModel budget) async {
    await _client
        .from('budget_categories')
        .update({
          'category': budget.categoryId,
          'limit_amount': budget.limitAmount.round(),
          'month': budget.month,
          'year': budget.year,
        })
        .eq('id', budget.id);
  }

  Future<void> deleteBudget(String id) async {
    await _client.from('budget_categories').delete().eq('id', id);
  }

  Map<String, dynamic> _transactionPayload(TransactionModel transaction) {
    final parsedDate = DateTime.parse(transaction.date);
    final source = switch (transaction.source) {
      'regex' => 'regex',
      'ai' => 'ai',
      _ => 'manual',
    };

    return {
      'title': transaction.title,
      'amount': transaction.amount.round(),
      'type': transaction.type,
      // Category ids are stable because the app's seeded categories are local.
      'category': transaction.categoryId,
      'note': transaction.note,
      'input_source': source,
      'transaction_date': parsedDate.toUtc().toIso8601String(),
    };
  }

  Map<String, dynamic> _budgetPayload(BudgetModel budget) {
    return {
      'category': budget.categoryId,
      'limit_amount': budget.limitAmount.round(),
      'month': budget.month,
      'year': budget.year,
    };
  }

  TransactionModel _transactionFromRow(Map<String, dynamic> row) {
    return TransactionModel(
      id: row['id'] as String,
      title: row['title'] as String,
      amount: (row['amount'] as num).toDouble(),
      type: row['type'] as String,
      categoryId: row['category'] as String,
      date: DateTime.parse(row['transaction_date'] as String)
          .toLocal()
          .toIso8601String(),
      note: row['note'] as String?,
      source: row['input_source'] as String,
      createdAt: DateTime.parse(row['created_at'] as String)
          .toLocal()
          .toIso8601String(),
    );
  }
}
