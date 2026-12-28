/// Adresele ecranelor (go_router). Căile încep mereu cu `/`.
abstract final class Routes {
  static const splash = '/splash';
  static const login = '/login';
  static const finishOnWeb = '/finish-on-web';
  static const home = '/home';
  static const expenses = '/expenses';

  /// Formularele se deschid peste bara de tab-uri (sunt în afara shell-ului), cu `push`,
  /// ca „Înapoi” să ducă la tab-ul de unde ai pornit (Acasă sau Cheltuieli).
  static const expenseNew = '/expense/new';

  /// Cheltuiala de editat vine prin `extra` (API-ul nu are `GET expenses/<id>/`).
  static const expenseEdit = '/expense/edit';
}
