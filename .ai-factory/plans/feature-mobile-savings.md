# Plan de implementare: Aplicația mobilă — felia 4 (Economii)

Branch: feature/mobile-savings (creat din `feature/mobile-debts`; fără PR per felie — un singur PR spre `main` la
finalul tuturor feliilor mobile)
Created: 2026-12-28

## Original Request
felia 4: Economii pe mobil

## Settings
- Testing: yes (unitare + widget)
- Logging: verbose
- Docs: yes
- Mod de lucru: Claude implementează task-urile direct în fișiere, le verifică (analyze, format, teste) și apoi
  explică implementarea în detaliu (în română). Commit / push doar la cererea utilizatorului.
- Scopul feliei (ales de utilizator): soldul + lista operațiunilor, adăugare, editare + ștergere. Economiile sunt
  **doar pentru admin** și se deschid **din tab-ul Venituri** (buton „Economii”, vizibil doar adminului), ca pe web.
  **În afara scopului:** obiectivele de economisire, schimbări de backend.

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
Authority: `## Research Context` (felia 4 = economii); alegerile utilizatorului (`## Settings`); `.ai-factory/rules/base.md`
și `AGENTS.md`; API-ul existent (`ourmoney/savings/`, neschimbat) și web-ul (`frontend/src/savings/`) pentru
comportament și texte. Nicio contradicție între surse.

Constatări din cod (API-ul nu se modifică):
- Toate endpoint-urile au `IsHouseholdAdmin`: un user simplu primește 403. Pe mobil butonul și ruta există doar
  pentru admin (un 403 ar porni și re-verificarea sesiunii din interceptor — inutil).
- `GET savings/` → `{savings_entries: [...], balance, deposits, withdrawals}` (toate operațiunile, nu pe lună;
  ordinea `-date, -created_at`; `withdrawals` e negativ, ex. `"-300.00"`). O operațiune: `id, date, amount (cu semn),
  note, person, person_name`.
- `POST savings/`, `PATCH savings/<id>/`, `DELETE savings/<id>/` → 204. Obligatorii: `date`, `amount`, `person`;
  `amount` ≠ 0 („Suma trebuie să fie diferită de zero.”); `> 0` = depunere, `< 0` = retragere. Soldul nu poate deveni
  negativ: la creare / editare `{"amount": ["Soldul economiilor nu poate deveni negativ."]}`, la ștergere
  `{"non_field_errors": [...]}`. Persoana = membru (sau persoana curentă).
- Web-ul (`SavingsModal`, `SavingsEntryModal`, `DeleteSavingsEntryModal`): „Sold economii”, „Depuneri X · Retrageri Y”
  (retragerile fără semn), „Operațiuni”, „Adaugă operațiune”, „Nu există încă nicio operațiune.”; rând: tip
  (Depunere / Retragere), dată, persoană, sumă (verde / roșu), notă; formular „Operațiune nouă” / „Editează
  operațiunea” cu Tip (Depunere / Retragere), Sumă (lei, fără semn), Data, Persoană, Notă (opțional) — semnul vine din
  tip; ștergere: „Ștergi depunerea / retragerea de X din <dată>. Acțiunea nu poate fi anulată.”
- Sumele rămân text; semnul se adaugă / scoate pe șir (fără `double`).

| Combinație suportată | Intrare / validare | Rezultat | Verificare |
|----------------------|--------------------|----------|------------|
| Admin deschide Economii | — | sold, depuneri / retrageri, lista | test widget + manual |
| User simplu | — | butonul „Economii” lipsește; `/savings` → redirect la `/incomes` | test widget + test router |
| Depunere nouă | sumă validă > 0, dată, persoană | 201, sold crescut; `amount` pozitiv trimis | test (toJson) + manual |
| Retragere nouă ≤ sold | idem, tip Retragere | 201; `amount` trimis cu „-” | test (toJson) + manual |
| Retragere > sold | — | eroarea serverului sub sumă | manual |
| Editare (schimbă tipul) | semnul urmează tipul | 200 | test widget (tipul pornește din semn) + manual |
| Ștergere care ar face soldul negativ | — | bandă de eroare (`non_field_errors`) | manual |
| Listă goală | — | „Nu există încă nicio operațiune.” | test widget |

## Commit Plan
- **Commit 1** (după task-urile 1–2): `feat(mobile): savings data and state`
- **Commit 2** (după task-urile 3–7): `feat(mobile): savings screen, add, edit and delete`

Fiecare commit actualizează documentația de context. Înainte de fiecare commit (din `mobile/`):
`dart format lib test`, `flutter analyze`, `flutter test`.

## Tasks

### Faza 1: Date și stare

