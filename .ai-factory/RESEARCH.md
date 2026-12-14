# Research

Updated: 2026-12-14 13:45
Status: active

## Active Summary (input for /aif-plan)
<!-- aif:active-summary:start -->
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
<!-- aif:active-summary:end -->

## Sessions
<!-- aif:sessions:start -->
### 2026-12-14 12:00 — Aplicația mobilă: tehnologie și distribuire
What changed: Explorare inițială a ideii de aplicație mobilă; alese Flutter, doar Android, distribuire prin APK privat.
Key notes:
- Comparate PWA, Capacitor, React Native + Expo, .NET MAUI, Flutter, Kotlin nativ; criteriu: experiență mobilă reală.
- Blocajul principal pe backend: autentificarea pe sesiune + CSRF; soluție: token auth în paralel.
- Costuri: Play 25 $ o dată; iOS 99 $/an (exclus, toți pe Android); APK manual gratuit.
- Scop: companion vs paritate se decide treptat.
- Research Coherence Gate: trecut după corecturi (inferența despre auth marcată, prețurile marcate ca neverificate, precizat expirarea la inactivitate).
Links (paths): `ourmoney/ourmoney/settings.py`, `frontend/src/api/client.ts`, `ourmoney/users/urls.py`, `.ai-factory/ROADMAP.md`
### 2026-12-14 12:30 — Decizii pentru fundație
What changed: Decise autentificarea doar prin login pe mobil, online-only, token fără expirare (`authtoken`), distribuire exclusiv gratuită (APK prin cablu / fișier).
Key notes:
- Scopul se decide treptat, pe felii; fundația gândită pentru paritate.
- Propunere felii: 0 fundație (singura cu backend nou: token auth) → 1 cheltuieli → 2 venituri → 3 datorii → 4 economii.
- Renunțat la Play Internal testing / Firebase ca rezerve; rămân doar metode gratuite.
- Research Coherence Gate: trecut.
Links (paths): `ourmoney/users/urls.py`, `frontend/src/App.tsx`
### 2026-12-14 13:00 — Stack Flutter și conținutul feliei 0
What changed: Acceptate Riverpod, `go_router`, `dio`, `mobile/` în același repo, tema din web; endpoint-uri de token separate; Acasă minimă ca pe web.
Key notes:
- Descoperit: nu există schimbare de parolă în aplicație, deci revocarea „la schimbarea parolei” presupune o funcție nouă.
- Research Coherence Gate: trecut.
Links (paths): `frontend/src/pages/HomePage.tsx`, `ourmoney/users/views.py`, `ourmoney/users/services.py`
### 2026-12-14 13:15 — Felia 0 închisă
What changed: Revocarea token-ului mutată la final (schimbare de parolă pe web); acțiunile rapide de pe Acasă afișate dezactivate cu „În curând”.
Key notes:
- Felia 0 complet definită; gata pentru `/aif-plan`.
- Research Coherence Gate: trecut.
Links (paths): `.ai-factory/RESEARCH.md`
### 2026-12-14 13:30 — Corecturi: UI mobil propriu, APK doar la final
What changed: UI-ul mobil e diferit de web și fără setări de sistem; dezvoltarea și testarea pe emulator; keystore + APK de release mutate la felia finală.
Key notes:
- Corectează sesiunile anterioare („Acasă ca pe web”, „fiecare felie cu APK”).
- De verificat la implementare: `ALLOWED_HOSTS` cu `10.0.2.2`, HTTP necriptat în debug.
- Research Coherence Gate: trecut.
Links (paths): `ourmoney/ourmoney/settings.py`, `.env.example`
### 2026-12-14 13:45 — Direcția de design mobil
What changed: Alese bara de jos cu tab-uri, culorile și fontul din web, design propus direct în cod și ajustat pe emulator.
Key notes:
- Toate întrebările care blocau felia 0 sunt închise; gata pentru `/aif-plan full`.
- Research Coherence Gate: trecut.
Links (paths): `frontend/src/index.css`
<!-- aif:sessions:end -->
