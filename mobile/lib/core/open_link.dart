import 'package:logging/logging.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

final _log = Logger('OpenLink');

/// Deschide un link (ex. bonul unei cheltuieli) în browserul telefonului. Dacă nu se poate,
/// arată un mesaj. Adresa nu se scrie în log: un link de bon poate conține date personale.
Future<void> openExternalLink(BuildContext context, String url) async {
  final messenger = ScaffoldMessenger.of(context);
  final uri = Uri.tryParse(url.trim());
  var opened = false;
  if (uri != null && (uri.scheme == 'http' || uri.scheme == 'https')) {
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Exception catch (error) {
      _log.warning('Linkul nu a putut fi deschis: ${error.runtimeType}');
    }
  }
  if (opened) {
    _log.fine('Link deschis în browser');
    return;
  }
  _log.warning('Linkul nu a putut fi deschis');
  messenger.showSnackBar(
    const SnackBar(content: Text('Linkul nu a putut fi deschis.')),
  );
}
