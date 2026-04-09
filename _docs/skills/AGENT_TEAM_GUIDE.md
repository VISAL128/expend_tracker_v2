# 🤖 Agent Team Workflow Guide
# Finance App KH — How to Use Claude as Your Agent Team

---

## 🧠 The Concept

Since Claude.ai chat does not have a real agent team,
we simulate one by assigning Claude a specific ROLE each session.
Each role has its own SKILLs to upload and a specific job to do.

Think of it like hiring specialists:
- You don't ask your designer to write database code
- You don't ask your backend dev to design UI
- Each Claude session = one specialist doing one job

---

## 👥 Your 4-Agent Team

| Agent | Role | SKILLs to Upload | Planning Docs to Upload |
|---|---|---|---|
| 🏗️ **Architect** | Sets up project structure, Firebase, routing | none needed | `01_architecture.md` |
| 🔧 **Backend Dev** | Builds models, providers, services | `SKILL_flutter_provider.md` + `SKILL_firebase_service.md` | `03_data_models.md` |
| 🎨 **UI Dev** | Builds screens and widgets | `SKILL_screen_template.md` + `SKILL_widget_style.md` | `02_screens_navigation.md` + `06_flutter_components.md` |
| 🔍 **Reviewer** | Reviews, fixes bugs, refactors | All 4 SKILLs | Any file with errors |

---

## 📋 Step-by-Step: How to Run Each Agent

---

### 🏗️ AGENT 1 — Architect
**When:** Phase 1 & 2 of your build order
**Job:** Generate project setup files

#### How to Start:
1. Open a new Claude chat
2. Type this prompt:

```
You are the Architect agent for my Flutter Finance App (Khmer-First).

Your job is to generate the following files:
- pubspec.yaml (with all dependencies)
- main.dart (MultiProvider + Firebase init + GoRouter)
- firebase_options.dart placeholder
- lib/core/constants/app_colors.dart
- lib/core/constants/app_strings.dart (Khmer strings)
- lib/core/constants/app_routes.dart (GoRouter setup)

Rules:
- Provider for state management
- Firebase (Firestore + Auth) for database
- GoRouter for navigation
- Noto Sans Khmer + Poppins fonts
- Support light and dark theme

Here is my architecture plan:
[paste content of 01_architecture.md]
```

#### What you get back:
→ Copy each file Claude generates into your Flutter project

---

### 🔧 AGENT 2 — Backend Dev
**When:** Phase 2–5 of your build order
**Job:** Build models, providers, Firestore services

#### How to Start:
1. Open a new Claude chat
2. Upload: `SKILL_flutter_provider.md` + `SKILL_firebase_service.md` + `03_data_models.md`
3. Type this prompt:

```
You are the Backend Dev agent for my Flutter Finance App.

I have uploaded your SKILL files. Read them carefully before writing any code.
Follow SKILL_flutter_provider.md for all Provider classes.
Follow SKILL_firebase_service.md for all Firebase/Firestore code.
Follow 03_data_models.md for all model structures.

Today's task: Build the TransactionProvider.
File path: lib/providers/transaction_provider.dart
```

#### Example follow-up tasks in same chat:
```
Now build the DebtProvider.
File path: lib/providers/debt_provider.dart
```
```
Now build the FirestoreService (full file with all collections).
File path: lib/services/firestore_service.dart
```
```
Now build the FirebaseAuthService.
File path: lib/services/firebase_auth_service.dart
```

---

### 🎨 AGENT 3 — UI Dev
**When:** Phase 3–9 of your build order
**Job:** Build screens and widgets

#### How to Start:
1. Open a new Claude chat
2. Upload: `SKILL_screen_template.md` + `SKILL_widget_style.md` + `02_screens_navigation.md` + `06_flutter_components.md`
3. Type this prompt:

```
You are the UI Dev agent for my Flutter Finance App (Khmer-First).

I have uploaded your SKILL files. Read them carefully before writing any code.
Follow SKILL_screen_template.md for all screen structure.
Follow SKILL_widget_style.md for all colors, fonts, spacing, and widget specs.

Today's task: Build the DashboardScreen.
File path: lib/screens/dashboard/dashboard_screen.dart

Requirements:
- No AppBar (custom gradient header)
- BalanceCard at top with count-up animation
- Income/Expense summary row
- Recent transactions list (max 5, staggered animation)
- Quick action buttons: Add Expense, Add Income, Add Debt
- All text in Khmer using AppStrings
```

#### Example follow-up tasks in same chat:
```
Now build the BalanceCard widget.
File path: lib/widgets/cards/balance_card.dart
```
```
Now build the TransactionTile widget.
File path: lib/widgets/cards/transaction_tile.dart
```
```
Now build the AddTransactionScreen (form screen).
File path: lib/screens/transaction/add_transaction_screen.dart
```

---

### 🔍 AGENT 4 — Reviewer
**When:** After any agent produces code, or when you get errors
**Job:** Review, fix bugs, improve code quality

