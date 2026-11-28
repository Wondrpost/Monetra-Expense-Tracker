import 'package:dio/dio.dart';
import 'package:expense_tracker/main.dart';
import 'package:expense_tracker/models/budget.dart';
import 'package:expense_tracker/models/category.dart';
import 'package:expense_tracker/models/session.dart';
import 'package:expense_tracker/models/transaction.dart';
import 'package:expense_tracker/providers/app_providers.dart';
import 'package:expense_tracker/providers/auth_provider.dart';
import 'package:expense_tracker/screens/home_screen.dart';
import 'package:expense_tracker/screens/login_screen.dart';
import 'package:expense_tracker/screens/register_screen.dart';
import 'package:expense_tracker/services/api_service.dart';
import 'package:expense_tracker/theme/sky_palette.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// In-memory API so the widget tests never touch the network.
class _FakeApi extends ApiService {
  _FakeApi() : super(Dio());

  int loginCalls = 0;
  Object? loginError;
  Object? registerError;
  final List<double> budgetUpdates = [];
  double _limit = 3000000;

  @override
  Future<Session> login({required String email, required String password}) async {
    loginCalls++;
    if (loginError != null) throw loginError!;
    return Session(token: 'tok-login', name: 'Nikolas', email: email);
  }

  @override
  Future<Session> register({
    required String name,
    required String email,
    required String password,
  }) async {
    if (registerError != null) throw registerError!;
    return Session(token: 'tok-register', name: name, email: email);
  }

  @override
  Future<TransactionSummary> getSummary() async => const TransactionSummary(
      totalIncome: 0, totalExpense: 0, balance: 0);

  @override
  Future<List<TransactionModel>> getTransactions({
    String? search,
    String? type,
    String? month,
  }) async =>
      [];

  @override
  Future<List<Category>> getCategories() async => [];

  BudgetStatus _status() => BudgetStatus(
      monthlyLimit: _limit,
      spent: 0,
      remaining: _limit,
      percentage: 0,
      month: '2026-11');

  @override
  Future<BudgetStatus> getBudget() async => _status();

  @override
  Future<BudgetStatus> updateBudget(double monthlyLimit) async {
    budgetUpdates.add(monthlyLimit);
    _limit = monthlyLimit;
    return _status();
  }
}

DioException _httpError(String path, int status) {
  final options = RequestOptions(path: path);
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response(requestOptions: options, statusCode: status),
  );
}

const _storedSession = {
  'access_token': 'tok-stored',
  'user_name': 'Nikolas',
  'user_email': 'nikolas@example.com',
};

