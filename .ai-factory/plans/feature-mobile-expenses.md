# Plan de implementare: Aplicația mobilă — felia 1 (Cheltuieli)

Branch: feature/mobile-expenses
Created: 2026-12-23

## Original Request
aplicația mobilă — felia 1: Cheltuieli pe mobil. Vezi .ai-factory/RESEARCH.md

## Settings
- Testing: yes
- Logging: verbose
- Docs: yes
- Mod de lucru: Claude implementează task-urile direct în fișiere, le verifică (analyze, format, teste) și apoi
  explică implementarea în detaliu (explicații în română). Commit / push doar la cererea utilizatorului.
- Scopul feliei (ales de utilizator la planificare): listă + total pe lună, adăugare, editare + ștergere.
  **În afara scopului:** template-uri, filtre pe persoană / categorie, sortare, datorii (felia 3),
  orice schimbare de backend.

## Roadmap Linkage
Milestone: "none"
Rationale: "Skipped by user" — ROADMAP.md nu are încă un milestone pentru aplicația mobilă (se adaugă separat).

## Research Context
Source: `.ai-factory/RESEARCH.md` (Active Summary, Updated: 2026-12-14 13:45, SHA256: 216a831ca6fc8130143041dcbdc5a0e00897869c52d928a72080331a125cda7f)

Topic: Aplicație mobilă Android (Flutter) pentru platforma our-money

Goal: O aplicație mobilă Android, construită în Flutter, care folosește backend-ul Django existent
(publicat pe Vercel, API sub `/api/v1/`). Scopul principal al utilizatorului este să capete
experiență în dezvoltarea de aplicații mobile (limbajul nu contează). Aplicația e folosită de
circa 2 persoane din gospodărie, toate pe Android.

Constraints:
- Doar Android (toți membrii gospodăriei au Android); iOS nu este în scop.
- Dezvoltare pe Windows, fără Mac.
- Fără server local pentru utilizatori: aplicația de release vorbește direct cu backend-ul de
  producție de pe Vercel (HTTPS).
- Distribuire privată, gratuită: APK semnat, trimis manual celor ~2 persoane; nu e listat public.
  Protecția reală a datelor rămâne pe backend (cont + cod de invitație, date izolate pe gospodărie).
- Backend-ul folosește acum doar `SessionAuthentication` (cookie `sessionid` + CSRF, same-origin;
  `SESSION_COOKIE_AGE` = 1 zi cu `SESSION_SAVE_EVERY_REQUEST = True`, deci expiră după o zi de
  inactivitate) — fapt verificat în `settings.py` și `client.ts`. Evaluare (inferență, nu testat):
  cookie-urile + CSRF sunt incomode pentru un client nativ, de aceea se alege token auth.
- Modul de lucru din proiect: utilizatorul scrie codul, Claude ghidează pas cu pas și face review;
  explicații în română.

Decisions:
- Tehnologie: Flutter (Dart). Considerate și respinse: PWA/Capacitor (prea puțină experiență
  mobilă), React Native + Expo, .NET MAUI (abstracție groasă, tooling fragil, nișă), Kotlin nativ.
- Backend: se adaugă autentificare pe token lângă sesiune (web-ul rămâne neschimbat);
  API-ul existent e folosit așa cum e. Token-ul se păstrează pe telefon în stocare securizată
  (ex. `flutter_secure_storage`).
- Distribuire: doar metode gratuite — APK de release semnat cu keystore propriu, instalat prin
  cablu USB (`adb install` sau copiere fișier) ori trimis ca fișier. Fără Google Play și fără
  servicii plătite. (Înlocuiește varianta anterioară care păstra Play Internal testing ca rezervă.)
  Actualizările se fac la fel, manual, peste versiunea existentă.
- Autentificare pe mobil: doar login (fără signup și fără crearea / alăturarea la gospodărie).
  Un utilizator fără rol / gospodărie primește pe mobil un mesaj să finalizeze pe site.
- Sesiune pe mobil nelimitată: token fără expirare → `rest_framework.authtoken` (inclus în DRF).
  Logout-ul de pe telefon șterge token-ul pe server.
- Doar online în prima versiune; offline nu e în scop (eventual mai târziu, decis separat).
- Endpoint-uri de login / logout pe token separate de cele web (ex. `/api/v1/auth/token/login/`,
  `/api/v1/auth/token/logout/`); fluxul web `login/` / `logout/` rămâne neatins.
