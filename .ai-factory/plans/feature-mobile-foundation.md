# Plan de implementare: Aplicația mobilă — felia 0 (fundația)

Branch: feature/mobile-foundation
Created: 2026-12-14

## Original Request
aplicația mobilă Flutter — felia 0 (fundația): token auth pe backend + proiectul Flutter mobile/ (tema, navigarea cu tab-uri, login, Acasă minimă), rulat pe emulator. Vezi .ai-factory/RESEARCH.md

## Settings
- Testing: yes
- Logging: verbose
- Docs: yes
- Mod de lucru: utilizatorul scrie codul, Claude ghidează pas cu pas și face review (explicații în română)

## Roadmap Linkage
Milestone: "none"
Rationale: "Skipped by user" — milestone-ul aplicației mobile se adaugă separat în ROADMAP.md.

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
Authority: `.ai-factory/RESEARCH.md` (Active Summary) pentru scop și decizii; `.ai-factory/rules/base.md`
și `AGENTS.md` pentru convenții. Nicio sursă nu se contrazice; constatările din cod de mai jos
rafinează deciziile din research.

Constatări din cod care rafinează research-ul:
- Web-ul se bazează pe **403** pentru utilizatorul nelogat (`frontend/src/api/auth.ts` →
  `fetchCurrentUser()`; ~69 de aserțiuni 403 în testele backend). DRF alege codul 401/403 după
  **prima** clasă de autentificare, deci `TokenAuthentication` se pune **după**
  `SessionAuthentication`. Consecință: și clientul mobil primește 403 (nu 401) pentru token
  lipsă/invalid → regula de pe mobil (Task 10) tratează 401 **și** 403 prin re-verificarea `/auth/me/`.
- `.gitignore` din rădăcină conține `lib/` și `build/` (șablon Python): `git check-ignore` confirmă
  că `mobile/lib/main.dart` ar fi ignorat → Task 6.
- `.vercelignore` nu exclude `mobile/` → Vercel ar urca proiectul Flutter la deploy → Task 6.
- Proiectul nu are încă `LOGGING` în `settings.py`, deși `rules/base.md` îl cere → Task 1.
- Flutter SDK și Android SDK nu sunt instalate pe calculator → Task 5.

| Decizie / combinație suportată | Sursă | Verificare |
|--------------------------------|-------|------------|
| Login token: credențiale corecte → 200 `{token, user}`; același token la al doilea login | RESEARCH — Decisions (authtoken, un token per user) | test pytest |
| Login token: credențiale greșite / câmpuri lipsă → 400, mesaj în română, fără token creat | `users/serializers.py` — `LoginSerializer` | test pytest |
| Login token fără CSRF (client cu `enforce_csrf_checks=True`) → 200 | RESEARCH — endpoint-uri separate, fără CSRF | test pytest |
| Logout token cu token valid → 204 și token-ul șters; refolosirea lui → 403 | RESEARCH — logout-ul șterge token-ul | test pytest |
| Logout token fără token / doar cu sesiune → 401 (view-ul are doar `TokenAuthentication`, deci el decide codul) | DRF — prima clasă a view-ului decide 401/403 | test pytest |
| `GET /auth/me/` cu `Authorization: Token …` → 200, același format ca pe web | RESEARCH — API-ul existent folosit neschimbat | test pytest |
| Endpoint de date existent (ex. `GET /api/v1/categories/`) cu token → 200, izolat pe gospodărie | `rules/base.md` — Teste (izolare) | test pytest |
| Fluxul web (`login/`, `logout/`, `me/` cu sesiune, 403 pentru anonim) neschimbat | RESEARCH — Success signals | suita pytest existentă trece |
| Mobil: fără token → Login; token + user fără rol → „Finalizează pe site”; token + user cu rol → Acasă | RESEARCH — Decisions (doar login pe mobil) | test unitar pe funcția de redirect + manual pe emulator |
| Mobil: token respins (401/403 confirmat de `/auth/me/`) → token șters, Login | Constatarea despre 403 de mai sus | test unitar + manual |
| Mobil: server indisponibil la pornire → ecran de eroare cu „Reîncearcă”, token păstrat | RESEARCH — doar online | manual pe emulator (Django oprit) |

