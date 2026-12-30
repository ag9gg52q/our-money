# AGENTS.md

> Hartă structurală a proiectului pentru agenți AI și dezvoltatori noi. Actualizează acest fișier când structura proiectului se schimbă semnificativ.

## Prezentare generală

Aplicație web de finanțe personale care înlocuiește un fișier Excel: cheltuieli, venituri, economii, rapoarte. Detalii în [`.ai-factory/DESCRIPTION.md`](.ai-factory/DESCRIPTION.md).

## Tech Stack

- **Backend:** Python 3.13, Django 6.1 + Django REST Framework, Django ORM
- **Frontend:** React 19 + TypeScript 6, Vite 8, React Router 8
- **Bază de date:** PostgreSQL 18
- **Teste:** pytest + pytest-django (backend)
- **Calitate cod frontend:** ESLint (probleme de cod) + Prettier (formatare)
- **Calitate cod backend:** Ruff (lint + formatare)
- **Mobil:** Flutter (Dart), doar Android — aplicația în `mobile/`
- **Autentificare:** sesiune Django (cookie `sessionid` + CSRF) pentru web și token DRF
  (`Authorization: Token <cheie>`) pentru clientul mobil; model de utilizator propriu `users.User`

## Structura proiectului

```
our-money/
├── ourmoney/                 # Proiectul Django (conține manage.py)
│   ├── manage.py             # CLI Django: runserver, migrate, makemigrations, startapp
│   ├── conftest.py           # Fixture-uri pytest comune (api_client, csrf_client, user)
│   ├── requirements.txt      # Dependențele aplicației (instalate și de Vercel)
│   ├── .python-version       # Versiunea Python pe Vercel (3.13)
│   ├── ourmoney/             # Pachetul de configurare al proiectului
│   │   ├── settings.py       # Setări din variabile de mediu (django-environ), DRF, PostgreSQL, HTTPS
│   │   ├── urls.py           # admin/, api/v1/ → core.urls, api/v1/auth/ → users.urls,
│   │   │                     #   api/v1/households/ → households.urls, api/v1/categories/ → categories.urls,
│   │   │                     #   api/v1/ → subcategories.urls, api/v1/income-sources/ → income_sources.urls,
│   │   │                     #   api/v1/expenses/ → expenses.urls, api/v1/incomes/ → incomes.urls,
│   │   │                     #   api/v1/savings/ → savings.urls, api/v1/entry-templates/ → entry_templates.urls
│   │   ├── asgi.py           # Entry point ASGI
│   │   └── wsgi.py           # Entry point WSGI
│   ├── core/                 # App comun: endpoint-ul de health
│   │   ├── views.py          # health (GET, public)
│   │   ├── urls.py           # health/
│   │   └── tests/            # teste pytest
│   ├── categories/           # Categoriile de cheltuieli ale gospodăriei
│   │   ├── models.py         # Category: nume unic per gospodărie, activă / dezactivată
│   │   ├── selectors.py      # household_categories() — citirea filtrată pe gospodărie
│   │   ├── services.py       # create_category(), update_category()
│   │   ├── serializers.py    # validarea numelui (inclusiv duplicat)
│   │   ├── views.py          # listă + adăugare (GET, POST), editare (PATCH)
│   │   ├── urls.py           # rutele /api/v1/categories/
│   │   └── tests/            # teste pytest: model, API
│   ├── subcategories/        # Subcategoriile fiecărei categorii
│   │   ├── models.py         # Subcategory: nume unic per categorie, activă / dezactivată
│   │   ├── selectors.py      # household_subcategories() — citirea filtrată pe gospodărie
│   │   ├── services.py       # create_subcategory(), update_subcategory()
│   │   ├── serializers.py    # validarea numelui (inclusiv duplicat în categorie)
│   │   ├── views.py          # listă + adăugare pe categorie (GET, POST), editare (PATCH)
│   │   ├── urls.py           # categories/<id>/subcategories/, subcategories/<id>/
│   │   └── tests/            # teste pytest: model, API
│   ├── income_sources/       # Sursele de venit ale gospodăriei
│   │   ├── models.py         # IncomeSource: nume unic per gospodărie, activă / dezactivată
│   │   ├── selectors.py      # household_income_sources() — citirea filtrată pe gospodărie
│   │   ├── services.py       # create_income_source(), update_income_source(), debt_income_source() (sursa „Datorie”)
│   │   ├── serializers.py    # validarea numelui (inclusiv duplicat)
│   │   ├── views.py          # listă + adăugare (GET, POST), editare (PATCH)
│   │   ├── urls.py           # rutele /api/v1/income-sources/
│   │   └── tests/            # teste pytest: model, API
│   ├── expenses/             # Cheltuielile gospodăriei
│   │   ├── models.py         # Expense: dată, persoană, categorie, subcategorie, sumă (Decimal > 0), magazin, notă, link bon (opțional);
│   │   │                     #   ExpenseDebt: cine datorează o parte (membru sau nume din afară), sumă, deschisă / întoarsă / anulată
│   │   ├── selectors.py      # household_expenses() cu filtre și sortare opționale și datorii, expenses_total(),
│   │   │                     #   open_debts_count(), household_open_debts()
│   │   ├── services.py       # create_expense(), update_expense() (cu datoriile, atomic), delete_expense(),
│   │   │                     #   settle_debt() (venit „Datorie” pentru plătitor + cheltuială pentru datornicul membru), cancel_debt()
│   │   ├── serializers.py    # validarea cheltuielii și a datoriilor ei (izolare pe gospodărie) + a filtrelor listei
│   │   ├── views.py          # listă cu filtre, sortare, total și nr. datorii deschise + adăugare (GET, POST), editare + ștergere (PATCH, DELETE);
│   │   │                     #   datorii deschise (GET), întoarcere și anulare (POST)
│   │   ├── urls.py           # rutele /api/v1/expenses/
│   │   └── tests/            # teste pytest: model, API
│   ├── incomes/              # Veniturile gospodăriei
│   │   ├── models.py         # Income: dată, persoană, sursă de venit, sumă (Decimal > 0), notă
│   │   ├── selectors.py      # household_incomes() cu filtre opționale (perioadă, persoană), incomes_total()
│   │   ├── services.py       # create_income(), update_income(), delete_income()
│   │   ├── serializers.py    # validarea venitului (izolare pe gospodărie) + a filtrelor listei
│   │   ├── views.py          # listă cu filtre și total + adăugare (GET, POST), editare + ștergere (PATCH, DELETE)
│   │   ├── urls.py           # rutele /api/v1/incomes/
│   │   └── tests/            # teste pytest: model, API
│   ├── savings/              # Economiile gospodăriei (doar admin)
│   │   ├── models.py         # SavingsEntry: dată, persoană, sumă cu semn (> 0 depunere, < 0 retragere, != 0), notă
│   │   ├── selectors.py      # household_savings_entries(), savings_summary() — sold, depuneri, retrageri
│   │   ├── services.py       # create_/update_/delete_savings_entry() — soldul nu poate deveni negativ
│   │   ├── serializers.py    # validarea mișcării (izolare pe gospodărie, sumă diferită de 0)
│   │   ├── views.py          # listă cu sumar + adăugare (GET, POST), editare + ștergere (PATCH, DELETE)
│   │   ├── urls.py           # rutele /api/v1/savings/
│   │   └── tests/            # teste pytest: model, API
│   ├── entry_templates/      # Template-urile de cheltuieli și venituri
│   │   ├── models.py         # EntryTemplate: tip (cheltuială / venit), nume unic pe tip; restul câmpurilor
│   │   │                     #   opționale (sumă, notă; categorie, subcategorie, magazin / sursă de venit)
│   │   ├── selectors.py      # household_entry_templates() cu filtru opțional pe tip
│   │   ├── services.py       # create_/update_/delete_entry_template()
│   │   ├── serializers.py    # validarea template-ului (izolare pe gospodărie, câmpuri potrivite tipului) + filtrul
│   │   ├── views.py          # listă + adăugare (GET, POST), editare + ștergere (PATCH, DELETE); doar adminul modifică
│   │   ├── urls.py           # rutele /api/v1/entry-templates/
│   │   └── tests/            # teste pytest: model, serializer, API
│   ├── households/           # Gospodării
│   │   ├── models.py         # Household: id UUID, nume, cod de invitație unic
│   │   ├── selectors.py      # household_members() — membrii gospodăriei, ordonați
│   │   ├── serializers.py    # creare, alăturare, gospodăria curentă cu membrii
│   │   ├── services.py       # create_household() — admin; join_household() — user;
│   │   │                     #   make_admin(), update_household(), leave_household() (nu ultimul membru / singurul admin)
│   │   ├── views.py          # creare, alăturare, gospodăria curentă (GET, PATCH), promovare la admin, ieșire
│   │   ├── urls.py           # rutele /api/v1/households/
│   │   ├── permissions.py    # IsHouseholdMember, IsHouseholdAdmin, IsHouseholdAdminOrReadOnly
│   │   ├── signals.py        # la ștergerea gospodăriei, membrii își pierd rolul
│   │   └── tests/            # teste pytest: model, API
│   └── users/                # Utilizatori și autentificare
│       ├── models.py         # User: id UUID, role admin/user sau gol (cont nou), household (opțional)
│       ├── serializers.py    # validare signup/login, formatul userului
│       ├── services.py       # register_user(); issue_token() / revoke_token() — token-ul clientului mobil;
│       │                     #   change_password() (revocă token-ul mobil)
│       ├── validators.py     # validator de parolă cu mesaje în română
│       ├── views.py          # csrf, signup, login, logout, me, password; token/login, token/logout (client mobil)
│       ├── urls.py           # rutele /api/v1/auth/
│       └── tests/            # teste pytest: API de autentificare (sesiune și token), model, validator
├── frontend/                 # Aplicația React + TypeScript (Vite)
│   ├── vite.config.ts        # Proxy /api → Django (127.0.0.1:8000)
│   ├── package.json          # Dependențe + scripturi (dev, build, lint, format)
│   └── src/
│       ├── main.tsx          # Punctul de intrare
│       ├── App.tsx           # Rutele: /login, /signup (nelogați); /start (logați fără rol); restul (cu rol), în Layout, inclusiv /account; /settings doar admin, cu sub-rute (nomenclatoare, template-uri, rapoarte)
│       ├── index.css         # Variabilele de design (culori, font) + stiluri globale
│       ├── auth/             # Contextul de autentificare (user, login, logout, refreshUser) + paznicii (RequireAuth, RequireRole, RequireNoRole, RedirectIfAuthenticated)
│       ├── components/       # Componente reutilizabile (Layout, AuthLayout, Logo, PageLoader, Avatar, Button, TextField, PasswordField, Select, Modal, MobileAppNotice)
│       ├── categories/       # Modalul de adăugare / editare a unei categorii
│       ├── subcategories/    # Modalul de adăugare / editare a unei subcategorii
│       ├── income_sources/   # Modalul de adăugare / editare a unei surse de venit
│       ├── entry_templates/  # Modalurile template-ului (adăugare / editare, ștergere) și dropdown-ul de
│       │                     #   template-uri din modalurile de adăugare a cheltuielii și a venitului
│       ├── expenses/         # Modalurile cheltuielii: adăugare / editare (cu datorii), confirmarea ștergerii;
│       │                     #   eticheta „Datorie”, popup-ul „Datorii deschise” (întoarcere, anulare), capul de coloană sortabil
│       ├── incomes/          # Modalurile venitului: adăugare / editare, confirmarea ștergerii
│       ├── savings/          # Popup-ul Economii (sold + operațiuni, doar admin) și modalurile operațiunii
│       ├── households/       # Modalurile gospodăriei: creare, alăturare, redenumire, promovare la admin, ieșire
│       ├── account/          # Contul meu: formularul de schimbare a parolei
│       ├── pages/            # O componentă per pagină (Home, Start, Expenses, Incomes, Account, Settings, Login, Signup, Status, NotFound);
│       │                     #   settings/ — sub-paginile Setărilor sistem (Categorii, Subcategorii, Surse de venit, Gospodărie, Template-uri)
│       ├── utils/            # Formatarea sumelor și datelor (format.ts), lucrul cu lunile (months.ts), linkul aplicației Android (mobileApp.ts)
│       └── api/              # client.ts (apiFetch + CSRF) și funcțiile per endpoint
├── mobile/                   # Aplicația mobilă Android (Flutter / Dart): login, tab-uri, Acasă, cheltuieli, venituri, datorii, economii, cont
│   ├── pubspec.yaml          # Dependențe (flutter_riverpod, go_router, dio, flutter_secure_storage,
│   │                         #   logging, intl, flutter_localizations, material_ui, url_launcher) + fontul Manrope
│   ├── analysis_options.yaml # Reguli de lint (flutter_lints)
│   ├── lib/
│   │   ├── main.dart         # Punctul de intrare: logging, ProviderScope, OurMoneyApp
│   │   ├── app.dart          # MaterialApp.router (tema, limba română)
│   │   ├── routes.dart       # Adresele ecranelor (Routes)
│   │   ├── router.dart       # Rutele (login, tab-urile Acasă / Cheltuieli / Venituri / Mai mult, formularele) și redirect-ul după starea de autentificare
│   │   ├── core/             # Comun: config.dart (adresa API), logging.dart, theme.dart (culori, font);
│   │   │                     #   api/ (clientul dio cu token, ApiException, sendRequest), storage/ (token-ul securizat),
│   │   │                     #   format/ (sume ca text, luni și date în română), open_link.dart (link în browser),
│   │   │                     #   state/ (luna comună), widgets/ (piese de UI comune), forms/ (validatori)
│   │   └── features/
│   │       ├── auth/         # data/ (User, AuthApi: login, logout, me) + application/ (AuthController — cine e logat)
│   │       │                 #   + presentation/ (ecranele splash, login, „finalizează pe site”)
│   │       ├── expenses/     # data/ (Expense, ExpensesApi) + application/ (luna aleasă, lista pe lună, salvare / ștergere)
│   │       │                 #   + presentation/ (lista lunii, formularul de adăugare / editare cu ștergere)
│   │       ├── debts/        # data/ (OpenDebt, DebtsApi) + application/ (datoriile deschise, întoarcere, anulare)
│   │       │                 #   + presentation/ (ecranul „Datorii deschise”, foaia de întoarcere)
│   │       ├── incomes/      # data/ (Income, IncomesApi) + application/ (lista pe lună, salvare / ștergere)
│   │       │                 #   + presentation/ (lista lunii, formularul de adăugare / editare cu ștergere)
│   │       ├── savings/      # data/ (SavingsEntry, SavingsApi) + application/ (soldul și operațiunile; doar admin)
│   │       │                 #   + presentation/ (ecranul Economii, formularul operațiunii)
│   │       ├── account/      # Tab-ul „Mai mult”: contul, schimbarea parolei, ieșirea din gospodărie și din cont
│   │       ├── lookups/      # Listele pentru formulare: categorii, subcategorii, surse de venit, membrii gospodăriei
│   │       ├── home/         # presentation/ — ecranul Acasă și formatarea lui (data, textul admin / user)
│   │       └── shell/        # AppShell — bara de tab-uri de jos
│   ├── test/                 # Teste Flutter (modele, ApiException, redirect, AuthController, formatări, cheltuieli, interceptor)
│   ├── assets/fonts/         # Manrope (400–800, fișiere statice) + licența OFL.txt
│   └── android/              # Proiectul Android gazdă: Application ID com.ourmoney.our_money,
│                             #   numele „Our Money”, iconul (logo-ul, inclusiv adaptiv); HTTP necriptat permis doar în debug
├── .github/workflows/
│   └── deploy.yml            # La push pe main: migrări pe Neon + `vercel deploy --prod`
├── .ai-factory/              # Context AI Factory (descriere, arhitectură, reguli, roadmap)
├── .claude/                  # Skill-uri și agenți Claude Code
├── .env.example              # Variabilele de mediu necesare (copiază în .env)
├── requirements.txt          # Include ourmoney/requirements.txt + unelte de dezvoltare (pytest, ruff)
├── vercel.json               # Publicarea pe Vercel: serviciile frontend + backend, rutarea /api/
├── .vercelignore             # Ce nu se urcă pe Vercel la `vercel deploy`
├── pytest.ini                # Configurare pytest-django
├── pyproject.toml            # Configurare Ruff
├── .gitattributes            # Terminații de linie LF pentru toate fișierele text
├── .mcp.json                 # Configurare servere MCP (github, playwright, postgres)
├── skills-lock.json          # Versiunile skill-urilor externe instalate
├── AGENTS.md                 # Acest fișier
├── CLAUDE.md                 # Instrucțiuni Claude Code (include AGENTS.md)
└── README.md                 # Pașii de rulare locală
```