- Stack Flutter: Riverpod (state), `go_router` (navigare, cu redirect-uri similare cu
  `RequireAuth` / `RequireRole`), `dio` (client HTTP cu interceptor pentru token și 401 → login),
  `flutter_secure_storage` (token), modele JSON scrise de mână la început.
- Organizare: folder `mobile/` în același repo (fără cod partajat cu `frontend/`); teste unitare pe
  logică de la început, widget tests mai târziu; build de release manual (`flutter build apk --release`),
  CI eventual mai târziu.
- UI-ul mobil este propriu, diferit de cel din browser (nu o copie a layout-ului web). Setările de
  sistem (nomenclatoare, template-uri, gospodărie, rapoarte) NU există pe mobil — rămân doar pe web.
  (Înlocuiește formularea anterioară „Acasă ca pe web” și cardul „Setări sistem” cu „În curând”.)
- Acasă în felia 0: ecran minim, cu design mobil propriu (salut / utilizatorul, gospodăria, logout);
  intrările spre funcționalitățile viitoare (Cheltuieli, Venituri etc.) apar dezactivate cu
  „În curând” până există felia lor.
- Direcția de design mobil: navigare principală cu bară de jos și tab-uri (ex. Acasă, Cheltuieli,
  Venituri, Mai mult; tab-urile fără felie încă sunt dezactivate cu „În curând”); se păstrează
  culorile și fontul web-ului (`frontend/src/index.css`) într-o temă Material 3; ecranele sunt
  propuse direct în cod și ajustate după ce se văd pe emulator (fără schiță prealabilă în Figma).
- Dezvoltare și testare fără APK instalat: aplicația rulează pe emulatorul Android (Android Studio,
  `flutter run`, hot reload) conectată la Django local (`10.0.2.2:8000`) sau la producție.
  APK-ul de release se construiește și se instalează pe telefoane abia la final, după ce toate
  feliile sunt gata. (Înlocuiește „fiecare felie se termină cu un APK instalabil”.)
- Implicații pentru dezvoltarea locală (inferență, de verificat la implementare): `10.0.2.2` trebuie
  adăugat în `ALLOWED_HOSTS` din `.env` local (acum `.env.example` are `localhost,127.0.0.1`);
  Android poate bloca HTTP necriptat, deci e posibil să fie nevoie de o permisiune de cleartext
  doar pentru build-ul de debug.
- Revocarea token-urilor (telefon pierdut): NU intră în felia 0. Soluția aleasă: schimbare de parolă
  pe web (endpoint + ecran — funcție nouă, pentru că aplicația nu are încă schimbare de parolă în
  `ourmoney/users/`) care șterge token-ul userului. Se face ca task final, după feliile mobile.
  (Înlocuiește formularea anterioară „implementată de la început”.) Până atunci, riscul de telefon
  pierdut e acceptat explicit.
- `authtoken` are un singur token per utilizator: logout-ul de pe un dispozitiv deconectează toate
  dispozitivele acelui utilizator (acceptabil: un telefon per persoană).
- Felii (ordinea propusă): 0 fundație (singura cu backend nou: token auth) → 1 cheltuieli →
  2 venituri → 3 datorii → 4 economii → final: schimbarea parolei + revocarea token-ului,
  keystore, APK de release și instalarea pe telefoane.
  Ce intră după felia 0 se reconfirmă la finalul fiecărei felii.
- De fixat de la început (greu de schimbat ulterior): Application ID (la `flutter create --org`);
  adresa API configurabilă per mediu (ex. `--dart-define`; emulatorul vede calculatorul la
  `10.0.2.2`). La final: keystore-ul de semnare păstrat în siguranță, în afara git-ului (aceeași
  cheie e necesară pentru toate actualizările); actualizările cer `versionCode` crescător.
- Scopul funcțional se decide treptat (felii verticale), nu de la început; fundația trebuie să
  permită adăugarea feliilor fără refacere. Paritatea cu web-ul nu e un obiectiv (fără setări).

Open questions:
- Conținutul exact al feliilor 1–4 (ce ecrane / acțiuni intră); se decide la începutul fiecăreia.
- Calendarul cerinței Google de verificare a dezvoltatorilor pentru APK-urile instalate în afara
  magazinului (nesigur pentru regiunea utilizatorului; de verificat la distribuire). Din
  cunoștințele asistentului, `adb install` ar rămâne posibil — neverificat.

