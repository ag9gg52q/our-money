# Plan de implementare: Aplicația mobilă — felia 3 (Datorii)

Branch: feature/mobile-debts (creat din `feature/mobile-incomes`; fără PR per felie — un singur PR spre `main` la
finalul tuturor feliilor mobile)
Created: 2026-12-28

## Original Request
felia 3: Datorii pe mobil

## Settings
- Testing: yes (unitare + widget)
- Logging: verbose
- Docs: yes
- Mod de lucru: Claude implementează task-urile direct în fișiere, le verifică (analyze, format, teste) și apoi
  explică implementarea în detaliu (în română). Commit / push doar la cererea utilizatorului.
- Scopul feliei (ales de utilizator): lista datoriilor deschise (cu numărul lor), întoarcerea, anularea și datoriile
  în formularul cheltuielii (adăugare / editare). Lista se deschide **din tab-ul Cheltuieli** (buton „Datorii
  deschise (N)”), ca pe web. **În afara scopului:** schimbări de backend, istoricul datoriilor întoarse / anulate.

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
Authority: `## Research Context` (felia 3 = datorii); alegerile utilizatorului (`## Settings`); `.ai-factory/rules/base.md`
și `AGENTS.md`; API-ul existent (`ourmoney/expenses/`, neschimbat) și web-ul (`frontend/src/expenses/`) pentru
comportament și texte. Nicio contradicție între surse.

Constatări din cod (API-ul nu se modifică):
- `GET expenses/debts/` → `{debts: [...]}`, doar datoriile **deschise** ale gospodăriei, ordonate `-expense__date,
  created_at`; fiecare: `id, debtor (uuid|null), debtor_name, debtor_label, amount, status, settled_at, expense,
  expense_date, expense_store, expense_amount, payer_name`.
- `GET expenses/` conține deja `open_debts_count` (numărul pentru buton), iar fiecare cheltuială are `debts: [...]`
  (`id, debtor, debtor_name, debtor_label, amount, status ∈ {open, settled, canceled}, settled_at`).
- `POST expenses/debts/<id>/settle/` `{amount, date}` → 204. `amount` ≥ 0.01 și ≤ suma datoriei
  (altfel `{"amount": ["..."]}`); datoria trebuie să fie deschisă (altfel `non_field_errors`). Efecte (pe server,
  atomic): datoria devine `settled` cu suma întoarsă; restul (dacă e parțială) devine o datorie deschisă nouă;
  plătitorul primește un **venit** „Datorie” la data întoarcerii; dacă datornicul e membru, primește și o
  **cheltuială** cu aceeași categorie / magazin / link. Cheltuiala inițială nu se schimbă.
- `POST expenses/debts/<id>/cancel/` → 204; datoria devine `canceled` (fără alte efecte).
- La `POST` / `PATCH expenses/` câmpul `debts` (opțional) e lista **completă** a datoriilor deschise dorite:
  `[{id?, debtor|null, debtor_name, amount}]`. Rândurile cu `id` se actualizează, cele fără se creează, cele
  deschise lipsă se șterg; cele întoarse / anulate nu sunt atinse. Reguli: fie membru, fie nume
  („Alege un membru sau scrie un nume.”), sumă ≥ 0.01, fără persoană dublă, totalul ≤ suma cheltuielii,
  plătitorul nu poate fi datornic. Erorile: listă de obiecte pe rânduri `{"debts": [{}, {"amount": [...]}]}` sau
  listă de texte `{"debts": ["..."]}`.
- `ApiException.fromDio` transformă acum orice listă în texte (`item.toString()`), deci erorile pe rânduri ar deveni
  „{amount: [...]}” — trebuie păstrat corpul brut și citite erorile de datorii separat (ca `getDebtErrors` de pe web).
- Web-ul: în formular, bifa „Alții îmi datorează o parte” + indiciul „Partea lor rămâne în cheltuială până o
  întorc.”; rânduri „Cine datorează” (membrii fără plătitor + „Altcineva”), „Nume” (doar pentru Altcineva),
  „Sumă (lei)”, buton de ștergere, „+ Adaugă persoană”; la editare, rândurile = datoriile deschise; bifa debifată
  trimite `debts: []`. Lista „Datorii deschise”: „<datornic> îi datorează lui <plătitor>”, „<dată> · <magazin> · din
  <suma cheltuielii>”, suma, butoane „Întoarsă” și ✕; gol: „Nimeni nu datorează nimic.”. Întoarcerea: „Suma întoarsă
  (lei)” (implicit toată), „Data întoarcerii” (implicit azi), textul cu efectele. Anularea: „<datornic> nu mai
  datorează X. Cheltuiala lui <plătitor> rămâne neschimbată.”
- Sumele rămân text; comparația „suma întoarsă ≤ datoria” se face în **bani întregi** (`int`), nu cu `double`.

