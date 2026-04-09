// services/firestore_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/transaction_model.dart';
import '../models/debt_model.dart';
import '../models/category_model.dart';
import '../models/budget_model.dart';
import '../models/bill_model.dart';

class FirestoreService {

  // ── Singleton ────────────────────────────────────
  FirestoreService._();
  static final FirestoreService instance = FirestoreService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ── Collection References ────────────────────────
  CollectionReference _txnRef(String uid) =>
      _db.collection('users').doc(uid).collection('transactions');

  CollectionReference _debtRef(String uid) =>
      _db.collection('users').doc(uid).collection('debts');

  CollectionReference _catRef(String uid) =>
      _db.collection('users').doc(uid).collection('categories');

  CollectionReference _budgetRef(String uid) =>
      _db.collection('users').doc(uid).collection('budgets');

  CollectionReference _billRef(String uid) =>
      _db.collection('users').doc(uid).collection('bills');

  // ────────────────────────────────────────────────
  // TRANSACTIONS
  // ────────────────────────────────────────────────

  Future<List<TransactionModel>> getAllTransactions(String uid) async {
    final snap = await _txnRef(uid)
        .orderBy('date', descending: true)
        .get();
    return snap.docs
        .map((d) => TransactionModel.fromMap(d.data() as Map<String, dynamic>))
        .toList();
  }

  Future<void> addTransaction(TransactionModel txn) async {
    await _txnRef(txn.userId).doc(txn.id).set(txn.toMap());
  }

  Future<void> updateTransaction(TransactionModel txn) async {
    await _txnRef(txn.userId).doc(txn.id).update(txn.toMap());
  }

  Future<void> deleteTransaction(String uid, String txnId) async {
    await _txnRef(uid).doc(txnId).delete();
  }

  // ────────────────────────────────────────────────
  // DEBTS
  // ────────────────────────────────────────────────

  Future<List<DebtModel>> getAllDebts(String uid) async {
    final snap = await _debtRef(uid)
        .orderBy('dueDate', descending: false)
        .get();
    return snap.docs
        .map((d) => DebtModel.fromMap(d.data() as Map<String, dynamic>))
        .toList();
  }

  Future<void> addDebt(DebtModel debt) async {
    await _debtRef(debt.userId).doc(debt.id).set(debt.toMap());
  }

  Future<void> updateDebt(DebtModel debt) async {
    await _debtRef(debt.userId).doc(debt.id).update(debt.toMap());
  }

  Future<void> markDebtPaid(String uid, String debtId) async {
    await _debtRef(uid).doc(debtId).update({'isPaid': true});
  }

  Future<void> deleteDebt(String uid, String debtId) async {
    await _debtRef(uid).doc(debtId).delete();
  }

  // ────────────────────────────────────────────────
  // CATEGORIES
  // ────────────────────────────────────────────────

  Future<List<CategoryModel>> getAllCategories(String uid) async {
    final snap = await _catRef(uid).get();
    return snap.docs
        .map((d) => CategoryModel.fromMap(d.data() as Map<String, dynamic>))
        .toList();
  }

  Future<void> seedDefaultCategories(String uid, List<CategoryModel> defaults) async {
    final batch = _db.batch();
    for (final cat in defaults) {
      batch.set(_catRef(uid).doc(cat.id), cat.toMap());
    }
    await batch.commit();
  }

  Future<void> addCategory(String uid, CategoryModel cat) async {
    await _catRef(uid).doc(cat.id).set(cat.toMap());
  }

  Future<void> updateCategory(String uid, CategoryModel cat) async {
    await _catRef(uid).doc(cat.id).update(cat.toMap());
  }

  Future<void> deleteCategory(String uid, String catId) async {
    await _catRef(uid).doc(catId).delete();
  }

  // ────────────────────────────────────────────────
  // BUDGETS
  // ────────────────────────────────────────────────

  Future<List<BudgetModel>> getAllBudgets(String uid) async {
    final snap = await _budgetRef(uid).get();
    return snap.docs
        .map((d) => BudgetModel.fromMap(d.data() as Map<String, dynamic>))
        .toList();
  }

  Future<void> setBudget(BudgetModel budget) async {
    await _budgetRef(budget.userId).doc(budget.id).set(budget.toMap());
  }

  Future<void> updateBudget(BudgetModel budget) async {
    await _budgetRef(budget.userId).doc(budget.id).update(budget.toMap());
  }

  Future<void> deleteBudget(String uid, String budgetId) async {
    await _budgetRef(uid).doc(budgetId).delete();
  }

  // ────────────────────────────────────────────────
  // BILLS
  // ────────────────────────────────────────────────

  Future<List<BillModel>> getAllBills(String uid) async {
    final snap = await _billRef(uid)
        .orderBy('dueDate', descending: false)
        .get();
    return snap.docs
        .map((d) => BillModel.fromMap(d.data() as Map<String, dynamic>))
        .toList();
  }

  Future<void> addBill(BillModel bill) async {
    await _billRef(bill.userId).doc(bill.id).set(bill.toMap());
  }

  Future<void> updateBill(BillModel bill) async {
    await _billRef(bill.userId).doc(bill.id).update(bill.toMap());
  }

  Future<void> markBillPaid(String uid, String billId) async {
    await _billRef(uid).doc(billId).update({'isPaid': true});
  }

  Future<void> deleteBill(String uid, String billId) async {
    await _billRef(uid).doc(billId).delete();
  }
}