Success signals:
- Cele 2 persoane instalează APK-ul și folosesc aplicația cu datele reale, fără server local.
- Login pe mobil prin token, fără schimbări de comportament pe web.
- Fiecare felie se termină verificată pe emulator (rulează, testele trec).

Next step: `/aif-plan full` pentru felia 0 (fundația): token auth pe backend + proiectul Flutter
`mobile/` (tema, navigarea cu tab-uri, login, Acasă minimă), rulat pe emulator.

## Requirements Reconciliation
Authority: `## Research Context` (de mai sus) pentru scop și decizii; alegerile utilizatorului de la planificare
(scopul feliei, din `## Settings`); `.ai-factory/rules/base.md` și `AGENTS.md` pentru convenții; API-ul
existent (`ourmoney/expenses/`, neschimbat) pentru contract. Nicio contradicție între surse.

Constatări din cod care fixează contractul (API-ul nu se modifică):
- `GET expenses/?date_from&date_to` → `{expenses: [...], total: "123.45", open_debts_count}`; ordinea implicită
  `-date, -created_at` (`Expense.Meta.ordering`). Nu există `GET expenses/<id>/` — editarea pornește de la
  obiectul deja încărcat în listă.
- `POST expenses/` și `PATCH expenses/<id>/` (parțial). Obligatorii: `date`, `amount` (≥ 0.01), `store`,
  `person`, `category`, `subcategory`; opționale `note`, `link` (doar `http://` / `https://`). Subcategoria
  trebuie să aparțină categoriei. Categoria / subcategoria trebuie să fie active, **cu excepția valorii curente**
  a cheltuielii editate (`with_current`). Persoana = un membru al gospodăriei (sau persoana curentă).
- `debts` e opțional: un PATCH **fără** `debts` nu atinge datoriile (`update_expense`: `debts is None`), dar
  `_check_open_debts` poate respinge cu 400 `{"debts": [...]}` dacă noua sumă e sub totalul datoriilor
  deschise sau dacă persoana devine unul dintre datornici. Pe mobil nu există câmp `debts` → eroarea se
  afișează ca bandă deasupra formularului.
- `DELETE expenses/<id>/` → 204; datoriile cheltuielii se șterg în cascadă (`ExpenseDebt.expense` CASCADE),
  ca pe web.
- Orice membru (admin sau user) poate adăuga / edita / șterge orice cheltuială a gospodăriei (`IsHouseholdMember`).
- Liste pentru formular: `GET categories/` și `GET categories/<id>/subcategories/` (`{id, name, is_active}`),
  `GET households/current/` → `members: [{id, username, ...}]`.
- Sumele de bani: Dart nu are `Decimal` nativ, iar regula proiectului interzice `float` pentru bani →
  pe mobil suma rămâne **text** în formatul API-ului (`"1234.50"`): validare și formatare pe șir de caractere,
  fără `double`. Web-ul face la fel (`toApiAmount` / `toDisplayAmount`).
- Web-ul (`frontend/src/expenses/ExpenseModal.tsx`): implicit data = azi, persoana = userul curent; lista de
  categorii / subcategorii = active + valoarea curentă la editare; textul de confirmare la ștergere din
  `DeleteExpenseModal.tsx`. Mobilul reia aceleași texte.