## Puncte de intrare cheie

| Fișier | Scop |
|--------|------|
| `ourmoney/manage.py` | Comenzi de management Django |
| `ourmoney/ourmoney/settings.py` | Configurarea proiectului (DB, aplicații, DRF, securitate) |
| `ourmoney/ourmoney/urls.py` | Rutarea URL de nivel superior; API sub `/api/v1/` |
| `ourmoney/core/views.py` | Endpoint-ul `GET /api/v1/health/` |
| `ourmoney/users/models.py` | Modelul de utilizator (`AUTH_USER_MODEL = 'users.User'`) |
| `ourmoney/households/models.py` | Modelul `Household` și generarea codului de invitație |
| `ourmoney/users/views.py` | API-ul de autentificare `/api/v1/auth/` (csrf, signup, login, logout, me, schimbarea parolei; token/login, token/logout pentru clientul mobil) |
| `ourmoney/households/views.py` | API-ul gospodăriilor `/api/v1/households/` (creare, alăturare, gospodăria curentă, redenumire, promovare la admin, ieșire) |
| `ourmoney/categories/views.py` | API-ul categoriilor `/api/v1/categories/` (listă, adăugare, editare) |
| `ourmoney/subcategories/views.py` | API-ul subcategoriilor `/api/v1/categories/<id>/subcategories/` (listă, adăugare), `/api/v1/subcategories/<id>/` (editare) |
| `ourmoney/income_sources/views.py` | API-ul surselor de venit `/api/v1/income-sources/` (listă, adăugare, editare) |
| `ourmoney/expenses/views.py` | API-ul cheltuielilor `/api/v1/expenses/` (listă cu filtre, sortare și total, adăugare, editare, ștergere) și al datoriilor `/api/v1/expenses/debts/` (deschise, întoarcere, anulare) |
| `ourmoney/incomes/views.py` | API-ul veniturilor `/api/v1/incomes/` (listă cu filtre și total, adăugare, editare, ștergere) |
| `ourmoney/savings/views.py` | API-ul economiilor `/api/v1/savings/` (listă cu sold, adăugare, editare, ștergere — doar admin) |
| `ourmoney/entry_templates/views.py` | API-ul template-urilor `/api/v1/entry-templates/` (listă cu filtru pe tip; adăugare, editare, ștergere — doar admin) |
| `ourmoney/households/permissions.py` | Permisiunile pe gospodărie, folosite de API-urile datelor gospodăriei |
| `pyproject.toml` | Regulile Ruff pentru backend |
| `ourmoney/ourmoney/wsgi.py` / `asgi.py` | Entry points pentru servere de producție |
| `.env.example` | Lista variabilelor de mediu: `SECRET_KEY`, `DEBUG`, `ALLOWED_HOSTS`, `DATABASE_URL`, `CSRF_TRUSTED_ORIGINS`, `LOG_LEVEL` |
| `vercel.json` | Configurarea publicării pe Vercel (Services: `frontend/` + `ourmoney/`, `/api/` → Django) |
| `.github/workflows/deploy.yml` | Publicarea automată la push pe `main` (migrări pe Neon, apoi Vercel CLI) |
| `pytest.ini` | Configurarea testelor |
| `frontend/src/main.tsx` | Punctul de intrare al aplicației React |
| `frontend/src/App.tsx` | Rutele frontend-ului |
| `frontend/src/api/client.ts` | `apiFetch()` — toate cererile către backend (JSON, CSRF, erori) |
| `frontend/src/auth/AuthProvider.tsx` | Userul curent, login, logout și refreshUser, disponibile prin `useAuth()` |
| `frontend/vite.config.ts` | Configurare Vite + proxy `/api` |
| `mobile/lib/main.dart` | Punctul de intrare al aplicației mobile Flutter |
| `mobile/lib/core/api/api_client.dart` | Clientul HTTP al aplicației mobile (dio): adresa API, token-ul în header, loguri |
| `mobile/lib/router.dart` | Navigarea mobilă: rutele și `resolveRedirect()` (ecranul ales din starea de autentificare) |
| `mobile/lib/features/auth/application/auth_controller.dart` | Starea de autentificare pe mobil (login, logout, sesiunea la pornire) |
| `mobile/pubspec.yaml` | Dependențele și resursele (fonturi) aplicației mobile |