- [x] Task 1: Modelele economiilor
  - `features/savings/data/savings_entry.dart`: `SavingsEntry` (id, date, amount cu semn, note, person, personName;
    `isWithdrawal`, `absoluteAmount`) cu `fromJson`; `SavingsOverview` (entries, balance, deposits, withdrawals);
    `SavingsKind` (`deposit` / `withdrawal`) + `signedAmount(kind, apiAmount)` (retragerea primește „-”);
    `SavingsEntryInput` (date, kind, amount fără semn, person, note) cu `toJson()` (semnul din tip).
  - Logging: n/a.

- [x] Task 2: API și stare (depinde de 1)
  - `features/savings/data/savings_api.dart`: `SavingsApi(Dio)` — `fetch()`, `create`, `update` (PATCH), `delete`; prin
    `sendRequest`.
  - `features/savings/application/savings_providers.dart`: `savingsProvider` (`FutureProvider.autoDispose`, fără retry);
    `SavingsActions.save` / `delete` → `ref.invalidate(savingsProvider)` (economiile nu afectează cheltuielile /
    veniturile; luna comună nu se schimbă).
  - Logging: FINE la apeluri; INFO la salvare / ștergere reușită (id, tipul; fără sumă / notă); WARNING la eșec.
  - Docs (Commit 1): `ARCHITECTURE.md` / `AGENTS.md` (features/savings data + application).

### Faza 2: Navigare și ecrane

- [ ] Task 3: Rutele și butonul din Venituri (depinde de 2)
  - `routes.dart` / `router.dart`: `/savings`, `/saving/new`, `/saving/edit` (operațiunea prin `extra`; lipsă →
    `/savings`), peste tab-uri; pe toate, un `redirect` la nivel de rută: user fără rol de admin → `/incomes`
    (funcție pură `savingsRedirect(User?, location)`, testabilă).
  - `incomes_screen.dart`: sub antetul lunii, butonul „Economii” doar pentru admin (`user.isAdmin`).
  - Logging: FINE la deschidere și la redirect-ul unui non-admin.

- [ ] Task 4: Ecranul Economii (depinde de 3)
  - `features/savings/presentation/savings_screen.dart` („Economii”): cardul „Sold economii” (soldul, „Depuneri X ·
    Retrageri Y” cu retragerile fără semn), titlul „Operațiuni”, rânduri (tip, dată · persoană, nota pe max. 2
    rânduri, suma cu „+” verde / „−” roșu), apăsare → editare; buton „+” „Adaugă operațiune”; tragere pentru
    reîncărcare; stări încărcare / eroare / gol („Nu există încă nicio operațiune.”).
  - Logging: FINE la afișare (numărul operațiunilor).

- [ ] Task 5: Formularul operațiunii și ștergerea (depinde de 4)
  - `features/savings/presentation/savings_entry_form_screen.dart` („Operațiune nouă” / „Editează operațiunea”):
    Tip (`SegmentedButton` Depunere / Retragere; la editare pornește din semnul sumei), Sumă (lei, fără semn,
    validare ca la cheltuieli), Data (implicit azi), Persoană (implicit userul, dacă e membru; + persoana curentă la
    editare), Notă (opțional); erorile serverului sub câmpuri / în bandă; „Salvează” + `SnackBar`; ștergere cu
    textul web-ului (`confirmDelete`).
  - `savings_form_logic.dart`: `savingsFormFields` (`date`, `amount`, `person`, `note`).
  - Logging: FINE la deschidere (mod, id), INFO la salvare / ștergere (id), WARNING la eroare.

### Faza 3: Teste, verificare și documentație

- [ ] Task 6: Teste Flutter (depinde de 1–5)
  - `savings_entry_test.dart` (`fromJson`, `isWithdrawal` / `absoluteAmount`, `toJson` cu semnul din tip,
    `SavingsOverview`), `savings_providers_test.dart` (API fals: salvarea / ștergerea reîncarcă lista, luna rămâne),
    `savings_screens_test.dart` (widget: sold + rezumat, rânduri verde / roșu, listă goală, formular nou cu validare,
    editarea unei retrageri pornește cu tipul Retragere și suma fără semn, dialogul de ștergere),
    `incomes_screens_test.dart` (+ butonul „Economii” doar pentru admin), `redirect_test.dart` (+ `savingsRedirect`).
  - Verificare: `flutter test`, `flutter analyze`, `dart format --set-exit-if-changed lib test`.

- [ ] Task 7: Verificare manuală pe emulator și documentația finală (depinde de 6)
  - Pe emulator, cu Django local: ca admin — butonul „Economii” în Venituri; soldul și lista ca pe web; depunere;
    retragere; retragere peste sold (eroarea); editare (schimbarea tipului); ștergere (inclusiv una care ar face
    soldul negativ); ca user simplu (`test`, după alăturarea la gospodărie) — butonul lipsește.
  - Docs (Commit 2): `ARCHITECTURE.md` / `AGENTS.md` (ecranele, rutele), `DESCRIPTION.md` (economiile pe mobil).
