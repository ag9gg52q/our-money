import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/lookups.dart';
import '../data/lookups_api.dart';

// `autoDispose`: listele se cer din nou la fiecare deschidere a formularului, ca o categorie
// adăugată între timp pe site să apară. Fără reîncercare automată, ca eroarea să se vadă imediat.

final categoriesProvider = FutureProvider.autoDispose<List<Category>>(
  (ref) => ref.watch(lookupsApiProvider).fetchCategories(),
  retry: (retryCount, error) => null,
);

final subcategoriesProvider = FutureProvider.autoDispose
    .family<List<Subcategory>, String>(
      (ref, categoryId) =>
          ref.watch(lookupsApiProvider).fetchSubcategories(categoryId),
      retry: (retryCount, error) => null,
    );

final membersProvider = FutureProvider.autoDispose<List<Member>>(
  (ref) => ref.watch(lookupsApiProvider).fetchMembers(),
  retry: (retryCount, error) => null,
);

final incomeSourcesProvider = FutureProvider.autoDispose<List<IncomeSource>>(
  (ref) => ref.watch(lookupsApiProvider).fetchIncomeSources(),
  retry: (retryCount, error) => null,
);
