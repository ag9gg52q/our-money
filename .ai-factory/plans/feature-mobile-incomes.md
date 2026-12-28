# Plan de implementare: Aplicația mobilă — felia 2 (Venituri)

Branch: feature/mobile-incomes (creat din `feature/mobile-expenses`; fără PR per felie — un singur PR spre
`main` la finalul tuturor feliilor mobile)
Created: 2026-12-28

## Original Request
felia 2: Venituri pe mobil

## Settings
- Testing: yes (unitare + widget, ca în felia 1)
- Logging: verbose
- Docs: yes
- Mod de lucru: Claude implementează task-urile direct în fișiere, le verifică (analyze, format, teste) și apoi
  explică implementarea în detaliu (în română). Commit / push doar la cererea utilizatorului.
- Scopul feliei (ales de utilizator): listă + total pe lună, adăugare, editare + ștergere.
  **Luna aleasă e comună** pentru Cheltuieli și Venituri (aceeași lună în ambele tab-uri).
  **În afara scopului:** filtrul pe persoană, economiile (felia 4), template-urile, orice schimbare de backend.

## Roadmap Linkage
Milestone: "none"
Rationale: "Skipped by user" — ROADMAP.md nu are încă un milestone pentru aplicația mobilă.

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
Authority: `## Research Context` pentru scop și decizii; alegerile utilizatorului de la planificare (`## Settings`);
`.ai-factory/rules/base.md` și `AGENTS.md` pentru convenții; API-ul existent (`ourmoney/incomes/`,
`ourmoney/income_sources/`, neschimbat) pentru contract. Nicio contradicție între surse.

Constatări din cod (API-ul nu se modifică):
- `GET incomes/?date_from&date_to` → `{incomes: [...], total: "123.45"}`; ordinea `-date, -created_at`. Nu există
  `GET incomes/<id>/` — editarea pornește de la obiectul din listă (ca la cheltuieli).
- `POST incomes/`, `PATCH incomes/<id>/` (parțial), `DELETE incomes/<id>/` → 204. Obligatorii: `date`, `amount`
  (≥ 0.01), `person`, `income_source`; opțional `note`. Sursa trebuie să fie activă, **cu excepția valorii curente**
  a venitului editat; persoana = membru al gospodăriei (sau persoana curentă). Orice membru poate modifica orice venit.
- `GET income-sources/` → `[{id, name, is_active}]`. Sursa „Datorie” e creată automat de backend la întoarcerea unei
  datorii; veniturile ei apar în listă ca oricare altele și se pot edita / șterge (ca pe web).
- Web-ul (`frontend/src/incomes/IncomeModal.tsx`, `DeleteIncomeModal.tsx`): câmpurile în ordinea Data, Sursă de venit,
  Persoană, Notă (opțional), Sumă (lei); implicit data = azi, persoana = userul curent; textul de ștergere
  „Ștergi venitul de X din <dată> (<sursă>). Acțiunea nu poate fi anulată.”
- Sumele rămân text (fără `double`), ca în felia 1 (`core/format/money.dart`).
- Luna comună: `selectedExpensesMonthProvider` din felia 1 devine `selectedMonthProvider` în `core/`; după salvarea
  unui venit / unei cheltuieli, luna comună sare pe luna elementului salvat (afectează ambele tab-uri — intenționat).

| Combinație suportată | Intrare / validare | Rezultat | Verificare |
|----------------------|--------------------|----------|------------|
| Listă pe lună | `date_from` / `date_to` = limitele lunii comune | veniturile lunii, totalul și numărul („1 venit”, „5 venituri”, „20 de venituri”) | test + manual |
| Schimbarea lunii în Venituri | ‹ / › | și Cheltuieli arată aceeași lună | test (provider comun) + manual |
| Adăugare | dată, sursă, persoană, sumă obligatorii; sumă validă > 0 | 201; lista se reîncarcă pe luna venitului; „Venitul a fost adăugat.” | test (validatori) + manual |
| Editare | aceleași validări; sursa inactivă curentă rămâne selectabilă | 200; lista reîncărcată | test widget + manual |
| Ștergere | confirmare cu suma, data, sursa | 204; „Venitul a fost șters.” | test widget + manual |
| Eroare de server fără câmp pe ecran / rețea | — | bandă de eroare deasupra formularului | test (logică) |
| Token respins (401 / 403) pe `incomes/` | — | re-verificarea sesiunii (deja din felia 1, interceptor) | acoperit de testul existent |
| Server indisponibil / lună goală | — | „Reîncearcă” / „Niciun venit în luna aceasta.” | manual |
| Refactorizarea feliei 1 | — | Cheltuielile se comportă identic | testele existente trec neschimbate (în afara redenumirilor) |

