import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/budget_model.dart';
import '../models/transaction_model.dart';

/// Cloud Firestore-мен жұмыс (CRUD).
/// Деректер құрылымы:
///   users/{uid}                        — профиль (name, email, createdAt)
///   users/{uid}/transactions/{id}      — кіріс/шығыс операциялары
///   users/{uid}/budgets/{category}     — категория бойынша айлық лимит
class FinanceRepository {
  FinanceRepository(this.uid);

  final String uid;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Желі болмаса Firestore жазбаны құрылғыда сақтап, кейін синхрондайды.
  /// Сондықтан ұзақ күтпей, 10 секундтан кейін TimeoutException шығарамыз.
  static const Duration timeout = Duration(seconds: 10);

  DocumentReference<Map<String, dynamic>> get _userDoc =>
      _db.collection('users').doc(uid);

  CollectionReference<Map<String, dynamic>> get _transactions =>
      _userDoc.collection('transactions');

  CollectionReference<Map<String, dynamic>> get _budgets =>
      _userDoc.collection('budgets');

  // ---------- Профиль ----------

  Future<void> createProfile(String name, String email) {
    return _userDoc.set({
      'name': name,
      'email': email,
      'createdAt': DateTime.now().toIso8601String(),
    }).timeout(timeout);
  }

  Future<Map<String, dynamic>?> loadProfile() async {
    final snapshot = await _userDoc.get().timeout(timeout);
    return snapshot.data();
  }

  // ---------- Операциялар (CRUD) ----------

  /// Read: операциялар тізімін нақты уақытта тыңдау (жаңасы бірінші)
  Stream<List<FinanceTransaction>> watchTransactions() {
    return _transactions.orderBy('date', descending: true).snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => FinanceTransaction.fromJson(doc.data(), id: doc.id))
              .toList(),
        );
  }

  /// Create
  Future<void> addTransaction(FinanceTransaction t) =>
      _transactions.add(t.toJson()).timeout(timeout);

  /// Update
  Future<void> updateTransaction(FinanceTransaction t) =>
      _transactions.doc(t.id).update(t.toJson()).timeout(timeout);

  /// Delete
  Future<void> deleteTransaction(String id) =>
      _transactions.doc(id).delete().timeout(timeout);

  // ---------- Бюджет ----------

  Stream<List<Budget>> watchBudgets() {
    return _budgets.snapshots().map(
          (snapshot) =>
              snapshot.docs.map((doc) => Budget.fromJson(doc.data())).toList(),
        );
  }

  /// Create/Update: құжат id-і — категория id-і
  Future<void> saveBudget(Budget budget) =>
      _budgets.doc(budget.category).set(budget.toJson()).timeout(timeout);

  Future<void> deleteBudget(String category) =>
      _budgets.doc(category).delete().timeout(timeout);
}
