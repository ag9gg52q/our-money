# Plan de implementare: Contul — schimbarea parolei, ieșirea din gospodărie și tab-ul „Mai mult”

Branch: feature/mobile-account (creat din `feature/mobile-savings`; fără PR separat — intră în PR-ul unic spre `main`
de la finalul aplicației mobile)
Created: 2026-12-30

## Original Request
schimbarea parolei (web + mobil, cu revocarea token-ului mobil), ieșirea din gospodărie (backend + web + mobil) și tab-ul „Mai mult” pe mobil (cont, schimbarea parolei, ieșirea din gospodărie, delogare)

## Settings
- Testing: yes (pytest pentru backend, teste Flutter unitare + widget; web: lint + tsc)
- Logging: verbose
- Docs: yes
- Mod de lucru: Claude implementează task-urile direct în fișiere, le verifică și apoi explică implementarea în detaliu
  (în română). Commit / push doar la cererea utilizatorului.
- Decizii (utilizatorul, la planificare):
  - Ieșirea din gospodărie: userul simplu iese oricând; adminul doar dacă mai rămâne un admin; ultimul membru nu
    poate ieși. Datele introduse de cel care pleacă rămân în gospodărie.
  - Schimbarea parolei din aplicația mobilă: telefonul rămâne logat (serverul emite un token nou); orice alt
    dispozitiv cu token-ul vechi e delogat.
  - Pe web: pagină „Contul meu” (`/account`), deschisă din numele / avatarul din bara de sus, pentru orice membru,
    cu datele contului și schimbarea parolei. **Ieșirea din gospodărie pe web e în Setări sistem → Gospodărie**
    (decizie la implementare; Setările sunt doar pentru admin, deci userul simplu iese din aplicația mobilă).

## Roadmap Linkage
Milestone: "none"
Rationale: "Skipped by user" — ROADMAP.md nu are un milestone pentru aplicația mobilă / cont.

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
Authority: cererea utilizatorului + deciziile de mai sus (`## Settings`); `## Research Context` (revocarea token-ului
la schimbarea parolei, task de final); `.ai-factory/rules/base.md` și `AGENTS.md`. Research-ul cerea schimbarea
parolei „pe web”; utilizatorul o extinde acum și pe mobil — o rafinare, nu un conflict. Ieșirea din gospodărie e
o funcție nouă (nu era în research).

Constatări din cod:
- `users/services.py` are `issue_token()` / `revoke_token()`; `authtoken` = un token per user. `AUTH_PASSWORD_VALIDATORS`
  are validatori cu mesaje în română (`users/validators.py`), folosiți deja la signup (`validate_password`).
- `DEFAULT_AUTHENTICATION_CLASSES` = Session, apoi Token: pe web cererile autentificate cu sesiune cer CSRF (DRF),
  pe mobil cererile cu token nu. Un endpoint nou cu clasele implicite merge pentru ambii clienți.
- Django invalidează celelalte sesiuni la schimbarea parolei (hash-ul sesiunii); `update_session_auth_hash` păstrează
  sesiunea curentă.
- `User.household` e `SET_NULL`, `role` poate fi gol. `Expense.person`, `Income.person`, `SavingsEntry.person` și
  `ExpenseDebt.debtor` sunt `PROTECT` către user — ieșirea nu șterge userul, deci datele lui rămân în gospodărie;
  formularele afișează deja „persoana curentă” chiar dacă nu mai e membră (`with_current`).
- Web: `RequireRole` trimite userul fără rol la `/start` (creare / alăturare); `AuthProvider.refreshUser()` există.
  Mobil: `resolveRedirect` trimite userul fără rol la „Finalizează pe site”; `AuthController` re-verifică `me/`
  prin `ref.invalidate`.