## Commit Plan
- **Commit 1** (după task-urile 1–4): `feat(mobile): shared month, reusable widgets and incomes data`
- **Commit 2** (după task-urile 5–9): `feat(mobile): incomes list, add, edit and delete`

Fiecare commit actualizează documentația de context (`AGENTS.md`, `.ai-factory/ARCHITECTURE.md`,
`.ai-factory/DESCRIPTION.md`, `README.md` dacă e cazul). Înainte de fiecare commit (din `mobile/`):
`dart format lib test`, `flutter analyze`, `flutter test`.

## Tasks

### Faza 1: Refactorizare — luna comună și piesele reutilizabile

- [x] Task 1: Luna comună
  - `mobile/lib/core/state/selected_month.dart`: `SelectedMonth` + `selectedMonthProvider` (mutat din
    `features/expenses/application/expenses_providers.dart`, fără schimbare de comportament: `previous`, `next`,
    `select`).
  - Cheltuielile folosesc `selectedMonthProvider` (ecran, `ExpenseActions`, teste).
  - Logging: FINE „Luna aleasă: …” (păstrat).

- [x] Task 2: Widget-uri și validatori comuni (depinde de 1)
  - `mobile/lib/core/widgets/`: `month_header.dart` (antetul cu ‹ luna ›, legat de `selectedMonthProvider`),
    `status_views.dart` (`ErrorView` cu „Reîncearcă”, `EmptyView` cu text + buton), `total_card.dart` (eticheta,
    suma, textul cu numărul), `form_parts.dart` (`ErrorBanner`, `InfoNote`, `DateField`, `ChoiceField` — dropdown cu
    opțiuni `(id, name)`, valoare invalidă → nimic selectat), `capitalize()` pentru titluri.
  - `mobile/lib/core/forms/validators.dart`: `emptyFieldMessage`, `validateRequiredText`, `validateRequiredChoice`,
    `validateAmount`, `validateLink`, `serverFieldError`, `bannerMessage(error, formFields)` (cu setul de câmpuri ca
    parametru). `expense_form_logic.dart` păstrează doar `expenseFormFields` + reexportă ce folosește.
  - Ecranele de cheltuieli folosesc piesele comune; comportamentul și testele lor rămân aceleași.
  - Logging: neschimbat (fiecare ecran își păstrează logger-ul).

### Faza 2: Datele veniturilor

- [x] Task 3: Modele și liste (depinde de 2)
  - `mobile/lib/features/incomes/data/income.dart`: `Income` (id, date, amount text, note, person / personName,
    incomeSource / incomeSourceName) cu `fromJson`; `IncomeList` (incomes, total, count); `IncomeInput` cu `toJson()`.
  - `mobile/lib/features/lookups/`: `IncomeSource` (id, name, isActive) în `lookups.dart`,
    `fetchIncomeSources()` (`GET income-sources/`) în `lookups_api.dart`, `incomeSourcesProvider` (autoDispose,
    fără retry).
  - `core/format/money.dart`: `formatIncomeCount(int)` — „1 venit”, „5 venituri”, „20 de venituri” (aceeași regulă
    pentru „de” ca la cheltuieli; regula extrasă într-un helper comun).
  - Logging: FINE la cererea surselor.

- [x] Task 4: API și stare (depinde de 3)
  - `mobile/lib/features/incomes/data/incomes_api.dart`: `IncomesApi(Dio)` cu `fetchMonth(YearMonth)`, `create`,
    `update` (PATCH), `delete`; prin `sendRequest`; `incomesApiProvider`.
  - `mobile/lib/features/incomes/application/incomes_providers.dart`: `monthIncomesProvider`
    (`FutureProvider.autoDispose.family<IncomeList, YearMonth>`, fără retry); `IncomeActions.save` / `delete` →
    `ref.invalidate(monthIncomesProvider)` + `selectedMonthProvider.select(luna venitului)`.
  - Logging: FINE la apeluri (luna, id); INFO la salvare / ștergere reușită (id + lună, fără sumă / notă);
    WARNING la eșec cu `statusCode`.
  - Docs (Commit 1): `ARCHITECTURE.md` / `AGENTS.md` (core/state, core/widgets, core/forms, features/incomes data +
    application, sursele de venit în lookups).