## Commit Plan
- **Commit 1** (după task-urile 1–4): `feat(auth): token authentication for mobile clients`
- **Commit 2** (după task-urile 5–7): `chore(mobile): scaffold Flutter app`
- **Commit 3** (după task-urile 8–10): `feat(mobile): API client and auth state`
- **Commit 4** (după task-urile 11–14): `feat(mobile): login, app shell and home screen`

Fiecare commit actualizează în același commit documentația de context pentru ce adaugă
(`AGENTS.md`, `.ai-factory/ARCHITECTURE.md`, `.ai-factory/DESCRIPTION.md`, `README.md` — conform `CLAUDE.md`).
Înainte de commit pe backend: `ruff format ourmoney`, `ruff check ourmoney`, `pytest` (din rădăcină).
Înainte de commit pe mobil: `dart format lib test`, `flutter analyze`, `flutter test` (din `mobile/`).

## Tasks

### Faza 1: Backend — autentificare pe token

- [x] Task 1: Logging centralizat în Django
  - `ourmoney/ourmoney/settings.py`: dicționar `LOGGING` cu handler `console`, nivelul rădăcină și al
    logger-elor aplicațiilor din `env('LOG_LEVEL', default='INFO')`; `django` la `WARNING` ca să nu
    inunde consola.
  - `.env.example`: `LOG_LEVEL=DEBUG` cu un comentariu (în producție, `INFO`).
  - Logging: este fundația pentru celelalte task-uri; nu se loghează date sensibile (regula din `rules/base.md`).
  - Verificare: `python ourmoney/manage.py check`; un `logger.debug` temporar apare în consolă la `LOG_LEVEL=DEBUG`.

- [x] Task 2: Activarea `rest_framework.authtoken` (depinde de 1)
  - `settings.py`: `'rest_framework.authtoken'` în `INSTALLED_APPS` (după `'rest_framework'`);
    `DEFAULT_AUTHENTICATION_CLASSES` = `[SessionAuthentication, TokenAuthentication]` — **ordinea
    contează** (prima clasă decide 403 pentru anonim; web-ul depinde de 403). Comentariu în cod care explică asta.
  - Migrarea vine din DRF (`python ourmoney/manage.py migrate`); nu se rulează `makemigrations`.
    Pe producție o rulează workflow-ul de deploy (`.github/workflows/deploy.yml`).
  - DRF înregistrează propriul `admin.py` pentru Token — nu adăugăm noi niciun `admin.py` (regula proiectului).
  - Logging: niciunul nou (configurare).
  - Verificare: `pytest` — toată suita existentă trece neschimbată.

- [x] Task 3: Endpoint-urile `auth/token/login/` și `auth/token/logout/` (depinde de 2)
  - `ourmoney/users/services.py`: `issue_token(*, user)` → `Token.objects.get_or_create(user=user)`
    întoarce token-ul (un singur token per utilizator; al doilea login primește același token);
    `revoke_token(*, token)` → șterge token-ul.
  - `ourmoney/users/views.py`:
    - `TokenLoginView`: `permission_classes = [AllowAny]`, `authentication_classes = []` (fără sesiune,
      deci fără CSRF); refolosește `LoginSerializer` cu `context={'request': request}`; răspuns
      `200 {'token': key, 'user': UserSerializer(user).data}`. Nu creează sesiune (`login()` nu se apelează).
    - `TokenLogoutView`: `authentication_classes = [TokenAuthentication]`, `IsAuthenticated` implicit;
      `revoke_token(token=request.auth)` → `204`.
  - `ourmoney/users/urls.py`: `token/login/` (`auth-token-login`), `token/logout/` (`auth-token-logout`).
  - Logging (`logger = logging.getLogger(__name__)` în `services.py`): INFO „token emis” / „token revocat”
    cu `user.id`; DEBUG dacă token-ul a fost creat sau refolosit. **Niciodată** cheia token-ului sau parola.
    Login-ul eșuat: WARNING în `TokenLoginView` cu username-ul încercat, fără parolă.