| Combinație suportată | Intrare / validare | Rezultat | Verificare |
|----------------------|--------------------|----------|------------|
| Listă pe lună | `date_from` = ziua 1, `date_to` = ultima zi a lunii alese | cheltuielile lunii (cele mai noi primele), totalul și numărul lor | test (intervalul lunii, inclusiv februarie / an bisect) + manual |
| Schimbarea lunii | ‹ / › în antet | lista lunii noi; luna aleasă se păstrează între tab-uri | test (shift lună, an nou) + manual |
| Adăugare | toate obligatoriile; sumă `^\d+([.,]\d{1,2})?$` și > 0; link opțional http(s) | 201; lista se reîncarcă pe luna cheltuielii; mesaj „Cheltuiala a fost adăugată.” | test (validatori, sumă) + manual |
| Editare (fără datorii) | aceleași validări; categoria / subcategoria inactivă curentă rămâne selectabilă | 200; lista reîncărcată | manual |
| Editare cu datorii deschise, sumă sub totalul lor | PATCH fără `debts` | 400 `debts` → bandă de eroare, formularul rămâne deschis | test (eroare pe câmp necunoscut → bandă) + manual |
| Ștergere | confirmare cu suma, data și categoria | 204; lista reîncărcată; mesaj „Cheltuiala a fost ștearsă.” | manual |
| Schimbarea categoriei în formular | — | subcategoria se golește și se reîncarcă pentru noua categorie | manual |
| Token respins pe un endpoint de date (401 / 403) | — | `handleAuthError()` re-verifică `auth/me/`; logout doar dacă și acela e respins | test (interceptor) |
| Server indisponibil | — | ecran de eroare cu „Reîncearcă” în listă; bandă de eroare în formular | manual (Django oprit) |
| Lună fără cheltuieli | — | stare goală „Nicio cheltuială în luna aceasta.” + buton de adăugare | manual |

## Commit Plan
- **Commit 1** (după task-urile 1–5): `feat(mobile): expenses data layer and state`
- **Commit 2** (după task-urile 6–10): `feat(mobile): expenses list, add, edit and delete`

Fiecare commit actualizează documentația de context pentru ce adaugă (`AGENTS.md`, `.ai-factory/ARCHITECTURE.md`,
`.ai-factory/DESCRIPTION.md`, `README.md` dacă e cazul — conform `CLAUDE.md`).
Înainte de fiecare commit (din `mobile/`): `dart format lib test`, `flutter analyze`, `flutter test`.

## Tasks

### Faza 1: Nucleul — formatare și erori de autentificare

- [x] Task 1: Sume și luni (funcții pure)
  - `mobile/lib/core/format/money.dart`:
    - `formatAmount(String apiAmount)` → `"1.234,50 lei"` (separator de mii `.`, zecimale `,`, mereu 2 zecimale),
      lucrând pe șir, fără `double`; acceptă și sume negative pentru viitor (economii).
    - `parseAmountInput(String input)` → șirul pentru API (`"12,5"` → `"12.50"`) sau `null` dacă e invalid
      (gol, litere, > 2 zecimale, zero). `toInputAmount(String apiAmount)` → `"12,50"` pentru editare.
  - `mobile/lib/core/format/months.dart`: tip `YearMonth` (an, lună) cu `current()`, `shift(int)`,
    `firstDay` / `lastDay` (`DateTime`), `contains(DateTime)`, egalitate; `formatYearMonth()` → „decembrie 2026”;
    `formatApiDate(DateTime)` → `"2026-12-23"`; `parseApiDate(String)`; `formatDayHeader(DateTime)` →
    „marți, 23 decembrie”.
  - `formatExpenseCount(int)` (în `money.dart` sau un fișier `counts.dart`): „1 cheltuială”, „5 cheltuieli”,
    „20 de cheltuieli” — aceeași regulă ca `frontend/src/utils/format.ts`.
  - Logging: n/a (funcții pure).

- [x] Task 2: Erorile de autentificare pe endpoint-urile de date (depinde de 1)
  - `mobile/lib/core/api/api_client.dart`: în interceptor, la 401 / 403 pe o cale care **nu** începe cu
    `auth/`, apelează `ref.read(authControllerProvider.notifier).handleAuthError()` (fără `await`, o singură
    verificare în curs — un flag previne apeluri repetate). Căile `auth/` sunt excluse ca să nu apară o buclă
    (`handleAuthError` cheamă `auth/me/`).
  - Atenție la dependența circulară la construcție: `ref.read` se face doar în callback, la momentul erorii.
  - Logging: WARNING „Cerere respinsă (status) pe <cale>; re-verific sesiunea” — fără token sau headere.

### Faza 2: Datele

- [x] Task 3: Modele (depinde de 1)
  - `mobile/lib/features/expenses/data/expense.dart`: `Expense` (id, date `DateTime`, amount `String`, store,
    note, link, person / personName, category / categoryName, subcategory / subcategoryName,
    `hasOpenDebts` din `debts[].status == 'open'`) cu `fromJson`; `ExpenseList` (expenses, total `String`,
    `count`); `ExpenseInput` (câmpurile editabile, fără `debts`) cu `toJson()` (`date` ca `YYYY-MM-DD`,
    `note` / `link` goale ca `""`).
  - `mobile/lib/features/lookups/data/lookups.dart`: `Category`, `Subcategory` (id, name, isActive),
    `Member` (id, username) cu `fromJson`.
  - Logging: n/a.