## Documentație

| Document | Cale | Descriere |
|----------|------|-----------|
| README | README.md | Doar pașii de rulare locală și rularea testelor, descriși simplu |

## Fișiere de context AI

| Fișier | Scop |
|--------|------|
| AGENTS.md | Harta structurală a proiectului (acest fișier) |
| .ai-factory/DESCRIPTION.md | Specificația proiectului și tech stack-ul |
| .ai-factory/ARCHITECTURE.md | Decizii de arhitectură și reguli de dependențe |
| .ai-factory/rules/base.md | Convenții de cod ale proiectului |
| .ai-factory/ROADMAP.md | Milestone-urile proiectului și progresul |
| .ai-factory/config.yaml | Configurarea AI Factory (limbă, căi, git) |
| CLAUDE.md | Instrucțiuni pentru Claude Code; importă AGENTS.md |

## Reguli pentru agenți

- **Documentația de context reflectă starea curentă a codului, nu planurile.** Orice schimbare a
  proiectului (aplicație/modul nou, model, endpoint, dependență, schimbare de configurare, mutare de
  fișiere) actualizează în aceeași sarcină și în același commit:
  - `.ai-factory/ARCHITECTURE.md` — structura folderelor, modulele existente, configurarea curentă
  - `AGENTS.md` — structura proiectului și punctele de intrare
  - `.ai-factory/DESCRIPTION.md` — tech stack-ul și funcționalitățile, dacă s-au schimbat
  - `README.md` — pașii de setup, dacă s-au schimbat dependențele, variabilele de mediu sau comenzile