- [x] Task 4: Teste pytest pentru autentificarea pe token (depinde de 3)
  - `ourmoney/users/tests/test_token_auth_api.py`, `pytestmark = pytest.mark.django_db`, URL-uri cu `reverse()`.
  - Câte un test pentru fiecare rând de backend din tabelul „Requirements Reconciliation”: login corect,
    același token la re-login, credențiale greșite (400, fără `Token` creat), câmpuri lipsă, login cu
    `csrf_client`/`APIClient(enforce_csrf_checks=True)` fără header CSRF (200), logout (204 + token șters +
    refolosire → 403), logout fără token (401), `me/` cu token (200, aceleași câmpuri ca pe web), un endpoint de
    date cu token pentru un user dintr-o gospodărie (vede doar datele gospodăriei lui).
  - Fixture nou în `ourmoney/conftest.py` doar dacă e refolosit (ex. `token_client(user)`).
  - Verificare: `ruff format ourmoney`, `ruff check ourmoney`, `pytest`.
  - Docs (Commit 1): `AGENTS.md` și `ARCHITECTURE.md` (rutele noi, `TokenAuthentication`, ordinea claselor),
    `DESCRIPTION.md` (autentificare și pe token pentru clientul mobil), `README.md` (`LOG_LEVEL`).

### Faza 2: Mediul de dezvoltare și scheletul Flutter

- [x] Task 5: Pregătirea mediului (pas manual, ghidat)
  - Instalare Flutter SDK (stable), Android Studio (Android SDK, cmdline-tools, emulator), acceptarea
    licențelor (`flutter doctor --android-licenses`), virtualizare activă (BIOS + Windows Hypervisor Platform).
  - Crearea unui emulator (AVD) cu o imagine Android recentă; `flutter doctor` fără erori pe Android.
  - `.env` local: `ALLOWED_HOSTS=localhost,127.0.0.1,10.0.2.2` (emulatorul vede calculatorul la `10.0.2.2`);
    `.env.example` actualizat la fel, cu comentariu; Django pornit cu `runserver 0.0.0.0:8000` dacă
    `127.0.0.1:8000` nu e accesibil din emulator (de verificat la acest pas).
  - Logging: n/a. Verificare: din browserul emulatorului, `http://10.0.2.2:8000/api/v1/health/` răspunde.

- [x] Task 6: Igiena repo-ului pentru `mobile/` (înainte de `flutter create`)
  - `.gitignore` din rădăcină: după regulile Python `build/` și `lib/`, adaugă `!mobile/lib/` (cu comentariu);
    `build/` rămâne ignorat (Flutter își ignoră oricum `/build/` în `mobile/.gitignore`).
  - `.vercelignore`: adaugă `mobile/` (Vercel publică doar `frontend/` și `ourmoney/`).
  - Verificare: `git check-ignore -v mobile/lib/main.dart` nu mai întoarce nimic (după Task 7);
    `mobile/build/` rămâne ignorat.

- [x] Task 7: Crearea proiectului Flutter (depinde de 5, 6)
  - Din rădăcină: `flutter create --org com.ourmoney --project-name our_money --platforms android mobile`
    → Application ID `com.ourmoney.our_money` (de neschimbat după prima instalare; se poate ajusta acum).
  - Șterge exemplul cu contorul din `lib/main.dart` și `test/widget_test.dart`.
  - Dependențe (`flutter pub add`): `flutter_riverpod`, `go_router`, `dio`, `flutter_secure_storage`,
    `logging`, `intl`; `flutter_localizations` din SDK (limba `ro`). Verifică în documentația
    `flutter_secure_storage` versiunea minimă de Android cerută și setează `minSdk` în
    `android/app/build.gradle.kts` dacă e nevoie.
  - `android/app/src/debug/AndroidManifest.xml`: `android:usesCleartextTraffic="true"` **doar în debug**
    (HTTP către Django local); release rămâne doar HTTPS.
  - Fontul Manrope (variabil, licență OFL) în `mobile/assets/fonts/` + `OFL.txt`, declarat în `pubspec.yaml`.
  - Numele afișat al aplicației: „Our Money” (`android:label`).
  - Logging: n/a. Verificare: `flutter run` pe emulator pornește o aplicație goală; `flutter analyze` curat.
  - Docs (Commit 2): `AGENTS.md`, `ARCHITECTURE.md` (folderul `mobile/`, stack-ul Flutter),
    `DESCRIPTION.md` (tech stack), `README.md` (cerințe: Flutter + Android Studio; pornirea emulatorului;
    `ALLOWED_HOSTS` cu `10.0.2.2`); regula „înainte de commit pe mobil” în `AGENTS.md`.

