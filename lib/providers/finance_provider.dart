import 'package:flutter/foundation.dart';

import '../models/budget_model.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';
import '../services/database_helper.dart';
import '../services/supabase_service.dart';

class FinanceProvider extends ChangeNotifier {
  final DatabaseHelper? _dbHelper;
  final SupabaseService? _supabaseService;

  FinanceProvider({DatabaseHelper? dbHelper, SupabaseService? supabaseService})
    : _dbHelper =
          dbHelper ??
          (supabaseService == null ? DatabaseHelper.instance : null),
      _supabaseService = supabaseService;

  DatabaseHelper get _localDatabase => _dbHelper ?? DatabaseHelper.instance;

  bool _isLoading = false;
  String? _errorMessage;
  String _userName = 'Pengguna';

  List<TransactionModel> _transactions = [];
  List<CategoryModel> _categories = [];
  List<BudgetProgress> _budgetProgressList = [];

  int _selectedMonth = DateTime.now().month;
  int _selectedYear = DateTime.now().year;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get userName => _userName;
  List<TransactionModel> get transactions => List.unmodifiable(_transactions);
  List<CategoryModel> get categories => List.unmodifiable(_categories);
  List<BudgetProgress> get budgetProgressList =>
      List.unmodifiable(_budgetProgressList);
  int get selectedMonth => _selectedMonth;
  int get selectedYear => _selectedYear;

  List<CategoryModel> getCategoriesByType(String type) {
    return _categories.where((c) => c.type == type).toList();
  }

  double get totalBudget => _budgetProgressList.fold(
    0.0,
    (sum, item) => sum + item.budget.limitAmount,
  );

  double get totalSpent =>
      _budgetProgressList.fold(0.0, (sum, item) => sum + item.spentAmount);