- [x] Task 4: Apelurile API (depinde de 3)
  - `mobile/lib/features/expenses/data/expenses_api.dart`: `ExpensesApi(Dio)` cu `fetchMonth(YearMonth)`
    (`GET expenses/` cu `date_from` / `date_to`), `create(ExpenseInput)`, `update(String id, ExpenseInput)`
    (PATCH, fără `debts`), `delete(String id)`; erorile ca `ApiException` (același `_send` ca `AuthApi` —
    extras într-un helper comun `core/api/send.dart` folosit de ambele). `expensesApiProvider`.
  - `mobile/lib/features/lookups/data/lookups_api.dart`: `fetchCategories()`, `fetchSubcategories(categoryId)`,
    `fetchMembers()` (din `households/current/`); `lookupsApiProvider`.
  - Căile relative, fără `/` la început, cu `/` la final (regula din `AGENTS.md`).
  - Logging: FINE la fiecare apel cu parametrii neconfidențiali (luna, id-uri); cererile sunt deja logate de
    interceptor.

- [x] Task 5: Starea (Riverpod) (depinde de 4)
  - `mobile/lib/features/expenses/application/expenses_providers.dart`:
    - `selectedExpensesMonthProvider` (`Notifier<YearMonth>`: `previous()`, `next()`, `select(YearMonth)`).
    - `monthExpensesProvider` (`FutureProvider.family<ExpenseList, YearMonth>`).
    - `ExpenseActions` (sau metode într-un `Notifier`): `save(ExpenseInput, {String? id})` și `delete(Expense)`
      → apel API, apoi `ref.invalidate(monthExpensesProvider)` și selectarea lunii cheltuielii salvate.
  - `mobile/lib/features/lookups/application/lookups_providers.dart`: `categoriesProvider`,
    `subcategoriesProvider` (family pe categorie), `membersProvider` (`FutureProvider`, cu `autoDispose` unde are
    sens, ca listele să se reîncarce la redeschiderea formularului).
  - Logging: INFO la salvare / ștergere reușită (id-ul cheltuielii și luna; fără sumă, magazin sau notă);
    WARNING la eșec cu `statusCode`; FINE la schimbarea lunii.
  - Docs (Commit 1): `ARCHITECTURE.md` / `AGENTS.md` (core/format, features/expenses și lookups — data +
    application), `DESCRIPTION.md` neschimbat până la ecrane.

### Faza 3: Navigare și ecrane

- [ ] Task 6: Router și tab-uri (depinde de 5)
  - `mobile/lib/router.dart`: `ShellRoute` → `StatefulShellRoute.indexedStack` cu două ramuri: `/home` și
    `/expenses` (fiecare tab își păstrează starea); rute pe tot ecranul (peste bara de tab-uri, cu
    `parentNavigatorKey` = navigatorul rădăcină): `/expenses/new` și `/expenses/edit` (cheltuiala vine prin
    `extra`; dacă lipsește — ex. după hot restart — redirect la `/expenses`). `resolveRedirect` rămâne
    neschimbat ca logică (rutele noi sunt protejate ca `/home`).
  - `mobile/lib/features/shell/app_shell.dart`: primește `StatefulNavigationShell`; tab-urile Acasă și
    Cheltuieli active (`goBranch`), Venituri și Mai mult rămân „În curând”.
  - `home_screen.dart`: cardul „Adaugă cheltuială” devine activ (deschide `/expenses/new`); „Adaugă venit”
    rămâne „În curând”.
  - Logging: FINE la schimbarea tab-ului; redirect-urile sunt deja logate.