### Faza 3: Mobil — nucleul (config, API, starea de autentificare)

- [x] Task 8: Configurare, logging și tema (depinde de 7)
  - `mobile/lib/core/config.dart`: `apiBaseUrl` din `String.fromEnvironment('API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000')`; prefixul `/api/v1/`.
  - `mobile/lib/core/logging.dart`: `setupLogging()` cu pachetul `logging` — `Level.ALL` în debug
    (`kDebugMode`), `Level.INFO` în release; format `[Logger] LEVEL mesaj`; apelat din `main.dart`.
  - `mobile/lib/core/theme.dart`: `ThemeData` Material 3 cu culorile din `frontend/src/index.css`
    (ink `#16191d`, muted `#5a6169`, line `#e2e4e0`, ground `#f4f5f2`, surface `#ffffff`,
    accent `#0e6b5c`, accent-soft `#e3f1ee`, danger `#a8381a`, info `#2b55c7`, warm `#8a5a12`),
    `fontFamily: 'Manrope'`, colțuri de 10 px.
  - `mobile/lib/main.dart` + `mobile/lib/app.dart`: `ProviderScope`, `MaterialApp.router`, localizare `ro`.
  - Logging: INFO la pornire cu `apiBaseUrl` și modul (debug/release).

- [x] Task 9: Stratul API (depinde de 8)
  - `mobile/lib/core/storage/token_storage.dart`: citire / scriere / ștergere token în `flutter_secure_storage`.
  - `mobile/lib/core/api/api_exception.dart`: `ApiException` (status, mesaj general, erori pe câmp) construit
    din formatul DRF: `{"detail": "..."}`, `{"non_field_errors": [...]}`, `{"<câmp>": [...]}`; erorile de
    rețea → mesaj „Nu se poate conecta la server.”
  - `mobile/lib/core/api/api_client.dart`: provider Riverpod cu `Dio` (`baseUrl`, timeouts, JSON);
    interceptor care adaugă `Authorization: Token <cheie>` când există token.
  - `mobile/lib/features/auth/data/user.dart`: `User` (`id`, `username`, `email`, `firstName`, `lastName`,
    `role` nullable, `household` nullable) și `Household` (`id`, `name`, `inviteCode` nullable — doar admin),
    cu `fromJson` scris de mână.
  - `mobile/lib/features/auth/data/auth_api.dart`: `login(username, password)` → `(token, User)`;
    `logout()`; `fetchMe()` → `User`.
  - Logging: DEBUG pentru fiecare cerere (metodă + cale + status + durată), WARNING pentru 4xx, ERROR pentru
    5xx / rețea. **Niciodată** header-ul `Authorization`, token-ul sau parola în loguri.

- [x] Task 10: Starea de autentificare (depinde de 9)
  - `mobile/lib/features/auth/application/auth_controller.dart`: `AsyncNotifier<User?>`:
    - `build()`: fără token → `null`; cu token → `fetchMe()`; 401/403 → șterge token-ul, `null`;
      eroare de rețea → stare de eroare (token-ul se **păstrează**, ca „Reîncearcă” să funcționeze).
    - `login()`: cheamă API-ul, salvează token-ul, setează userul; eroarea se întoarce ecranului.
    - `logout()`: încearcă `auth/token/logout/` (best-effort), apoi șterge mereu token-ul local → `null`.
    - `handleAuthError()`: la 401/403 pe orice cerere viitoare, re-verifică `/auth/me/`; doar dacă și acesta
      dă 401/403 → logout local (altfel e o eroare de permisiune, nu de autentificare).
  - Logging: INFO login reușit (user id) / logout / sesiune expirată; WARNING login eșuat; DEBUG tranzițiile de stare.
  - Docs (Commit 3): `ARCHITECTURE.md` și `AGENTS.md` (structura `mobile/lib/`).