- Nu combina comenzi shell cu `&&`; rulează-le separat, pas cu pas.
  - Greșit: `git checkout main && git pull`
  - Corect: mai întâi `git checkout main`, apoi `git pull origin main`
- Comenzile Django și `pytest` se rulează din rădăcina repo-ului, cu `.venv` activ:
  `python ourmoney/manage.py <comandă>`. Excepție: `startapp` se rulează din `ourmoney/`,
  ca app-ul nou să fie creat lângă `core/`.
- Înainte de commit pe backend: `ruff format ourmoney`, `ruff check ourmoney`, `pytest` (din rădăcină).
- Modelele referă utilizatorul prin `settings.AUTH_USER_MODEL` (ForeignKey) sau `get_user_model()`, niciodată direct `User` din Django.
- Comenzile frontend (`npm install`, `npm run dev`, `npm run lint`, `npm run format`) se rulează din `frontend/`.
  Înainte de commit pe frontend: `npm run format`, `npm run lint`, `npx tsc -b`.
- Comenzile Flutter (`flutter pub get`, `flutter run`, `flutter test`, `flutter analyze`, `dart format lib test`) se rulează
  din `mobile/`, cu emulatorul Android pornit pentru `flutter run`.
  Înainte de commit pe mobil: `dart format lib test`, `flutter analyze`, `flutter test`.
- În frontend, cererile către backend se fac doar prin `apiFetch` din `frontend/src/api/client.ts`;
  adresele API încep și se termină cu `/`.
- Pe mobil, cererile către backend se fac doar prin `apiClientProvider` (`mobile/lib/core/api/api_client.dart`);
  căile sunt relative la `/api/v1/`, **nu** încep cu `/` și se termină cu `/` (ex. `auth/me/`). Erorile ajung la
  ecrane ca `ApiException`. Token-ul, parola și header-ul `Authorization` nu apar niciodată în loguri.
- Nu se adaugă configurări pentru panoul tehnic Django (`admin.py`); tot ce e configurabil se face din aplicație.
- Sumele de bani se reprezintă doar cu `Decimal` / `DecimalField`, niciodată `float`.
