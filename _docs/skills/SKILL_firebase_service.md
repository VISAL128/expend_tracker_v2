# SKILL — Firebase Firestore Service Pattern
# Finance App KH | Firestore CRUD

---

## 🎯 Purpose
When asked to build any Firebase service or Firestore operation,
ALWAYS follow this exact singleton service pattern.

---

## 🔥 Firestore Collection Map

```
users/{uid}/
  ├── transactions/{txnId}
  ├── debts/{debtId}
  ├── categories/{catId}
  ├── budgets/{budgetId}
  └── bills/{billId}
```

All data is scoped under `users/{uid}/` — NEVER write to root collections.

---

## 📐 FirestoreService Singleton Template

```dart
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

  Future<void> markBillPaid(String uid, String billId) async {
    await _billRef(uid).doc(billId).update({'isPaid': true});
  }

  Future<void> deleteBill(String uid, String billId) async {
    await _billRef(uid).doc(billId).delete();
  }
}
```

---

## ✅ Rules Claude MUST Follow

1. **Always** use singleton pattern — `FirestoreService.instance`
2. **Always** scope all reads/writes under `users/{uid}/subcollection`
3. **Always** use `.doc(item.id).set()` for add — never `.add()` (we control the ID with uuid)
4. **Always** use `batch.commit()` when writing multiple docs at once
5. **Always** order queries — transactions by `date desc`, debts/bills by `dueDate asc`
6. **Never** expose `FirebaseFirestore.instance` directly in Providers or Screens
7. **Always** cast Firestore data: `d.data() as Map<String, dynamic>`
8. **Always** enable offline persistence in `main.dart` (not in service)

---

## 🔐 FirebaseAuthService Template

```dart
// services/firebase_auth_service.dart

import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class FirebaseAuthService {
  FirebaseAuthService._();
  static final FirebaseAuthService instance = FirebaseAuthService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<UserCredential> signInWithEmail(String email, String password) async {
    return await _auth.signInWithEmailAndPassword(
      email: email, password: password,
    );
  }

  Future<UserCredential> registerWithEmail(String email, String password) async {
    return await _auth.createUserWithEmailAndPassword(
      email: email, password: password,
    );
  }

  Future<UserCredential?> signInWithGoogle() async {
    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) return null;
    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );
    return await _auth.signInWithCredential(credential);
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }
}
```

---

## 📖 How Claude Should Use This SKILL

When user says: *"Build the FirestoreService for transactions"*
→ Claude reads this SKILL
→ Follows singleton pattern
→ Scopes all ops under users/{uid}/
→ Returns complete ready-to-use Dart file
