/// Adresele ecranelor (go_router). Căile încep mereu cu `/`.
abstract final class Routes {
  static const splash = '/splash';
  static const login = '/login';
  static const finishOnWeb = '/finish-on-web';
  static const home = '/home';
  static const expenses = '/expenses';
  static const incomes = '/incomes';
  static const more = '/more';

  /// Formularele se deschid peste bara de tab-uri (sunt în afara shell-ului), cu `push`,
  /// ca „Înapoi” să ducă la tab-ul de unde ai pornit (Acasă sau Cheltuieli).
  static const expenseNew = '/expense/new';

  /// Cheltuiala de editat vine prin `extra` (API-ul nu are `GET expenses/<id>/`).
  static const expenseEdit = '/expense/edit';

  static const incomeNew = '/income/new';

  /// Venitul de editat vine prin `extra` (API-ul nu are `GET incomes/<id>/`).
  static const incomeEdit = '/income/edit';

  /// Lista datoriilor deschise (din tab-ul Cheltuieli), peste tab-uri.
  static const debts = '/debts';

  /// Economiile (doar admin, din tab-ul Venituri), peste tab-uri.
  static const savings = '/savings';
  static const savingsEntryNew = '/saving/new';

  /// Operațiunea de editat vine prin `extra`.
  static const savingsEntryEdit = '/saving/edit';

  /// Schimbarea parolei (din tab-ul „Mai mult”), peste tab-uri.
  static const changePassword = '/account/password';
}