  double get totalRemaining => totalBudget - totalSpent;

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> loadInitialData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (_supabaseService != null) {
        _userName = await _supabaseService.getProfileName();
      }
      _categories = _supabaseService == null
          ? await _localDatabase.getCategories()
          : CategoryModel.defaults;
      _transactions = _supabaseService == null
          ? await _localDatabase.getTransactions()
          : await _supabaseService.getTransactions();
      await _loadBudgetsInternal();
    } catch (e) {
      _errorMessage = 'Gagal memuat data: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchCategories() async {
    try {
      if (_supabaseService != null) {
        _userName = await _supabaseService.getProfileName();
      }
      _categories = _supabaseService == null
          ? await _localDatabase.getCategories()
          : CategoryModel.defaults;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Gagal memuat kategori: $e';
      notifyListeners();
    }
  }

  Future<void> fetchTransactions() async {
    try {
      _transactions = _supabaseService == null
          ? await _localDatabase.getTransactions()
          : await _supabaseService.getTransactions();
      await _loadBudgetsInternal();
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Gagal memuat transaksi: $e';
      notifyListeners();
    }
  }

  Future<bool> addTransaction({
    required String title,
    required double amount,
    required String type,
    required String categoryId,
    required DateTime date,
    String? note,
    String source = 'manual',
  }) async {
    _errorMessage = null;
    try {
      final now = DateTime.now();
      final id = 'trx_${now.microsecondsSinceEpoch}';
      final transaction = TransactionModel(
        id: id,
        title: title,
        amount: amount,
        type: type,
        categoryId: categoryId,
        date: date.toIso8601String(),
        note: note?.trim().isEmpty == true ? null : note?.trim(),
        source: source,
        createdAt: now.toIso8601String(),
      );

      if (_supabaseService == null) {
        await _localDatabase.insertTransaction(transaction);
        _transactions = await _localDatabase.getTransactions();
      } else {
        await _supabaseService.insertTransaction(transaction);
        _transactions = await _supabaseService.getTransactions();
      }
      await _loadBudgetsInternal();
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menyimpan transaksi: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateTransaction(TransactionModel transaction) async {
    _errorMessage = null;
    try {
      if (_supabaseService == null) {
        await _localDatabase.updateTransaction(transaction);
        _transactions = await _localDatabase.getTransactions();
      } else {
        await _supabaseService.updateTransaction(transaction);
        _transactions = await _supabaseService.getTransactions();
      }
      await _loadBudgetsInternal();
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal memperbarui transaksi: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteTransaction(String id) async {
    _errorMessage = null;
    try {
      if (_supabaseService == null) {
        await _localDatabase.deleteTransaction(id);
        _transactions = await _localDatabase.getTransactions();
      } else {
        await _supabaseService.deleteTransaction(id);
        _transactions = await _supabaseService.getTransactions();
      }
      await _loadBudgetsInternal();
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menghapus transaksi: $e';
      notifyListeners();
      return false;
    }
  }

  Future<void> setBudgetPeriod(int month, int year) async {
    _selectedMonth = month;
    _selectedYear = year;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _loadBudgetsInternal();
    } catch (e) {
      _errorMessage = 'Gagal memuat budget: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchBudgets() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _loadBudgetsInternal();
    } catch (e) {
      _errorMessage = 'Gagal memuat budget: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadBudgetsInternal() async {
    if (_categories.isEmpty) {
      _categories = _supabaseService == null
          ? await _localDatabase.getCategories()
          : CategoryModel.defaults;
    }
    final budgets = _supabaseService == null
        ? await _localDatabase.getBudgetsByPeriod(_selectedMonth, _selectedYear)
        : await _supabaseService.getBudgetsByPeriod(
            _selectedMonth,
            _selectedYear,
          );
    final categoryMap = {for (final c in _categories) c.id: c};

    final progressList = <BudgetProgress>[];
    for (final budget in budgets) {
      final category = categoryMap[budget.categoryId];
      if (category == null) continue;

      final spent = _supabaseService == null
          ? await _localDatabase.getSpentAmountByCategory(
              budget.categoryId,
              _selectedMonth,
              _selectedYear,
            )
          : _spentAmountByCategory(
              budget.categoryId,
              _selectedMonth,
              _selectedYear,
            );

      progressList.add(
        BudgetProgress(budget: budget, category: category, spentAmount: spent),
      );
    }

    _budgetProgressList = progressList;
  }

  Future<bool> addBudget({
    required String categoryId,
    required double limitAmount,
  }) async {
    _errorMessage = null;
    try {
      final exists = _supabaseService == null
          ? await _localDatabase.budgetExists(
              categoryId,
              _selectedMonth,
              _selectedYear,
            )
          : await _supabaseService.budgetExists(
              categoryId,
              _selectedMonth,
              _selectedYear,
            );
      if (exists) {
        _errorMessage =
            'Budget untuk kategori ini pada periode tersebut sudah ada.';
        notifyListeners();
        return false;
      }

      final budget = BudgetModel(
        id: 'bdg_${DateTime.now().microsecondsSinceEpoch}',
        categoryId: categoryId,
        limitAmount: limitAmount,
        month: _selectedMonth,
        year: _selectedYear,
      );

      if (_supabaseService == null) {
        await _localDatabase.insertBudget(budget);
      } else {
        await _supabaseService.insertBudget(budget);
      }
      await _loadBudgetsInternal();
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menambahkan budget: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateBudget(BudgetModel budget, double newLimitAmount) async {
    _errorMessage = null;
    try {
      final updated = budget.copyWith(limitAmount: newLimitAmount);
      if (_supabaseService == null) {
        await _localDatabase.updateBudget(updated);
      } else {
        await _supabaseService.updateBudget(updated);
      }
      await _loadBudgetsInternal();
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal memperbarui budget: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteBudget(String id) async {
    _errorMessage = null;
    try {
      if (_supabaseService == null) {
        await _localDatabase.deleteBudget(id);
      } else {
        await _supabaseService.deleteBudget(id);
      }
      await _loadBudgetsInternal();
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menghapus budget: $e';
      notifyListeners();
      return false;
    }
  }

  double _spentAmountByCategory(String categoryId, int month, int year) {
    return _transactions.fold(0.0, (total, transaction) {
      final date = DateTime.tryParse(transaction.date);
      if (date == null ||
          date.year != year ||
          date.month != month ||
          transaction.categoryId != categoryId ||
          transaction.type != 'expense') {
        return total;
      }
      return total + transaction.amount;
    });
  }
}