| Combinație | Intrare / validare | Rezultat | Verificare |
|------------|--------------------|----------|------------|
| Parolă schimbată pe web (sesiune) | parola actuală corectă, cea nouă validă | 200; parola nouă; token-ul mobil șters; sesiunea curentă rămâne, celelalte sesiuni web se închid | pytest |
| Parolă schimbată pe mobil (token) | idem | 200 `{token}` nou; telefonul îl salvează și rămâne logat; token-ul vechi nu mai merge | pytest + test Flutter |
| Parola actuală greșită | — | 400 `{current_password: ["Parola actuală este greșită."]}`, nimic schimbat | pytest |
| Parola nouă slabă / egală cu numele | validatorii existenți | 400 `{new_password: [...]}` | pytest |
| Fără autentificare | — | 403 (ca restul API-ului) | pytest |
| Userul simplu iese | membru | 204; `household = null`, `role = ''`; datele rămân | pytest |
| Adminul iese, mai e alt admin | — | 204 | pytest |
| Adminul unic iese, mai sunt membri | — | 400 „Promovează alt membru la administrator înainte să ieși.” | pytest |
| Ultimul membru iese | — | 400 „Ești singurul membru al gospodăriei, deci nu poți ieși.” | pytest |
| Fără gospodărie | — | 403 (`IsHouseholdMember`) | pytest |
| După ieșire pe web | — | `refreshUser` → `/start` | manual |
| După ieșire pe mobil | — | `me/` re-verificat → „Finalizează pe site” | test Flutter + manual |

## Commit Plan
- **Commit 1** (după task-urile 1–2): `feat(auth): password change and leaving the household`
- **Commit 2** (după task-ul 3): `feat(web): account page with password change and leaving the household`
- **Commit 3** (după task-urile 4–8): `feat(mobile): "Mai mult" tab with account, password change and leaving the household`

Fiecare commit actualizează documentația de context. Înainte de commit: backend `ruff format ourmoney`,
`ruff check ourmoney`, `pytest`; web `npm run format`, `npm run lint`, `npx tsc -b`; mobil `dart format lib test`,
`flutter analyze`, `flutter test`.

## Tasks

### Faza 1: Backend

- [x] Task 1: Schimbarea parolei
  - `users/serializers.py`: `PasswordChangeSerializer` (`current_password`, `new_password`, ambele cu
    `trim_whitespace=False`); validează parola actuală (`check_password`) și pe cea nouă cu `validate_password(user=…)`.
  - `users/services.py`: `change_password(*, user, new_password)` — `set_password` + `save`, apoi șterge token-ul
    userului (dacă există); atomic.
  - `users/views.py`: `PasswordChangeView` (POST `auth/password/`, clasele implicite de autentificare): după
    schimbare, dacă cererea vine cu token (`request.auth` e `Token`) → emite unul nou și răspunde `200 {token}`;
    altfel `update_session_auth_hash` și `200 {}`.
  - `users/urls.py`: `password/`.
  - Logging: INFO „Parolă schimbată pentru utilizatorul <id>” (+ token revocat / reemis); WARNING la parola actuală
    greșită (fără parole în log).
  - Teste pytest: toate rândurile „Parolă” din tabel (sesiune + CSRF, token, greșită, slabă, neautentificat, token
    vechi respins după schimbare, sesiunea curentă rămâne validă).

- [x] Task 2: Ieșirea din gospodărie
  - `households/services.py`: `leave_household(*, user)` cu regulile din tabel (mesaje în română); setează
    `household = None`, `role = ''`.
  - `households/views.py`: `HouseholdLeaveView` (POST `households/leave/`, `IsHouseholdMember`) → 204.
  - `households/urls.py`: `leave/`.
  - Logging: INFO „Utilizatorul <id> a ieșit din gospodăria <id>”; WARNING la refuz (motivul).
  - Teste pytest: toate rândurile „iese” din tabel + datele rămân în gospodărie.
  - Docs (Commit 1): `ARCHITECTURE.md` / `AGENTS.md` (endpoint-urile noi), `DESCRIPTION.md`.

### Faza 2: Web