| Combinație suportată | Intrare / validare | Rezultat | Verificare |
|----------------------|--------------------|----------|------------|
| Lista deschisă, cu datorii | — | rândurile + numărul în butonul din Cheltuieli | test widget + manual |
| Lista deschisă, goală | — | „Nimeni nu datorează nimic.” | test widget |
| Întoarcere totală | suma = datoria, data | datoria dispare; venit „Datorie” (și cheltuială pentru membru) în listele lunii | test (stare) + manual (web) |
| Întoarcere parțială | 0 < suma < datoria | rămâne o datorie deschisă cu restul | manual |
| Întoarcere > datoria / 0 / goală | validare locală (bani întregi) + server | mesaj sub câmp, nimic trimis / 400 | test (logică) |
| Datornic din afara gospodăriei | — | doar venitul pentru plătitor | manual |
| Anulare | confirmare | datoria dispare, fără venit / cheltuială | test widget + manual |
| Cheltuială nouă cu datorii | rânduri valide (membru / nume, sumă) | 201; datoriile apar în listă | test + manual |
| Editare: rânduri existente + nou + șters | `id` păstrat pentru existente | update / create / delete pe server | test (`toJson`) + manual |
| Bifa debifată la editare | — | `debts: []` → datoriile deschise se șterg (ca pe web) | test (`toJson`) |
| Erori pe rânduri / pe listă de la server | `debts: [{...}]` / `debts: ["..."]` | sub rândul respectiv / sub secțiune | test (parsare) |
| Plătitorul schimbat într-un datornic | — | eroarea serverului pe listă | manual |

## Commit Plan
- **Commit 1** (după task-urile 1–3): `feat(mobile): debts data, API errors and state`
- **Commit 2** (după task-urile 4–8): `feat(mobile): open debts, settle, cancel and debts in expense form`

Fiecare commit actualizează documentația de context. Înainte de fiecare commit (din `mobile/`):
`dart format lib test`, `flutter analyze`, `flutter test`.

## Tasks

### Faza 1: Date, erori și stare

- [x] Task 1: Modelele datoriilor și erorile pe rânduri
  - `features/expenses/data/expense.dart`: `ExpenseDebt` (id, debtor?, debtorName, debtorLabel, amount text, status,
    `isOpen`); `Expense.debts` (lista), `hasOpenDebts` devine getter; `ExpenseList.openDebtsCount`
    (`open_debts_count`); `DebtInput` (id?, debtor?, debtorName, amount) cu `toJson()`; `ExpenseInput.debts`
    (`List<DebtInput>?`; când nu e null, se trimite în `toJson()`).
  - `features/debts/data/open_debt.dart`: `OpenDebt` (id, debtor?, debtorLabel, amount, expenseId, expenseDate,
    expenseStore, expenseAmount, payerName) cu `fromJson`.
  - `core/api/api_exception.dart`: păstrează corpul răspunsului (`data`); în `fieldErrors` intră doar listele de
    texte (obiectele din liste sunt ignorate), iar mesajul general nu mai poate deveni „{amount: [...]}”
    (fallback „Verifică datele introduse.”).
  - `features/expenses/presentation/debt_errors.dart`: `DebtErrors parseDebtErrors(ApiException?)` →
    `{String? list, Map<int, Map<String, String>> rows}` (ca `getDebtErrors` de pe web).
  - `core/format/money.dart`: `amountToCents(String apiAmount)` → `int` (pentru comparații, fără `double`).
  - Logging: n/a (modele și funcții pure).

- [x] Task 2: API-ul și starea datoriilor (depinde de 1)
  - `features/debts/data/debts_api.dart`: `DebtsApi(Dio)` — `fetchOpen()` (`GET expenses/debts/`),
    `settle(id, {amount, date})` (`POST expenses/debts/<id>/settle/`), `cancel(id)`; prin `sendRequest`.
  - `features/debts/application/debts_providers.dart`: `openDebtsProvider` (`FutureProvider.autoDispose`, fără retry);
    `DebtActions.settle(debt, amount, date)` / `cancel(debt)` → invalidează `openDebtsProvider`,
    `monthExpensesProvider` și `monthIncomesProvider` (întoarcerea creează venit / cheltuială; numărul din
    buton se schimbă). Luna comună **nu** se schimbă.
  - Logging: FINE la apeluri (id); INFO la întoarcere (id, data) / anulare reușită (fără nume sau sumă); WARNING la
    eșec cu `statusCode`.

- [x] Task 3: Piese comune pentru confirmări (depinde de 2)
  - `core/widgets/form_parts.dart`: `confirmAction(context, title, message, confirmLabel, cancelLabel,
    destructive)`; `confirmDelete` devine un caz particular (comportament neschimbat).
  - Docs (Commit 1): `ARCHITECTURE.md` / `AGENTS.md` (features/debts, `ExpenseDebt`, `ApiException.data`,
    `parseDebtErrors`).

