import 'package:intl/intl.dart';

import '../../auth/data/user.dart';

/// Data de pe ecranul Acasă, ca pe web: „marți, 23 decembrie”.
String formatHomeDate(DateTime date) =>
    DateFormat('EEEE, d MMMM', 'ro').format(date);

/// Textul introductiv de sub salut; adminul și userul văd mesaje diferite, ca pe web.
String homeIntro(User user) => user.isAdmin
    ? 'Ține evidența cheltuielilor și veniturilor într-un singur loc. '
          'Începe cu o acțiune rapidă de mai jos.'
    : 'Ce ai cheltuit sau încasat azi? Adaugă în câteva secunde.';