### Faza 3: Navigare și ecrane

- [x] Task 5: Router, tab și Acasă (depinde de 4)
  - `routes.dart`: `incomes = '/incomes'`, `incomeNew = '/income/new'`, `incomeEdit = '/income/edit'` (venitul prin
    `extra`; lipsă → `/incomes`).
  - `router.dart`: a treia ramură în `StatefulShellRoute.indexedStack` (`/incomes`); rutele formularului peste tab-uri.
  - `app_shell.dart`: tab-ul Venituri activ (index 2); „Mai mult” rămâne „În curând”.
  - `home_screen.dart`: cardul „Adaugă venit” activ → `/income/new`.
  - Logging: FINE la schimbarea tab-ului / deschiderea formularului (existent).

- [x] Task 6: Ecranul listei de venituri (depinde de 5)
  - `mobile/lib/features/incomes/presentation/incomes_screen.dart`: `MonthHeader`, `TotalCard` („Total venituri”,
    `formatIncomeCount`), rânduri grupate pe zile (sursa de venit, persoana, nota pe max. 2 rânduri, suma),
    `RefreshIndicator`, stări încărcare / eroare / gol („Niciun venit în luna aceasta.” + „Adaugă venit”), buton „+”;
    apăsarea pe rând → `/income/edit`.
  - Logging: FINE la afișare (luna, numărul), reîncărcare manuală, deschiderea unui venit.

- [x] Task 7: Formularul de venit și ștergerea (depinde de 6)
  - `mobile/lib/features/incomes/presentation/income_form_screen.dart` („Adaugă venit” / „Editează venitul”): Data
    (implicit azi), Sursă de venit (active + valoarea curentă), Persoană (implicit userul, dacă e membru), Notă
    (opțional), Sumă (lei); validare locală cu mesajele backend-ului; erorile serverului sub câmpuri sau în bandă;
    „Salvează” cu încărcare + `SnackBar` + înapoi; ștergere din bara de sus cu dialogul web-ului.
  - `income_form_logic.dart`: `incomeFormFields` (`date`, `income_source`, `person`, `note`, `amount`).
  - Logging: FINE la deschidere (mod, id), INFO la salvare / ștergere confirmată (id), WARNING la eroare.

### Faza 4: Teste, verificare și documentație

- [x] Task 8: Teste Flutter (depinde de 1–7)
  - Actualizate pentru redenumiri: `expenses_providers_test`, `expenses_screens_test`, `expense_form_logic_test` (sau
    mutat în `validators_test`).
  - Noi: `income_test.dart` (`fromJson`, `toJson`), `incomes_providers_test.dart` (API fals: lista pe lună, salvarea
    selectează luna comună → vizibilă și pentru cheltuieli), `incomes_screens_test.dart` (widget: total + grupare,
    listă goală, validare la salvare, editare + dialog de ștergere, sursa inactivă curentă la editare),
    `money_test.dart` (+ `formatIncomeCount`), `redirect_test.dart` (rutele noi).
  - Verificare: `flutter test`, `flutter analyze`, `dart format --set-exit-if-changed lib test`.

- [x] Task 9: Verificare manuală pe emulator și documentația finală (depinde de 8)
  - Pe emulator, cu Django local: lista de venituri pe luna curentă și pe alte luni (total comparat cu web-ul);
    luna schimbată în Venituri se vede și în Cheltuieli (și invers); adăugare (validări), editare, ștergere — vizibile și
    pe web; cardul „Adaugă venit” de pe Acasă; Django oprit → „Reîncearcă”; cheltuielile funcționează ca înainte.
  - Docs (Commit 2): `ARCHITECTURE.md` / `AGENTS.md` (ecranele, rutele, tab-ul Venituri), `DESCRIPTION.md`
    (veniturile pe mobil).