### Faza 4: Mobil — ecrane și navigare

- [ ] Task 11: Router și shell-ul cu tab-uri (depinde de 10)
  - `mobile/lib/router.dart`: `go_router` cu rutele `/splash`, `/login`, `/finish-on-web`, `/home`
    (în `StatefulShellRoute`/`ShellRoute`); `refreshListenable` legat de `authControllerProvider`.
  - Funcție pură `resolveRedirect(AsyncValue<User?> auth, String location)` (testabilă):
    loading/eroare → `/splash`; `null` → `/login`; user fără rol → `/finish-on-web`; user cu rol pe
    `/login` / `/finish-on-web` / `/splash` → `/home`.
  - `mobile/lib/features/shell/app_shell.dart`: `NavigationBar` jos cu Acasă (activ), Cheltuieli,
    Venituri, Mai mult — ultimele trei `enabled: false` și marcate „În curând”.
  - Logging: DEBUG pentru fiecare redirect (de unde → unde, motiv).

- [ ] Task 12: Ecranele (depinde de 11)
  - `features/auth/presentation/splash_screen.dart`: loader; la eroare de rețea, mesajul + buton „Reîncearcă”
    (`ref.invalidate(authControllerProvider)`).
  - `features/auth/presentation/login_screen.dart`: câmpuri „Nume de utilizator” și „Parolă” (cu afișare /
    ascundere), buton „Intră” cu stare de încărcare, erorile din `ApiException` sub câmpuri / deasupra
    formularului, tastatura „Next/Done”.
  - `features/auth/presentation/finish_on_web_screen.dart`: mesaj „Contul tău nu face încă parte dintr-o
    gospodărie. Creează una sau alătură-te pe site, apoi revino.” + buton „Reîncearcă” (re-verifică `me`) +
    „Ieși”.
  - `features/home/presentation/home_screen.dart`: data (`EEEE, d MMMM`, `ro`), „Bună ziua, {username}”,
    textul introductiv diferit pentru admin / user (ca pe web), numele gospodăriei, carduri „Adaugă
    cheltuială” / „Adaugă venit” dezactivate cu „În curând”, buton „Ieși”. Fără „Setări sistem” (doar pe web).
  - Logging: INFO la apăsarea „Ieși”; DEBUG la afișarea ecranelor.

### Faza 5: Teste, verificare și documentație

- [ ] Task 13: Teste unitare Flutter (depinde de 9–12)
  - `mobile/test/`: `user_test.dart` (role `null`, household `null`, `invite_code` doar la admin),
    `api_exception_test.dart` (`detail`, `non_field_errors`, erori pe câmp, eroare de rețea),
    `redirect_test.dart` (toate rândurile de mobil din tabelul „Requirements Reconciliation”),
    `home_format_test.dart` (data în română, textul admin / user).
  - Verificare: `flutter test`, `flutter analyze`, `dart format --set-exit-if-changed lib test`.

- [ ] Task 14: Verificare manuală pe emulator și documentația finală (depinde de 13)
  - Pe emulator, cu Django local: login greșit (mesaj), login corect → Acasă; user fără gospodărie →
    „Finalizează pe site”; „Ieși” → Login și token-ul șters pe server (`auth/token/logout/`); repornirea
    aplicației păstrează login-ul; Django oprit la pornire → „Reîncearcă”; tab-urile „În curând” nu navighează.
  - Web-ul neschimbat: login / logout din browser funcționează ca înainte.
  - Docs (Commit 4): `README.md` (rularea aplicației: `flutter run`, `--dart-define=API_BASE_URL=...`
    pentru producție), `ARCHITECTURE.md` / `AGENTS.md` (ecranele și rutele mobile), `DESCRIPTION.md`
    (funcționalitatea mobilă din felia 0). `ROADMAP.md` nu se modifică aici (comandă proprie).