void main() {
  setUpAll(() => initializeDateFormatting('id_ID', null));

  late _FakeApi api;
  late SharedPreferences prefs;

  Future<void> pumpApp(WidgetTester tester, Map<String, Object> stored) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues(stored);
    prefs = await SharedPreferences.getInstance();
    api = _FakeApi();

    await tester.pumpWidget(ProviderScope(
      retry: (retryCount, error) => null,
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        apiServiceProvider.overrideWithValue(api),
      ],
      child: ExpenseTrackerApp(
        theme: ThemeData(extensions: const [SkyPalette.day]),
        darkTheme: ThemeData(
            brightness: Brightness.dark,
            extensions: const [SkyPalette.night]),
      ),
    ));
    await tester.pumpAndSettle();
  }

  group('initial routing', () {
    testWidgets('no stored token opens LoginScreen', (tester) async {
      await pumpApp(tester, {});
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(HomeScreen), findsNothing);
    });

    testWidgets('stored token opens HomeScreen with the user name greeting',
        (tester) async {
      await pumpApp(tester, _storedSession);
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.text('Selamat datang, Nikolas'), findsOneWidget);
      expect(find.textContaining('👋'), findsNothing);
    });
  });

  group('login', () {
    testWidgets('empty form shows validation errors and does not call API',
        (tester) async {
      await pumpApp(tester, {});
      await tester.tap(find.byKey(const Key('login-submit')));
      await tester.pump();
      expect(find.text('Email wajib diisi'), findsOneWidget);
      expect(find.text('Password wajib diisi'), findsOneWidget);
      expect(api.loginCalls, 0);
    });

    testWidgets('invalid email format is rejected', (tester) async {
      await pumpApp(tester, {});
      await tester.enterText(find.byKey(const Key('login-email')), 'bukan-email');
      await tester.enterText(find.byKey(const Key('login-password')), 'x');
      await tester.tap(find.byKey(const Key('login-submit')));
      await tester.pump();
      expect(find.text('Format email tidak valid'), findsOneWidget);
      expect(api.loginCalls, 0);
    });

    testWidgets('success opens Home and persists the session', (tester) async {
      await pumpApp(tester, {});
      await tester.enterText(
          find.byKey(const Key('login-email')), 'nikolas@example.com');
      await tester.enterText(
          find.byKey(const Key('login-password')), 'rahasia123');
      await tester.tap(find.byKey(const Key('login-submit')));
      await tester.pumpAndSettle();

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.text('Selamat datang, Nikolas'), findsOneWidget);
      expect(prefs.getString('access_token'), 'tok-login');
      expect(prefs.getString('user_name'), 'Nikolas');
      expect(prefs.getString('user_email'), 'nikolas@example.com');
    });

    testWidgets('wrong password shows a friendly message', (tester) async {
      await pumpApp(tester, {});
      api.loginError = _httpError('/auth/login', 401);
      await tester.enterText(
          find.byKey(const Key('login-email')), 'nikolas@example.com');
      await tester.enterText(
          find.byKey(const Key('login-password')), 'salah1234');
      await tester.tap(find.byKey(const Key('login-submit')));
      await tester.pumpAndSettle();

      expect(find.text('Email atau password salah.'), findsOneWidget);
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(prefs.getString('access_token'), isNull);
    });
  });

  group('register', () {
    testWidgets('Login -> Register -> back to Login', (tester) async {
      await pumpApp(tester, {});
      await tester.tap(find.widgetWithText(TextButton, 'Daftar'));
      await tester.pumpAndSettle();
      expect(find.byType(RegisterScreen), findsOneWidget);

      await tester.tap(find.widgetWithText(TextButton, 'Masuk'));
      await tester.pumpAndSettle();
      expect(find.byType(RegisterScreen), findsNothing);
      expect(find.byType(LoginScreen), findsOneWidget);
    });

    testWidgets('validates password length', (tester) async {
      await pumpApp(tester, {});
      await tester.tap(find.widgetWithText(TextButton, 'Daftar'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('register-name')), 'Budi');
      await tester.enterText(
          find.byKey(const Key('register-email')), 'budi@example.com');
      await tester.enterText(
          find.byKey(const Key('register-password')), 'pendek');
      await tester.tap(find.byKey(const Key('register-submit')));
      await tester.pump();
      expect(find.text('Password minimal 8 karakter'), findsOneWidget);
    });

    testWidgets('duplicate email shows a friendly message', (tester) async {
      await pumpApp(tester, {});
      api.registerError = _httpError('/auth/register', 400);
      await tester.tap(find.widgetWithText(TextButton, 'Daftar'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('register-name')), 'Budi');
      await tester.enterText(
          find.byKey(const Key('register-email')), 'budi@example.com');
      await tester.enterText(
          find.byKey(const Key('register-password')), 'rahasia123');
      await tester.tap(find.byKey(const Key('register-submit')));
      await tester.pumpAndSettle();
      expect(find.text('Email sudah terdaftar. Silakan masuk.'), findsOneWidget);
      expect(find.byType(RegisterScreen), findsOneWidget);
    });

    testWidgets('success pops Register and lands on Home', (tester) async {
      await pumpApp(tester, {});
      await tester.tap(find.widgetWithText(TextButton, 'Daftar'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('register-name')), 'Budi');
      await tester.enterText(
          find.byKey(const Key('register-email')), 'budi@example.com');
      await tester.enterText(
          find.byKey(const Key('register-password')), 'rahasia123');
      await tester.tap(find.byKey(const Key('register-submit')));
      await tester.pumpAndSettle();

      expect(find.byType(RegisterScreen), findsNothing);
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.text('Selamat datang, Budi'), findsOneWidget);
    });
  });

  group('logout', () {
    testWidgets('asks for confirmation; Batal keeps the session',
        (tester) async {
      await pumpApp(tester, _storedSession);
      await tester.tap(find.byTooltip('Keluar'));
      await tester.pumpAndSettle();
      expect(find.text('Keluar dari akun?'), findsOneWidget);

      await tester.tap(find.widgetWithText(TextButton, 'Batal'));
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(prefs.getString('access_token'), 'tok-stored');
    });

    testWidgets('Keluar returns to Login and clears storage', (tester) async {
      await pumpApp(tester, _storedSession);
      await tester.tap(find.byTooltip('Keluar'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Keluar'));
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(HomeScreen), findsNothing);
      expect(prefs.getString('access_token'), isNull);
    });
  });

  group('budget dialog', () {
    Future<void> openDialog(WidgetTester tester) async {
      await tester.tap(find.byTooltip('Ubah budget'));
      await tester.pumpAndSettle();
      expect(find.text('Ubah Budget Bulanan'), findsOneWidget);
    }

    testWidgets('save closes cleanly, updates budget, shows SnackBar',
        (tester) async {
      await pumpApp(tester, _storedSession);
      await openDialog(tester);
      await tester.enterText(find.byKey(const Key('budget-input')), '1500000');
      await tester.tap(find.widgetWithText(FilledButton, 'Simpan'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Ubah Budget Bulanan'), findsNothing);
      expect(api.budgetUpdates, [1500000]);
      expect(find.text('Budget berhasil diperbarui'), findsOneWidget);
    });

    testWidgets('Batal and tapping outside close without errors or update',
        (tester) async {
      await pumpApp(tester, _storedSession);
      await openDialog(tester);
      await tester.tap(find.widgetWithText(TextButton, 'Batal'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Ubah Budget Bulanan'), findsNothing);

      await openDialog(tester);
      await tester.tapAt(const Offset(10, 10)); // barrier
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Ubah Budget Bulanan'), findsNothing);
      expect(api.budgetUpdates, isEmpty);
    });

    testWidgets('empty value is rejected and the dialog stays open',
        (tester) async {
      await pumpApp(tester, _storedSession);
      await openDialog(tester);
      await tester.enterText(find.byKey(const Key('budget-input')), '');
      await tester.tap(find.widgetWithText(FilledButton, 'Simpan'));
      await tester.pump();
      expect(find.text('Masukkan nominal budget'), findsOneWidget);
      expect(find.text('Ubah Budget Bulanan'), findsOneWidget);
      expect(api.budgetUpdates, isEmpty);
    });
  });
}