- [x] Task 3: Pagina „Contul meu” (depinde de 1–2)
  - `frontend/src/api/`: `changePassword(current, new)` (în `auth.ts`), `leaveHousehold()` (în `households.ts`).
  - `frontend/src/pages/AccountPage.tsx` (+ CSS module) la `/account` (în `Layout`, pentru orice user cu rol):
    datele contului (utilizator, email, gospodăria, rolul), formularul „Schimbă parola” (parola actuală, parola
    nouă, confirmarea — verificată în formular: „Parolele nu coincid.”), erorile serverului sub câmpuri, mesaj de
    succes; secțiunea „Ieși din gospodărie” cu modal de confirmare (text clar: datele rămân în gospodărie), eroarea
    serverului în modal; după succes `refreshUser()` → `/start`.
  - `App.tsx`: ruta `/account`; `Layout.tsx`: numele / avatarul din bara de sus devine link spre `/account`.
  - Logging: fără loguri în consolă (convenția frontend-ului); erorile se afișează utilizatorului.
  - Verificare: `npm run format`, `npm run lint`, `npx tsc -b`; manual în browser.
  - Docs (Commit 2): `ARCHITECTURE.md` / `AGENTS.md` (pagina, ruta), `DESCRIPTION.md`.

### Faza 3: Mobil

- [x] Task 4: Datele și starea contului (depinde de 1–2)
  - `features/auth/data/auth_api.dart`: `changePassword({current, new})` → `String?` (token-ul nou).
  - `features/account/data/account_api.dart`: `leaveHousehold()` (`POST households/leave/`).
  - `AuthController`: `changePassword(...)` (salvează token-ul nou primit; starea rămâne logată);
    `leaveHousehold()` → apelul + `ref.invalidate(authControllerProvider)` (re-verifică `me/` → fără rol →
    router-ul trimite la „Finalizează pe site”).
  - Logging: INFO la parolă schimbată / ieșire (id user, fără parole); WARNING la eșec.

- [x] Task 5: Tab-ul „Mai mult” (depinde de 4)
  - `router.dart`: a patra ramură `/more` în `StatefulShellRoute`; `app_shell.dart`: tab-ul „Mai mult” activ (fără
    „În curând”).
  - `features/account/presentation/more_screen.dart`: cardul contului (nume, utilizator, gospodăria, rolul),
    lista: „Schimbă parola” → `/account/password`, „Ieși din gospodărie” (confirmare + erorile serverului ca
    `SnackBar` / dialog), „Ieși din cont” (logout, cu confirmare).
  - Logging: FINE la afișare / alegeri, INFO la logout.

- [x] Task 6: Ecranul „Schimbă parola” (depinde de 5)
  - `features/account/presentation/change_password_screen.dart` (rută peste tab-uri): parola actuală, parola nouă,
    confirmarea (cu afișare / ascundere), validare locală (obligatorii, „Parolele nu coincid.”), erorile serverului
    sub câmpuri / în bandă, „Salvează” cu încărcare → `SnackBar` „Parola a fost schimbată.” + înapoi.
  - Logging: FINE la deschidere, INFO la succes, WARNING la eroare (fără parole).

### Faza 4: Teste, verificare și documentație

- [x] Task 7: Teste Flutter (depinde de 4–6)
  - `auth_controller_test.dart` (+ `changePassword` salvează token-ul nou; `leaveHousehold` duce la user fără rol),
    `account_screens_test.dart` (widget: cardul contului, cele trei acțiuni, validarea „Parolele nu coincid.”,
    dialogurile de confirmare), `redirect_test.dart` (+ `/more`, `/account/password`).

- [x] Task 8: Verificare manuală și documentația finală (depinde de 7)
  - Web: schimbarea parolei (greșită / slabă / bună; rămâi logat; telefonul cu token-ul vechi e delogat); ieșirea
    (user simplu → `/start`; adminul unic → mesaj; ultimul membru → mesaj).
  - Mobil: tab-ul „Mai mult”; schimbarea parolei (rămâi logat; login-ul pe web cu parola nouă); ieșirea din
    gospodărie → „Finalizează pe site”; „Ieși din cont” → Login.
  - Docs (Commit 3): `ARCHITECTURE.md` / `AGENTS.md` (features/account, tab-ul, rutele), `DESCRIPTION.md`.