### Faza 2: Ecrane

- [x] Task 4: Ruta și butonul din Cheltuieli (depinde de 3)
  - `routes.dart` / `router.dart`: `/debts` (peste tab-uri, cu `push`).
  - `expenses_screen.dart`: sub antetul lunii, butonul „Datorii deschise” cu numărul (`openDebtsCount` din lista
    lunii; insignă doar când > 0) → `/debts`.
  - Logging: FINE la deschiderea listei.

- [x] Task 5: Ecranul „Datorii deschise”, întoarcerea și anularea (depinde de 4)
  - `features/debts/presentation/open_debts_screen.dart`: rânduri „<datornic> îi datorează lui <plătitor>”,
    „<dată> · <magazin> · din <suma cheltuielii>”, suma, butoanele „Întoarsă” și ✕ (tooltip „Anulează datoria”);
    tragere pentru reîncărcare; stări încărcare / eroare / gol („Nimeni nu datorează nimic.”).
  - `settle_debt_sheet.dart` (foaie de jos, `showModalBottomSheet`): textul efectelor (cu / fără cheltuială pentru
    datornic, după `debtor != null`), „Suma întoarsă (lei)” (implicit toată datoria), „Data întoarcerii” (implicit
    azi), „Renunță” / „Confirmă”; validare locală (sumă validă, ≤ datoria în bani întregi); erorile serverului
    (sub câmp / bandă); după succes: închidere + `SnackBar` „Datoria a fost marcată ca întoarsă.”.
  - Anularea: `confirmAction` cu textul web-ului, butoane „Renunță” / „Anulează datoria”; `SnackBar`
    „Datoria a fost anulată.”.
  - Logging: FINE la afișare (numărul), INFO la confirmări (id), WARNING la eroare.

- [x] Task 6: Datoriile în formularul cheltuielii (depinde de 3)
  - `features/expenses/presentation/debt_rows.dart`: `DebtRowState` (cheie unică, id?, debtor, controlere pentru
    nume / sumă; `dispose`), widget-ul `DebtRowsSection` (bifa „Alții îmi datorează o parte” + indiciul, rândurile
    „Cine datorează” / „Nume” / „Sumă (lei)” / ✕, „+ Adaugă persoană”, eroarea pe listă).
  - `expense_form_screen.dart`: rândurile pornesc din datoriile **deschise** ale cheltuielii; bifa pornește bifată
    dacă există; bifarea adaugă un rând gol; opțiunile = membrii fără plătitorul ales + „Altcineva”; validare locală
    (persoană aleasă, nume pentru Altcineva, sumă validă); la salvare `debts` = rândurile (sau `[]` dacă bifa e
    debifată); erorile serverului pe rânduri (din `parseDebtErrors`) și pe listă; nota „se gestionează pe site”
    dispare. `debts` intră în `expenseFormFields`, ca eroarea de listă să nu apară de două ori.
  - Logging: FINE la adăugarea / ștergerea unui rând și la bifă; INFO la salvare (existent).

### Faza 3: Teste, verificare și documentație

- [x] Task 7: Teste Flutter (depinde de 1–6)
  - `expense_test.dart` (+ `debts`, `openDebtsCount`, `ExpenseInput.toJson` cu / fără `debts`), `open_debt_test.dart`,
    `api_exception_test.dart` (+ erori pe rânduri ignorate în `fieldErrors`, mesaj fără „{”), `debt_errors_test.dart`,
    `money_test.dart` (+ `amountToCents`), `debts_providers_test.dart` (API fals: întoarcerea / anularea
    invalidează listele, luna rămâne), `open_debts_screen_test.dart` (widget: rânduri, gol, foaia de întoarcere cu
    validarea „> datoria”, dialogul de anulare), `expenses_screens_test.dart` (+ butonul cu numărul, secțiunea de
    datorii la editare, validarea rândurilor), `redirect_test.dart` (+ `/debts`).
  - Verificare: `flutter test`, `flutter analyze`, `dart format --set-exit-if-changed lib test`.

- [x] Task 8: Verificare manuală pe emulator și documentația finală (depinde de 7)
  - Pe emulator, cu Django local: butonul cu numărul corect; lista ca pe web; întoarcere totală și parțială (venitul
    „Datorie” apare în Venituri, cheltuiala datornicului membru în Cheltuieli, restul rămâne deschis); anulare;
    cheltuială nouă cu datorii (membru + „Altcineva”); editare (modific, adaug, șterg un rând; debifez); erorile
    (totalul datoriilor > suma, plătitorul ca datornic); verificat totul și pe web.
  - Docs (Commit 2): `ARCHITECTURE.md` / `AGENTS.md` (ecranele, ruta `/debts`), `DESCRIPTION.md` (datoriile pe mobil).
