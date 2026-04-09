# 05 — MVP Build Order

## 🎯 Philosophy
Build the smallest working version first. Each phase should be testable on a real device before moving on.

---

## ✅ Phase 1 — Project Foundation
**Goal:** App runs, Firebase connected, theme applied

### Tasks:
- [ ] `flutter create finance_app_kh`
- [ ] Add all dependencies to `pubspec.yaml`
- [ ] Configure Firebase (Android + iOS)
- [ ] Setup `MultiProvider` in `main.dart`
- [ ] Apply custom theme (`AppTheme`)
- [ ] Setup GoRouter with all routes
- [ ] Build `SplashScreen` (logo + loading)
- [ ] Enable Firestore offline persistence

### Deliverable:
> App launches → Splash screen shows → navigates to Login

---

## ✅ Phase 2 — Auth
**Goal:** User can log in and log out

### Tasks:
- [ ] `AuthProvider` (isLoggedIn, currentUser, login, logout)
- [ ] `FirebaseAuthService` (signInWithEmail, signInWithGoogle, register)
- [ ] `LoginScreen` UI
- [ ] `RegisterScreen` UI
- [ ] GoRouter redirect logic (auth guard)

### Deliverable:
> User logs in → reaches Dashboard → logs out → back to Login

---

## ✅ Phase 3 — Dashboard + Categories
**Goal:** Home screen shows balance summary

### Tasks:
- [ ] `CategoryProvider` + seed default categories
- [ ] `TransactionProvider` (fetchAll, totalIncome, totalExpense, balance)
- [ ] `DashboardScreen` UI:
  - Balance card
  - Income / Expense summary
  - Recent transactions list
  - Quick action buttons
- [ ] Bottom navigation bar
- [ ] Animated list for recent transactions

### Deliverable:
> Dashboard shows $0.00 balance with empty state

---

## ✅ Phase 4 — Add Transaction + History
**Goal:** User can add expense/income and see history

### Tasks:
- [ ] `AddTransactionScreen` UI (amount, type, category, note, date)
- [ ] `TransactionProvider.add()` → saves to Firestore
- [ ] Dashboard auto-updates after save
- [ ] `HistoryScreen` UI with filter (Today / Week / Month / All)
- [ ] Search by keyword
- [ ] `TransactionDetailScreen`
- [ ] Edit + Delete transaction

### Deliverable:
> Add expense → see it in history → balance updates

---

## ✅ Phase 5 — Debt Tracking
**Goal:** User can track who owes who

### Tasks:
- [ ] `DebtProvider` (add, markPaid, delete, fetch)
- [ ] `DebtScreen` UI:
  - I Owe list
  - They Owe Me list
  - Total summary
- [ ] `AddDebtScreen` UI
- [ ] Mark as paid action
- [ ] Due date display + overdue highlight

### Deliverable:
> Add debt → see in list → mark as paid → disappears from active

---

## ✅ Phase 6 — Budget
**Goal:** User can set monthly budget and track usage

### Tasks:
- [ ] `BudgetProvider` (set, getUsage, isExceeded)
- [ ] `BudgetScreen` UI:
  - Overall budget progress bar
  - Per-category budget breakdown
- [ ] Alert when budget exceeded (in-app)

### Deliverable:
> Set $500 budget → add $300 expenses → see 60% used

---

## ✅ Phase 7 — Reports & Charts
**Goal:** User sees spending breakdown visually

### Tasks:
- [ ] `ReportsScreen` UI
- [ ] Pie chart (category breakdown) using `fl_chart`
- [ ] Bar chart (monthly spending trend)
- [ ] Month selector
- [ ] Total income vs expense for selected month

### Deliverable:
> Select month → see pie chart of spending by category

---

## ✅ Phase 8 — Bill Reminders + Notifications
**Goal:** User gets reminded of upcoming bills/debts

### Tasks:
- [ ] `BillProvider` (add, markPaid, delete)
- [ ] `BillScreen` UI
- [ ] `AddBillScreen` UI
- [ ] `NotificationService` setup
- [ ] Schedule notification for bill due date
- [ ] Schedule notification for debt due date

### Deliverable:
> Add bill with due date → receive local notification on time

---

## ✅ Phase 9 — Settings
**Goal:** User can personalize the app

### Tasks:
- [ ] `SettingsScreen` UI
- [ ] Dark/Light mode toggle (`ThemeProvider`)
- [ ] Currency settings (USD/KHR rate)
- [ ] PIN lock setup
- [ ] Language toggle (Khmer/English)

### Deliverable:
> Toggle dark mode → app switches instantly

---

## 🔮 Phase 10 — AI Insight (Optional)
**Goal:** Smart spending tips on dashboard

### Tasks:
- [ ] Analyze last 30 days transactions
- [ ] Generate insight messages
- [ ] Display insight card on dashboard

---

## 🔮 Phase 11 — Future Features
- Receipt scan (camera + OCR)
- PDF/Excel export
- Cloud backup
- Recurring transactions

---

## 📊 Build Priority Summary

| Phase | Feature | Priority |
|---|---|---|
| 1 | Foundation + Firebase | 🔴 Critical |
| 2 | Auth | 🔴 Critical |
| 3 | Dashboard + Categories | 🔴 Critical |
| 4 | Add Transaction + History | 🔴 Critical |
| 5 | Debt Tracking | 🔴 Critical |
| 6 | Budget | 🟡 High |
| 7 | Reports + Charts | 🟡 High |
| 8 | Bill Reminders | 🟡 High |
| 9 | Settings | 🟢 Medium |
| 10 | AI Insight | 🔵 Optional |
| 11 | Future Features | 🔵 Future |