#### How to Start:
1. Open a new Claude chat
2. Upload ALL 4 SKILL files
3. Paste the code that has errors or needs review
4. Type this prompt:

```
You are the Code Reviewer agent for my Flutter Finance App.

I have uploaded all SKILL files. Use them as the standard to review against.

Here is the code that has an error:
[paste your Dart code]

Here is the error message:
[paste Flutter error]

Please:
1. Find the bug
2. Fix it following the SKILL rules
3. Return the complete corrected file
```

---

## 🗓️ Full Build Plan with Agents

| Phase | Agent | Task | Files Produced |
|---|---|---|---|
| 1 | 🏗️ Architect | Project setup | `pubspec.yaml`, `main.dart`, `app_colors.dart`, `app_strings.dart`, `app_routes.dart` |
| 2 | 🏗️ Architect | Auth screens | `login_screen.dart`, `register_screen.dart` |
| 2 | 🔧 Backend | Auth service + provider | `firebase_auth_service.dart`, `auth_provider.dart` |
| 3 | 🔧 Backend | Category setup | `category_model.dart`, `category_provider.dart` |
| 3 | 🎨 UI Dev | Dashboard | `dashboard_screen.dart`, `balance_card.dart` |
| 4 | 🔧 Backend | Transaction backend | `transaction_model.dart`, `transaction_provider.dart`, `firestore_service.dart` |
| 4 | 🎨 UI Dev | Transaction UI | `add_transaction_screen.dart`, `history_screen.dart`, `transaction_tile.dart` |
| 5 | 🔧 Backend | Debt backend | `debt_model.dart`, `debt_provider.dart` |
| 5 | 🎨 UI Dev | Debt UI | `debt_screen.dart`, `add_debt_screen.dart`, `debt_card.dart` |
| 6 | 🔧 Backend | Budget backend | `budget_model.dart`, `budget_provider.dart` |
| 6 | 🎨 UI Dev | Budget UI | `budget_screen.dart`, `budget_progress_card.dart` |
| 7 | 🎨 UI Dev | Reports UI | `reports_screen.dart`, `category_pie_chart.dart`, `monthly_bar_chart.dart` |
| 8 | 🔧 Backend | Notification service | `notification_service.dart` |
| 8 | 🎨 UI Dev | Bills UI | `bill_screen.dart`, `add_bill_screen.dart` |
| 9 | 🎨 UI Dev | Settings | `settings_screen.dart`, `theme_provider.dart` |
| ALL | 🔍 Reviewer | Bug fixes | Fixed versions of any broken files |

---

## 💡 Pro Tips for Working with Claude Agents

### Tip 1 — One task per message
```
✅ "Build the TransactionProvider"
❌ "Build all providers and all screens and the Firebase service"
```

### Tip 2 — Always remind the agent of its SKILLs
```
"Remember to follow SKILL_flutter_provider.md.
Now build the BudgetProvider."
```

### Tip 3 — Paste errors back immediately
```
"I got this error when running the code you gave me:
[error]
Please fix it."
```

### Tip 4 — Keep Backend and UI agents separate
- Backend agent chat → only models, providers, services
- UI agent chat → only screens and widgets
- This keeps context clean and focused

### Tip 5 — Use Reviewer agent for integration issues
When a screen and a provider don't connect properly,
give Reviewer agent BOTH files and ask it to fix the integration.

### Tip 6 — Upgrade to Claude Code for automation
If you install Claude Code (terminal), you can give it:
- All your SKILL files
- Your planning MDs
- Ask it to build entire phases autonomously
It will create files, run `flutter analyze`, and fix errors itself.

---

## 📁 Files to Keep Handy (Your Toolkit)

```
📁 Your Agent Toolkit/
├── Planning Docs (reference)
│   ├── 01_architecture.md
│   ├── 02_screens_navigation.md
│   ├── 03_data_models.md
│   ├── 04_khmer_ui_strings.md
│   ├── 05_mvp_build_order.md
│   ├── 06_flutter_components.md
│   └── 07_theme_and_animation.md
│
└── SKILL Files (upload to agents)
    ├── SKILL_flutter_provider.md    → Backend Dev agent
    ├── SKILL_firebase_service.md    → Backend Dev agent
    ├── SKILL_screen_template.md     → UI Dev agent
    └── SKILL_widget_style.md        → UI Dev agent
```

---

## 🚀 Quick Start (Do This First)

1. ✅ Download all 7 planning MDs + 4 SKILL MDs
2. ✅ Create your Flutter project: `flutter create finance_app_kh`
3. ✅ Open Agent 1 (Architect) chat → generate `pubspec.yaml` + `main.dart`
4. ✅ Setup Firebase project at console.firebase.google.com
5. ✅ Run `flutterfire configure` to generate `firebase_options.dart`
6. ✅ Open Agent 2 (Backend) chat → build all models + providers
7. ✅ Open Agent 3 (UI) chat → build Dashboard first
8. ✅ Test on device → paste errors to Agent 4 (Reviewer)
9. 🔁 Repeat for each phase in `05_mvp_build_order.md`