- [ ] Task 7: Ecranul listei (depinde de 6)
  - `mobile/lib/features/expenses/presentation/expenses_screen.dart`:
    - antet cu luna („decembrie 2026”) și butoane ‹ / ›;
    - card cu totalul lunii (`formatAmount`) și numărul (`formatExpenseCount`);
    - lista grupată pe zile (antet „marți, 23 decembrie”), fiecare rând: categorie / subcategorie, magazin,
      persoană, sumă; o iconiță discretă dacă are datorii deschise;
    - tragere în jos pentru reîncărcare (`RefreshIndicator` → `ref.refresh`);
    - stări: încărcare, eroare (mesajul din `ApiException` + „Reîncearcă”), gol („Nicio cheltuială în luna
      aceasta.” + buton „Adaugă cheltuială”);
    - buton flotant „+” → `/expenses/new`; apăsarea pe un rând → `/expenses/edit`.
  - Logging: FINE la afișare (luna, numărul de rânduri), la reîncărcare manuală.

- [ ] Task 8: Formularul de adăugare / editare și ștergerea (depinde de 7)
  - `mobile/lib/features/expenses/presentation/expense_form_screen.dart` (titlu „Adaugă cheltuială” /
    „Editează cheltuiala”):
    - câmpuri, în ordinea web-ului: Data (selector de dată în română, implicit azi), Categorie, Subcategorie
      (dezactivată până se alege categoria; se golește la schimbarea categoriei), Persoană (implicit userul
      curent), Magazin, Notă (opțional), Link (opțional, `https://...`), Sumă (lei; tastatură numerică cu virgulă);
    - liste = elementele active + valoarea curentă la editare (chiar dacă e inactivă), ca pe web;
    - validare locală cu mesajele backend-ului („Acest câmp nu poate fi gol.”, „Linkul trebuie să înceapă cu
      http:// sau https://.”, sumă invalidă); erorile serverului sub câmpuri, iar cele fără câmp vizibil
      (`non_field_errors`, `debts`, rețea) într-o bandă deasupra formularului;
    - butonul „Salvează” cu stare de încărcare; după succes: înapoi la listă + `SnackBar`;
    - în modul editare: iconiță „Șterge” în bara de sus → dialog de confirmare cu textul web-ului
      („Ștergi cheltuiala de X din <dată> (<categorie> / <subcategorie>). Acțiunea nu poate fi anulată.”),
      butoane „Anulează” / „Șterge”;
    - dacă cheltuiala are datorii deschise: notă „Datoriile acestei cheltuieli se gestionează pe site.”
  - Funcțiile de validare și maparea erorilor (câmp vizibil vs. bandă) sunt pure, într-un fișier separat
    (`expense_form_logic.dart`), ca să fie testate.
  - Logging: FINE la deschidere (mod, id), INFO la „Salvează” / „Șterge” confirmat (id), WARNING la eroare.

### Faza 4: Teste, verificare și documentație

- [ ] Task 9: Teste Flutter (depinde de 1–8)
  - `test/money_test.dart` (formatare cu mii și zecimale, sume negative, `parseAmountInput` valid / invalid,
    `toInputAmount`), `test/months_test.dart` (interval lună, februarie în an bisect, shift peste an,
    „decembrie 2026”, antet de zi), `test/expense_test.dart` (`fromJson`, `hasOpenDebts`, `ExpenseInput.toJson`),
    `test/expense_form_logic_test.dart` (validatori, eroare `debts` → bandă, erori pe câmp → sub câmp),
    `test/expenses_providers_test.dart` (fake API: lista pe lună, salvarea invalidează și selectează luna),
    `test/api_client_auth_test.dart` (403 pe `expenses/` → `handleAuthError`; 403 pe `auth/me/` → nu).
  - Verificare: `flutter test`, `flutter analyze`, `dart format --set-exit-if-changed lib test`.

- [ ] Task 10: Verificare manuală pe emulator și documentația finală (depinde de 9)
  - Pe emulator, cu Django local: listă pe luna curentă și pe alte luni, total și număr corecte (comparate cu
    web-ul); adăugare (inclusiv validări), editare, ștergere — schimbările apar și pe web; editarea unei
    cheltuieli cu datorii deschise la o sumă prea mică → bandă de eroare; Django oprit → „Reîncearcă”;
    tab-urile Acasă ↔ Cheltuieli își păstrează starea; cardul „Adaugă cheltuială” de pe Acasă funcționează.
  - Docs (Commit 2): `ARCHITECTURE.md` / `AGENTS.md` (ecranele, rutele noi, shell-ul cu ramuri),
    `DESCRIPTION.md` (cheltuielile pe mobil), `README.md` doar dacă se schimbă pașii de rulare.
