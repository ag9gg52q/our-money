# Arhitectură: Structured Modules (Technical Layer)

> Acest document descrie **starea curentă** a proiectului. Se actualizează în același commit cu orice
> schimbare de structură (aplicație nouă, modul nou, dependență nouă, mutare de fișiere).
> Ultima actualizare: 2026-12-30 — web: anunțul aplicației Android pe Acasă (MobileAppNotice) și linkul
> permanent din „Contul meu”, spre ultima versiune din GitHub Releases.
> Anterior (2026-12-30) — pregătirea APK-ului de release: INTERNET în manifestul principal, adresa API
> implicită = serverul public în release, semnarea din `android/key.properties` (în afara git-ului).
> Anterior (2026-12-30) — logo-ul aplicației (portofel sub un acoperiș auriu, pe fundal verde): favicon
> (SVG + PNG, apple-touch-icon) și componenta Logo în antet / la login pe web; iconul aplicației Android (legacy + adaptiv).
> Anterior (2026-12-30) — mobil: tab-ul „Mai mult” (contul, „Schimbă parola”, „Ieși din gospodărie”,
> „Ieși din cont”); schimbarea parolei salvează token-ul nou primit de la server.
> Anterior (2026-12-30) — web: pagina „Contul meu” (`/account`, din numele din antet) cu datele contului și
> schimbarea parolei; ieșirea din gospodărie în Setări sistem → Gospodărie (doar admin).
> Anterior (2026-12-30) — backend: schimbarea parolei (`auth/password/`, revocă token-ul mobil; pe telefon
> emite unul nou, pe web păstrează sesiunea curentă) și ieșirea din gospodărie (`households/leave/`).
> Anterior (2026-12-28, felia 4, partea 2) — aplicația mobilă: ecranul Economii (doar admin, din tab-ul
> Venituri), formularul operațiunii (Depunere / Retragere) cu ștergere, protecția rutelor pentru non-admin.
> Anterior (2026-12-28, felia 4, partea 1) — aplicația mobilă: datele și starea economiilor
> (SavingsEntry cu sumă cu semn, SavingsOverview, SavingsApi, SavingsActions).
> Anterior (2026-12-28, felia 3, partea 2) — aplicația mobilă: ecranul „Datorii deschise” (din tab-ul
> Cheltuieli, cu numărul lor), întoarcerea (foaie de jos) și anularea, datoriile în formularul cheltuielii.
> Anterior (2026-12-28, felia 3, partea 1) — aplicația mobilă: datele și starea datoriilor (ExpenseDebt,
> OpenDebt, DebtsApi, întoarcere / anulare), ApiException păstrează corpul răspunsului, parseDebtErrors pentru
> erorile pe rânduri, amountToCents, confirmAction.
> Anterior (2026-12-28, felia 2, partea 2) — aplicația mobilă: tab-ul Venituri (listă pe lună cu
> total, grupată pe zile), formularul de venit cu ștergere, cardul „Adaugă venit” de pe Acasă activ.
> Anterior (2026-12-28, felia 2, partea 1) — aplicația mobilă: luna aleasă devine comună
> (`core/state`), piese de UI și validatori comuni (`core/widgets`, `core/forms`) folosite de cheltuieli,
> datele și starea veniturilor (modele, API, provider-e) și sursele de venit în lookups.
> Anterior (2026-12-28, felia 1, partea 2) — aplicația mobilă: tab-ul Cheltuieli (listă pe lună cu
> total, grupată pe zile), formularul de adăugare / editare cu ștergere, tab-uri reale (StatefulShellRoute),
> cardul „Adaugă cheltuială” de pe Acasă activ; teste de widget.
> Anterior (2026-12-23, felia 1, partea 1): datele și starea cheltuielilor
> (modele, API, provider-e Riverpod), formatarea sumelor ca text și a lunilor, listele pentru formular
> (categorii, subcategorii, membri), re-verificarea sesiunii la 401 / 403 pe endpoint-urile de date.
> Anterior (2026-12-23, felia 0): router-ul (go_router, redirect după starea de
> autentificare), bara de tab-uri și ecranele splash, login, „finalizează pe site” și Acasă; teste Flutter.
> Anterior (2026-12-21): configurare, logging, tema, clientul API (dio + token), stocarea securizată a
> token-ului și starea de autentificare (Riverpod).
> Anterior (2026-12-16): scheletul aplicației mobile Flutter în `mobile/`, `10.0.2.2` în `ALLOWED_HOSTS` local.

## Prezentare generală

Proiectul are trei aplicații independente; frontend-ul și aplicația mobilă comunică cu backend-ul doar prin API REST:

- **Backend** (`ourmoney/`): proiect Django 6.1 care expune un API REST prin Django REST Framework,
  cu PostgreSQL ca bază de date. Configurarea vine din variabile de mediu (`.env`). App-uri proprii:
  `core` (endpoint-ul public `GET /api/v1/health/`) și `users` (modelul de utilizator propriu și
  API-ul de autentificare cu sesiune: signup, login, logout, me) și `households` (modelul
  `Household`, crearea și alăturarea la o gospodărie, gospodăria curentă cu membrii ei, redenumirea,
  promovarea unui membru la admin, permisiunile pe gospodărie), `categories`
  (categoriile de cheltuieli ale gospodăriei), `subcategories` (subcategoriile fiecărei categorii) și
  `income_sources` (sursele de venit ale gospodăriei), `expenses` (cheltuielile gospodăriei),
  `incomes` (veniturile gospodăriei), `savings` (economiile gospodăriei, doar pentru admin) și
  `entry_templates` (template-urile care precompletează formularul de cheltuială sau de venit).
- **Frontend** (`frontend/`): aplicație React + TypeScript construită cu Vite: autentificare
  (Login, Signup), rute protejate și direcționare după rol (`/start` pentru conturile fără rol,
  aplicația cu antet pentru cele cu rol), crearea / alăturarea la o gospodărie (modale pe `/start`),
  plus paginile Acasă (salut, acțiuni rapide, loc pentru rapoarte, anunțul aplicației Android), Setări sistem (doar admin:
  tab-urile Nomenclatoare / Template-uri / Rapoarte; în Nomenclatoare funcționează Categorii,
  Subcategorii, Surse de venit și Gospodărie — codul de invitație și membrii; în Template-uri,
  template-urile de cheltuială și de venit: adăugare, editare, ștergere), Cheltuieli (pentru
  orice membru: listă pe lună cu filtre, sortare după dată / sumă, total cu numărul cheltuielilor, adăugare —
  opțional pornind de la un template —, editare, ștergere; datoriile deschise, cu numărul lor pe buton), Venituri (pentru
  orice membru: listă pe lună cu filtru pe persoană și total, adăugare, editare, ștergere; pentru admin,
  butonul „Economii” deschide popup-ul economiilor: sold, operațiuni, adăugare, editare, ștergere),
  Status și 404.
- **Mobil** (`mobile/`): aplicație Flutter (Dart), doar Android, cu UI propriu (nu o copie a web-ului,
  fără setările de sistem). Are deocamdată: login, ecranul „finalizează pe site” pentru contul fără
  gospodărie, un ecran Acasă minim (data, salutul, gospodăria, „Adaugă cheltuială”, „Adaugă venit”, „Ieși”) și
  tab-urile Cheltuieli și Venituri (lista lunii cu total, grupată pe zile; adăugare, editare, ștergere — fără
  economii, template-uri sau filtre), într-o bară de tab-uri jos (Acasă, Cheltuieli, Venituri, Mai mult).
  Luna aleasă e comună celor două tab-uri. „Mai mult”: cardul contului, schimbarea parolei (telefonul primește
  un token nou și rămâne logat), ieșirea din gospodărie, ieșirea din cont. Datoriile: în formularul cheltuielii
  (membru sau nume din afară, sumă) și în ecranul „Datorii deschise” (din Cheltuieli), cu întoarcere și anulare.
  Economiile (doar admin, din Venituri): soldul, depunerile / retragerile și operațiunile, cu adăugare, editare,
  ștergere.
  Sumele rămân text în formatul API-ului (fără `double`). Navigarea e
  centralizată în `router.dart`: funcția pură `resolveRedirect()` alege ecranul din starea de autentificare
  (se verifică / eroare → splash; nelogat → login; fără rol → „finalizează pe site”; cu rol → Acasă), iar
  ecranele nu navighează singure — doar schimbă starea.
  Se autentifică pe token (`auth/token/login/`), păstrat în stocarea securizată a telefonului. Rulează în
  dezvoltare pe emulatorul Android, conectată la Django local prin `http://10.0.2.2:8000`.
  Codul e organizat pe funcționalități (*feature-first*): `lib/core/` pentru ce e comun, `lib/features/<zonă>/`
  cu straturile `data/` (modele + apeluri API) → `application/` (starea, Riverpod) → `presentation/` (ecrane).
  Ecranele nu folosesc direct `dio`: cer starea prin provider-e, iar erorile ajung la ele ca `ApiException`.

Pentru backend, pattern-ul ales este **Structured Modules (Technical Layer)**: fiecare zonă de
domeniu este o aplicație Django separată, iar în interiorul ei codul se împarte pe straturi tehnice
(`views` → `services`/`selectors` → `models`). Regulile de mai jos se aplică fiecărei aplicații
în momentul în care este adăugată.

## Motivarea deciziei

- **Tipul proiectului:** aplicație de finanțe personale (vezi `.ai-factory/DESCRIPTION.md`)
- **Tech stack curent (backend):** Python 3.13, Django 6.1, Django REST Framework 3.18, PostgreSQL 18, pytest, Ruff
- **Tech stack curent (frontend):** React 19.3, TypeScript 6.0, Vite 8.3, React Router 8.4, ESLint 10, Prettier 3.9
- **Factor cheie:** echipă mică și domeniu de complexitate medie → module clare, fără formalismul DDD complet

## Structura folderelor (curentă)

```
our-money/
├── ourmoney/                      # Rădăcina proiectului Django
│   ├── manage.py                  # CLI Django
│   ├── conftest.py                # Fixture-uri pytest comune: api_client, csrf_client, user
│   ├── requirements.txt           # Dependențele aplicației (instalate și de Vercel)
│   ├── .python-version            # Versiunea Python pe Vercel (3.13)
│   ├── ourmoney/                  # Pachetul de configurare (composition root)
│   │   ├── __init__.py
│   │   ├── settings.py            # Setări citite din variabile de mediu (django-environ), DRF, PostgreSQL, HTTPS
│   │   ├── urls.py                # admin/, api/v1/ → core.urls, api/v1/auth/ → users.urls,
│   │   │                          #   api/v1/households/ → households.urls,
│   │   │                          #   api/v1/categories/ → categories.urls,
│   │   │                          #   api/v1/ → subcategories.urls,
│   │   │                          #   api/v1/income-sources/ → income_sources.urls,
│   │   │                          #   api/v1/expenses/ → expenses.urls,
│   │   │                          #   api/v1/incomes/ → incomes.urls,
│   │   │                          #   api/v1/savings/ → savings.urls,
│   │   │                          #   api/v1/entry-templates/ → entry_templates.urls
│   │   ├── asgi.py
│   │   └── wsgi.py
│   ├── core/                      # App comun (cross-cutting)
│   │   ├── views.py               # health — GET, public (AllowAny)
│   │   ├── urls.py                # health/ (name='health')
│   │   ├── apps.py                # CoreConfig
│   │   └── tests/
│   │       └── test_health.py     # GET → 200 {"status": "ok"}, POST → 405
│   ├── categories/                # Categoriile de cheltuieli ale gospodăriei
│   │   ├── models.py              # Category: id UUID, household (FK, CASCADE, related_name='categories'),
│   │   │                          #   name (max 50), is_active, created_at; nume unic per gospodărie,
│   │   │                          #   fără diferență de majuscule (UniqueConstraint cu Lower('name'))
│   │   ├── selectors.py           # household_categories(): categoriile unei gospodării (izolarea)
│   │   ├── services.py            # create_category(), update_category() (doar câmpurile primite)
│   │   ├── serializers.py         # CategorySerializer: id (citire), name, is_active; nume duplicat → 400
│   │   ├── views.py               # CategoryListView (GET, POST), CategoryDetailView (PATCH)
│   │   ├── urls.py                # '' (category-list), '<uuid:pk>/' (category-detail)
│   │   ├── migrations/            # 0001_initial — tabelul categories_category
│   │   └── tests/
│   │       ├── test_models.py     # stare implicită, ordonare, constrângerea unică, CASCADE
│   │       └── test_api.py        # listare, adăugare, editare, permisiuni, izolare, CSRF, 405
│   ├── subcategories/             # Subcategoriile fiecărei categorii
│   │   ├── models.py              # Subcategory: id UUID, category (FK, CASCADE, related_name='subcategories'),
│   │   │                          #   name (max 50), is_active, created_at; nume unic per categorie,
│   │   │                          #   fără diferență de majuscule; gospodăria se află prin categorie
│   │   ├── selectors.py           # household_subcategories(): subcategoriile gospodăriei (category__household_id)
│   │   ├── services.py            # create_subcategory(), update_subcategory() (doar câmpurile primite)
│   │   ├── serializers.py         # SubcategorySerializer: id (citire), name, is_active; duplicat în
│   │   │                          #   categoria din context['category'] → 400
│   │   ├── views.py               # SubcategoryListView (GET, POST; categoria luată prin
│   │   │                          #   categories.selectors.household_categories → 404 dacă e străină),
│   │   │                          #   SubcategoryDetailView (PATCH)
│   │   ├── urls.py                # 'categories/<uuid:category_id>/subcategories/' (subcategory-list),
│   │   │                          #   'subcategories/<uuid:pk>/' (subcategory-detail)
│   │   ├── migrations/            # 0001_initial — tabelul subcategories_subcategory
│   │   └── tests/
│   │       ├── test_models.py     # stare implicită, ordonare, constrângerea unică, CASCADE
│   │       └── test_api.py        # listare, adăugare, editare, permisiuni, izolare, CSRF, 405
│   ├── income_sources/            # Sursele de venit ale gospodăriei
│   │   ├── models.py              # IncomeSource: id UUID, household (FK, CASCADE, related_name='income_sources'),
│   │   │                          #   name (max 50), is_active, created_at; nume unic per gospodărie,
│   │   │                          #   fără diferență de majuscule (UniqueConstraint cu Lower('name'))
│   │   ├── selectors.py           # household_income_sources(): sursele de venit ale unei gospodării
│   │   ├── services.py            # create_income_source(), update_income_source() (doar câmpurile primite);
│   │   │                          #   debt_income_source() — sursa „Datorie” a gospodăriei (după nume, fără
│   │   │                          #   majuscule), creată la prima datorie întoarsă
│   │   ├── serializers.py         # IncomeSourceSerializer: id (citire), name, is_active; nume duplicat → 400
│   │   ├── views.py               # IncomeSourceListView (GET, POST), IncomeSourceDetailView (PATCH)
│   │   ├── urls.py                # '' (income-source-list), '<uuid:pk>/' (income-source-detail)
│   │   ├── migrations/            # 0001_initial — tabelul income_sources_incomesource
│   │   └── tests/
│   │       ├── test_models.py     # stare implicită, ordonare, constrângerea unică, CASCADE
│   │       └── test_api.py        # listare, adăugare, editare, permisiuni, izolare, CSRF, 405
│   ├── expenses/                  # Cheltuielile gospodăriei
│   │   ├── models.py              # Expense: id UUID, household (FK, CASCADE), date, person (FK user, PROTECT),
│   │   │                          #   category / subcategory (FK, RESTRICT — nu se pot șterge cât au cheltuieli,
│   │   │                          #   dar dispar odată cu gospodăria), amount (Decimal 12,2, CheckConstraint > 0),
│   │   │                          #   store (magazinul, max 100, obligatoriu), note (max 255, opțională),
│   │   │                          #   link (URLField max 1000, opțional — linkul bonului), created_at, updated_at; ordonare -date, -created_at;
│   │   │                          #   index (household, date)
│   │   │                          # ExpenseDebt: id UUID, expense (FK, CASCADE, related_name debts), datornicul —
│   │   │                          #   debtor (FK user, PROTECT, membru al gospodăriei) sau debtor_name (persoană din
│   │   │                          #   afară, max 100), exact unul dintre ele (CheckConstraint); amount (Decimal 12,2, > 0),
│   │   │                          #   status open / settled / canceled, settled_at (data întoarcerii sau anulării);
│   │   │                          #   o singură datorie deschisă per persoană pe cheltuială (UniqueConstraint parțial,
│   │   │                          #   numele fără diferență de majuscule); ordonare created_at
│   │   ├── selectors.py           # household_expenses(): cheltuielile gospodăriei cu filtre opționale (date_from,
│   │   │                          #   date_to, category, subcategory, person) și sortare opțională (ordering, la egalitate
│   │   │                          #   cele adăugate mai recent primele) + select_related + Prefetch(debts cu
│   │   │                          #   debtor); expenses_total() (Sum); household_debts(); open_debts_count(); household_open_debts()
│   │   │                          #   (deschise, din toate lunile, cele mai noi cheltuieli primele)
│   │   ├── services.py            # create_expense(), update_expense() — atomic, cu datoriile: lista primită devine
│   │   │                          #   starea datoriilor deschise (cu id → editare, fără id → nouă, lipsă → ștearsă;
│   │   │                          #   cele închise nu se ating); după scriere: suma datoriilor deschise <= suma
│   │   │                          #   cheltuielii, plătitorul nu își datorează sieși; delete_expense();
│   │   │                          #   settle_debt(amount, date) — select_for_update pe datorie; cheltuiala
│   │   │                          #   inițială nu se modifică; parțial → rândul întors + un rând deschis cu restul;
│   │   │                          #   plătitorul primește un venit (incomes.services.create_income) la data aleasă,
│   │   │                          #   din sursa „Datorie” (income_sources.services.debt_income_source);
│   │   │                          #   datornicul membru primește și o cheltuială cu aceeași sumă și dată (categoria,
│   │   │                          #   subcategoria, magazinul, linkul cheltuielii inițiale); cancel_debt() — doar status
│   │   ├── serializers.py         # ExpenseSerializer: id-uri + person_name / category_name / subcategory_name;
│   │   │                          #   persoană, categorie, subcategorie doar din gospodărie și active (la editare
│   │   │                          #   se poate păstra valoarea curentă); subcategoria trebuie să fie a categoriei;
│   │   │                          #   câmpurile obligatorii goale ('' / null / lipsă) → „Acest câmp nu poate fi gol.”;
│   │   │                          #   validate_link(): linkul, dacă există, doar http:// sau https:// (DRF ar accepta și ftp);
│   │   │                          #   debts: ExpenseDebtSerializer (id opțional, membru doar din gospodărie, exact unul
│   │   │                          #   dintre debtor / debtor_name, sumă >= 0.01, debtor_label pentru afișare);
│   │   │                          #   validate_debts(): aceeași persoană o singură dată în listă;
│   │   │                          #   OpenDebtSerializer (+ detaliile cheltuielii), SettleDebtSerializer (amount, date);
│   │   │                          #   ExpenseFilterSerializer: parametrii de filtrare, date_from <= date_to, ordering
│   │   │                          #   (date, -date, amount, -amount)
│   │   ├── views.py               # ExpenseListView (GET, POST), ExpenseDetailView (PATCH, DELETE), OpenDebtListView
│   │   │                          #   (GET), DebtSettleView (POST), DebtCancelView (POST) — orice membru
│   │   ├── urls.py                # '' (expense-list), 'debts/' (debt-list), 'debts/<uuid:pk>/settle/' (debt-settle),
│   │   │                          #   'debts/<uuid:pk>/cancel/' (debt-cancel), '<uuid:pk>/' (expense-detail)
│   │   ├── migrations/            # 0001_initial, 0002 (category / subcategory: PROTECT → RESTRICT),
│   │   │                          #   0003 (store), 0004 (link), 0005 (ExpenseDebt)
│   │   └── tests/
│   │       ├── test_models.py     # câmpuri, ordonare, sumă > 0, RESTRICT, CASCADE la gospodărie; constrângerile datoriei
│   │       └── test_api.py        # listare, filtre, total, adăugare, editare, ștergere, izolare, CSRF, 405;
│   │                              #   sortare, numărul datoriilor deschise; datorii: validare, editare, datorii deschise,
│   │                              #   întoarcere (venit / cheltuială generate, dată, sursă de venit), anulare
│   ├── incomes/                   # Veniturile gospodăriei
│   │   ├── models.py              # Income: id UUID, household (FK, CASCADE), date, person (FK user, PROTECT),
│   │   │                          #   income_source (FK, RESTRICT — nu se poate șterge cât are venituri),
│   │   │                          #   amount (Decimal 12,2, CheckConstraint > 0), note (max 255, opțională),
│   │   │                          #   created_at, updated_at; ordonare -date, -created_at; index (household, date)
│   │   ├── selectors.py           # household_incomes(): veniturile gospodăriei cu filtre opționale (date_from,
│   │   │                          #   date_to, person) + select_related; incomes_total() (Sum)
│   │   ├── services.py            # create_income(), update_income() (salvează și updated_at), delete_income()
│   │   ├── serializers.py         # IncomeSerializer: id-uri + person_name / income_source_name; persoană și sursă
│   │   │                          #   doar din gospodărie și active (la editare se poate păstra valoarea curentă);
│   │   │                          #   câmpurile obligatorii goale → „Acest câmp nu poate fi gol.”;
│   │   │                          #   IncomeFilterSerializer: date_from, date_to, person; date_from <= date_to
│   │   ├── views.py               # IncomeListView (GET, POST), IncomeDetailView (PATCH, DELETE) — orice membru
│   │   ├── urls.py                # '' (income-list), '<uuid:pk>/' (income-detail)
│   │   ├── migrations/            # 0001_initial
│   │   └── tests/
│   │       ├── test_models.py     # câmpuri, ordonare, sumă > 0, RESTRICT, CASCADE la gospodărie
│   │       └── test_api.py        # listare, filtre, total, adăugare, editare, ștergere, izolare, CSRF, 405
│   ├── savings/                   # Economiile gospodăriei (doar admin)
│   │   ├── models.py              # SavingsEntry: id UUID, household (FK, CASCADE), date, person (FK user, PROTECT),
│   │   │                          #   amount (Decimal 12,2, cu semn: > 0 depunere, < 0 retragere;
│   │   │                          #   CheckConstraint != 0), note (max 255, opțională), created_at, updated_at;
│   │   │                          #   related_name='savings_entries'; ordonare -date, -created_at;
│   │   │                          #   index (household, date). Soldul nu se stochează, se calculează
│   │   ├── selectors.py           # household_savings_entries() + select_related('person');
│   │   │                          #   savings_summary(): balance, deposits, withdrawals (Sum + Coalesce → 0)
│   │   ├── services.py            # create_/update_/delete_savings_entry(); refuză (ValidationError) orice
│   │   │                          #   operație după care soldul ar deveni negativ
│   │   ├── serializers.py         # SavingsEntrySerializer: id-uri + person_name; persoana doar din gospodărie
│   │   │                          #   (la editare se poate păstra cea curentă); suma 0 → 400; câmpuri goale →
│   │   │                          #   „Acest câmp nu poate fi gol.”
│   │   ├── views.py               # SavingsEntryListView (GET, POST), SavingsEntryDetailView (PATCH, DELETE)
│   │   │                          #   — doar admin (IsHouseholdAdmin)
│   │   ├── urls.py                # '' (savings-entry-list), '<uuid:pk>/' (savings-entry-detail)
│   │   ├── migrations/            # 0001_initial
│   │   └── tests/
│   │       ├── test_models.py     # depunere, retragere negativă, sumă 0 respinsă, ordonare, PROTECT, CASCADE
│   │       └── test_api.py        # permisiuni (doar admin), sumar, sold negativ refuzat, adăugare, editare,
│   │                              #   ștergere, izolare, CSRF, 405
│   ├── entry_templates/           # Template-urile de cheltuieli și venituri
│   │   ├── models.py              # EntryTemplate: id UUID, household (FK, CASCADE), kind (expense / income),
│   │   │                          #   name (max 50, obligatoriu), apoi toate opționale:
│   │   │                          #   amount (Decimal 12,2, null), note; doar cheltuială: category,
│   │   │                          #   subcategory, store; doar venit: income_source. FK-urile opționale
│   │   │                          #   SET_NULL; related_name='entry_templates'; ordonare după nume.
│   │   │                          #   Constrângeri: nume unic pe (household, kind, Lower(name)); sumă null
│   │   │                          #   sau > 0; câmpurile celuilalt tip goale (template_fields_match_kind)
│   │   ├── selectors.py           # household_entry_templates(kind=None) + select_related pe toate FK-urile
│   │   ├── services.py            # create_/update_/delete_entry_template()
│   │   ├── serializers.py         # EntryTemplateSerializer: id-uri + *_name; '' → None la câmpurile opționale;
│   │   │                          #   nomenclatoarele doar din gospodărie, active (la editare se
│   │   │                          #   pot păstra cele curente); kind read-only la editare; nume unic pe tip;
│   │   │                          #   câmpurile celuilalt tip respinse pe câmp; subcategoria cere categoria
│   │   │                          #   ei. EntryTemplateFilterSerializer: ?kind=
│   │   ├── views.py               # EntryTemplateListView (GET, POST), EntryTemplateDetailView (PATCH, DELETE)
│   │   │                          #   — IsHouseholdAdminOrReadOnly
│   │   ├── urls.py                # '' (entry-template-list), '<uuid:pk>/' (entry-template-detail)
│   │   ├── migrations/            # 0001_initial
│   │   └── tests/
│   │       ├── test_models.py     # câmpuri opționale, nume unic pe tip, sumă > 0, câmpuri pe tip, SET_NULL
│   │       ├── test_serializers.py # validarea: tip, nume, câmpuri pe tip, subcategorie, izolare, dezactivate
│   │       └── test_api.py        # permisiuni (admin scrie, membrii citesc), listă cu filtru, adăugare,
│   │                              #   editare (kind ignorat), ștergere, izolare (404), CSRF
│   ├── households/                # Gospodării
│   │   ├── models.py              # Household: id UUID, name, invite_code unic (XXXX-XXXX), created_at;
│   │   │                          #   generate_invite_code() cu `secrets`, fără 0/O/1/I/L
│   │   ├── selectors.py           # household_members(): membrii gospodăriei, adminii primii, apoi după username
│   │   ├── serializers.py         # HouseholdSerializer: name (intrare), id + invite_code (doar ieșire);
│   │   │                          #   respinge userul care are deja gospodărie;
│   │   │                          #   JoinHouseholdSerializer: invite_code normalizat (majuscule,
│   │   │                          #   cu cratimă), caută gospodăria → attrs['household'];
│   │   │                          #   HouseholdMemberSerializer (doar ieșire: id, username, nume, role);
│   │   │                          #   HouseholdDetailSerializer: name editabil, invite_code doar pentru
│   │   │                          #   admin (altfel null), members din household_members()
│   │   ├── services.py            # create_household(): creează gospodăria, userul devine admin (atomic);
│   │   │                          #   join_household(): userul intră în gospodărie cu rolul user;
│   │   │                          #   make_admin(): user → admin (deja admin → ValidationError);
│   │   │                          #   update_household(): schimbă numele;
│   │   │                          #   leave_household(): userul iese (household = null, role = ''); refuz dacă e
│   │   │                          #   ultimul membru sau singurul admin (atomic, select_for_update); datele rămân
│   │   ├── views.py               # HouseholdCreateView (POST), HouseholdJoinView (POST),
│   │   │                          #   CurrentHouseholdView (GET membri, PATCH admin), MakeAdminView (POST),
│   │   │                          #   HouseholdLeaveView (POST, IsHouseholdMember)
│   │   ├── urls.py                # '' (household-create), 'join/' (household-join), 'current/'
│   │   │                          #   (household-current), 'current/members/<uuid:pk>/make-admin/'
│   │   │                          #   (household-member-make-admin), 'leave/' (household-leave)
│   │   ├── permissions.py         # IsHouseholdMember; IsHouseholdAdmin (doar adminul, și la citire);
│   │   │                          #   IsHouseholdAdminOrReadOnly (membrii citesc, adminul scrie) — folosite
│   │   │                          #   de API-urile datelor gospodăriei
│   │   ├── signals.py             # pre_delete: membrii gospodăriei șterse își pierd rolul
│   │   ├── apps.py                # ready() înregistrează signal-urile
│   │   ├── migrations/            # 0001_initial — tabelul households_household
│   │   └── tests/
│   │       ├── test_models.py     # formatul codului, unicitate, legătura cu userii, ștergerea
│   │       ├── test_api.py        # creare, validarea numelui, user deja în gospodărie, auth, CSRF, /me/
│   │       ├── test_current_api.py # gospodăria curentă: citire, redenumire, promovare, permisiuni, izolare
│   │       └── test_leave_api.py  # ieșirea: user, admin cu alt admin, singurul admin, ultimul membru, datele rămân
│   └── users/                     # Utilizatori și autentificare
│       ├── models.py              # User (AbstractUser): id UUID, role admin/user/'' (implicit '' = fără rol),
│       │                          #   household (FK opțional, SET_NULL, related_name='members'), is_admin;
│       │                          #   CustomUserManager fără comportament propriu (referit de migrația 0001)
│       ├── serializers.py         # UserSerializer (ieșire, cu household), SignupSerializer, LoginSerializer,
│       │                          #   PasswordChangeSerializer (parola actuală verificată, cea nouă cu validatorii)
│       ├── services.py            # register_user(); issue_token() (get_or_create — un token per user),
│       │                          #   revoke_token(); change_password() (set_password + șterge token-ul mobil,
│       │                          #   atomic); loghează user.id, niciodată cheia token-ului sau parola
│       ├── validators.py          # MinimumLengthValidator cu mesaje în română
│       ├── views.py               # CsrfView, SignupView, LoginView, LogoutView, MeView;
│       │                          #   TokenLoginView (fără autentificare → fără CSRF, refolosește LoginSerializer,
│       │                          #   întoarce {token, user}, nu creează sesiune), TokenLogoutView (doar
│       │                          #   TokenAuthentication, șterge request.auth); PasswordChangeView (clasele
│       │                          #   implicite: sesiune + CSRF sau token; cu token → token nou în răspuns,
│       │                          #   cu sesiune → update_session_auth_hash)
│       ├── urls.py                # csrf/, signup/, login/, logout/, me/, token/login/, token/logout/, password/
│       ├── migrations/            # 0001_initial (tabelul users_user), 0002_optional_role, 0003_user_household
│       └── tests/
│           ├── test_auth_api.py   # csrf, signup, login, logout, me, CSRF obligatoriu, durata sesiunii
│           ├── test_token_auth_api.py # login / logout pe token, fără CSRF, /me/ și izolarea cu token, 401 vs 403
│           ├── test_password_api.py # schimbarea parolei: web (sesiune păstrată, altele închise, CSRF), mobil
│           │                       #   (token nou, cel vechi respins), parolă greșită / slabă, neautentificat
│           ├── test_models.py     # rolul implicit, superuser fără rol, is_admin, id UUID
│           └── test_validators.py # mesajul de parolă în română
├── frontend/                      # Aplicația React + TypeScript (Vite)
│   ├── index.html                 # Pagina HTML unică (<div id="root">); favicon SVG + PNG 32, apple-touch-icon, theme-color
│   ├── vite.config.ts             # Plugin React + proxy /api → http://127.0.0.1:8000 (changeOrigin: false)
│   ├── package.json               # Dependențe + scripturi: dev, build, lint, format, format:check
│   ├── eslint.config.js           # ESLint (recommended, TypeScript, react-hooks) + eslint-config-prettier
│   ├── .prettierrc.json           # Stil: ghilimele simple, fără punct și virgulă
│   ├── tsconfig*.json             # Configurare TypeScript
│   ├── public/                    # favicon.svg (logo-ul), favicon-32.png, apple-touch-icon.png (180)
│   └── src/
│       ├── main.tsx               # Punctul de intrare: fontul Manrope, index.css, <App /> în StrictMode
│       ├── App.tsx                # AuthProvider + rutele: RedirectIfAuthenticated → /login, /signup;
│       │                          #   RequireAuth → RequireNoRole → /start;
│       │                          #   RequireAuth → RequireRole → Layout → /, /status, /expenses, /incomes, /account, *;
│       │                          #   în Layout, RequireRole role="admin" → /settings, cu copiii
│       │                          #   nomenclatoare/<NOMENCLATORS>, template-uri, rapoarte (index → redirect)
│       ├── index.css              # Variabilele de design (culori, inclusiv info/warm, rază, font) + stiluri globale
│       ├── auth/
│       │   ├── AuthContext.ts     # Contextul: user, isLoading, login(), logout(), refreshUser()
│       │   ├── AuthProvider.tsx   # La pornire: cookie CSRF + /me/; ține userul curent
│       │   ├── useAuth.ts         # Hook-ul prin care componentele citesc contextul
│       │   ├── RequireAuth.tsx    # Paznic: nelogat → /login (ține minte pagina cerută în state.from)
│       │   ├── RedirectIfAuthenticated.tsx  # Paznic: logat → state.from sau /
│       │   ├── RequireRole.tsx    # Paznic: logat fără rol → /start; cu `role`, alt rol → /
│       │   └── RequireNoRole.tsx  # Paznic: logat cu rol → /
│       ├── components/
│       │   ├── Layout/            # Antetul (logo + numele gospodăriei, meniu Acasă, Cheltuieli, Venituri + Setări sistem pentru admin,
│       │   │                      #   rol + nume ca link spre /account, Ieșire) + <Outlet />
│       │   ├── Modal/             # <dialog> nativ: se deschide la afișare; Esc / click pe fundal → onClose;
│       │   │                      #   `actions` opțional, în dreapta titlului (header-ul face wrap pe ecran îngust);
│       │   │                      #   focusul inițial pe elementul cu data-autofocus, dacă există;
│       │   │                      #   size="wide" (560px) / "large" (640px); conținutul derulează în interior
│       │   │                      #   (colțurile rămân rotunjite); Escape-ul unui modal deschis peste el e ignorat
│       │   ├── PageLoader/        # „Se încarcă...” cât timp se verifică sesiunea
│       │   ├── AuthLayout/        # Cadrul paginilor de autentificare (panou de brand cu Logo + formular)
│       │   ├── Logo/              # Logo-ul aplicației (portofel sub acoperiș auriu, fundal verde), SVG inline cu `size`
│       │   ├── MobileAppNotice/   # Anunțul aplicației Android (dreapta jos; pe ecran îngust, la finalul paginii): link spre
│       │   │                      #   ultimul GitHub Release; închiderea se reține în localStorage
│       │   ├── PasswordField/     # Câmp de parolă (aspectul TextField) cu ochiul care arată / ascunde textul
│       │   ├── Avatar/            # Cerc cu inițiala (sau poza, prin imageUrl), culoare după nume, tooltip cu numele
│       │   ├── Button/            # Buton primary / secondary / danger (CSS Module)
│       │   ├── Select/            # Dropdown propriu (combobox + listbox): etichetă, listă stilizată,
│       │   │                      #   tastatură (săgeți, Home/End, Enter, Esc), închidere la click în afară;
│       │   │                      #   placeholder, mesaj de eroare, autoFocus (prin data-autofocus);
│       │   │                      #   hideLabel (eticheta doar pentru cititoarele de ecran), size="small"
│       │   └── TextField/         # Etichetă + input + mesaj de eroare (CSS Module)
│       ├── categories/
│       │   └── CategoryModal.tsx  # Modalul de adăugare / editare: denumire (+ bifa „Activă” la editare)
│       │                          #   → createCategory() / updateCategory() → onSaved(categoria)
│       ├── subcategories/
│       │   └── SubcategoryModal.tsx # Modalul subcategoriei (primește categoryId); stilurile din
│       │                            #   categories/CategoryModal.module.css
│       ├── income_sources/
│       │   └── IncomeSourceModal.tsx # Modalul sursei de venit (denumire + „Activă” la editare); stilurile din
│       │                             #   categories/CategoryModal.module.css
│       ├── entry_templates/
│       │   ├── EntryTemplateModal.tsx # Adăugare / editare: nume + câmpurile tipului (cheltuială: categorie →
│       │   │                      #   subcategorie, magazin; venit: sursă de venit), sumă, notă; fără persoană; toate
│       │   │                      #   opționale („- Necompletat -” = ''); tipul vine din prop la adăugare și nu se
│       │   │                      #   schimbă la editare; câmpurile celuilalt tip se trimit goale → onSaved(template)
│       │   ├── DeleteEntryTemplateModal.tsx # Confirmarea ștergerii definitive → deleteEntryTemplate() → onDeleted()
│       │   ├── TemplatePicker.tsx # Dropdown-ul „Alege un template” (Select mic, fără etichetă vizibilă) din
│       │   │                      #   header-ul modalurilor de adăugare; template-urile tipului dat; nu apare dacă
│       │   │                      #   nu există (sau nu se încarcă) → onPick(template)
│       │   ├── options.ts         # availableValue() — valoarea din template doar dacă e printre opțiunile formularului
│       │   ├── EntryTemplateModal.module.css
│       │   └── TemplatePicker.module.css
│       ├── expenses/
│       │   ├── ExpenseModal.tsx   # Adăugare / editare (size="large"): dată (implicit azi), categorie → subcategoriile ei, persoană
│       │   │                      #   (implicit userul curent), magazin, notă, link bon (opțional), sumă cu virgulă (trimisă cu punct);
│       │   │                      #   bifa „Alții îmi datorează o parte” → DebtRows (la editare: datoriile deschise);
│       │   │                      #   fără bifă trimite debts: []; opțiunile active + valoarea curentă la editare;
│       │   │                      #   erori pe câmp și pe rândurile datoriilor → onSaved(); la adăugare,
│       │   │                      #   TemplatePicker în header: template-ul înlocuiește categoria, subcategoria,
│       │   │                      #   suma, magazinul și nota; data, persoana și datoriile rămân
│       │   ├── DebtRows.tsx       # Rândurile datoriilor: membru (fără plătitor) sau „Altcineva” + nume, sumă, ștergere;
│       │   │                      #   „+ Adaugă persoană”
│       │   ├── debts.ts           # Rândul din formular ↔ datoria din API (toDebtRow, toDebtInput), erorile
│       │   │                      #   datoriilor (getDebtErrors: pe listă sau pe rând, după index)
│       │   ├── amount.ts          # toDisplayAmount() / toApiAmount() — suma cu virgulă în formular, cu punct în API
│       │   ├── DebtBadge.tsx      # Eticheta „Datorie” de lângă sumă (doar cu datorii deschise); tooltip cu cine și cât
│       │   ├── OpenDebtsModal.tsx # Popup-ul „Datorii deschise” (size="wide"): datoriile din toate lunile, cu
│       │   │                      #   „Întoarce” și anulare, ✕ în colțul din dreapta sus pentru închidere; după fiecare acțiune se reîncarcă și anunță pagina (onChanged)
│       │   ├── SettleDebtModal.tsx # Confirmarea întoarcerii: suma precompletată, modificabilă (parțial → restul
│       │   │                       #   rămâne deschis), data (azi) → settleDebt()
│       │   ├── SortHeader.tsx     # Capul unei coloane sortabile (buton + aria-sort): desc, apoi asc
│       │   ├── CancelDebtModal.tsx # Confirmarea anulării (cheltuiala rămâne neschimbată) → cancelDebt()
│       │   ├── DeleteExpenseModal.tsx # Confirmarea ștergerii (sumă, dată, categorie) → deleteExpense() → onDeleted()
│       │   ├── ExpenseModal.module.css # Stiluri comune modalurilor cheltuielii și ale datoriilor
│       │   ├── DebtBadge.module.css
│       │   └── OpenDebtsModal.module.css
│       ├── incomes/
│       │   ├── IncomeModal.tsx    # Adăugare / editare: dată (implicit azi), sursă de venit, persoană (implicit
│       │   │                      #   userul curent), notă, sumă cu virgulă (trimisă cu punct); opțiunile active
│       │   │                      #   + valoarea curentă la editare; erori pe câmp → onSaved(); la adăugare,
│       │   │                      #   TemplatePicker în header: template-ul înlocuiește sursa, suma și nota
│       │   ├── DeleteIncomeModal.tsx # Confirmarea ștergerii (sumă, dată, sursă) → deleteIncome() → onDeleted()
│       │   └── IncomeModal.module.css # Stiluri comune celor două modale
│       ├── savings/               # Economiile (doar admin), deschise din pagina Venituri
│       │   ├── SavingsModal.tsx   # Popup-ul „Economii” (size="wide"): soldul, totalul depunerilor și al
│       │   │                      #   retragerilor, lista operațiunilor (avatar, tip, dată, sumă +/− colorată,
│       │   │                      #   notă, editare, ștergere); nota se deschide sub rând la cerere, ca la
│       │   │                      #   Cheltuieli; deschide modalurile de mai jos peste el, apoi reîncarcă
│       │   │                      #   lista (reloadKey)
│       │   ├── SavingsEntryModal.tsx # Adăugare / editare: tip Depunere / Retragere (butoane radio stilizate ca
│       │   │                      #   pastile), sumă fără semn (semnul se pune la trimitere), dată, persoană,
│       │   │                      #   notă; eroarea de sold negativ apare sub Sumă → onSaved()
│       │   ├── DeleteSavingsEntryModal.tsx # Confirmarea ștergerii; afișează refuzul când soldul ar deveni negativ
│       │   ├── amount.ts          # isWithdrawal(), absoluteAmount() — lucrul cu suma cu semn
│       │   └── SavingsModal.module.css # Stiluri comune celor trei componente
│       ├── households/
│       │   ├── CreateHouseholdModal.tsx # Modalul de creare: nume → createHousehold() → refreshUser()
│       │   ├── JoinHouseholdModal.tsx   # Modalul de alăturare: cod (majuscule) → joinHousehold() → refreshUser()
│       │   ├── RenameHouseholdModal.tsx # Redenumirea gospodăriei: nume → renameHousehold() → onSaved(gospodăria)
│       │   ├── MakeAdminModal.tsx       # Confirmarea promovării unui membru → makeAdmin() → onSaved(membrul)
│       │   ├── LeaveHouseholdModal.tsx  # Confirmarea ieșirii (datele rămân) → leaveHousehold(); refuzul serverului
│       │   │                            #   (ultimul membru / singurul admin) în modal
│       │   └── HouseholdForm.module.css # Stiluri comune formularelor și modalurilor de gospodărie
│       ├── account/
│       │   ├── ChangePasswordForm.tsx   # Parola actuală, nouă, confirmarea (PasswordField, fiecare cu ochiul lui;
│       │   │                            #   „Parolele nu coincid.” local); erorile serverului
│       │   │                            #   sub câmpuri; mesaj de succes
│       │   └── AccountPage.module.css   # Stilurile paginii „Contul meu”
│       ├── pages/
│       │   ├── AccountPage.tsx    # „Contul meu”: datele contului, „Schimbă parola” și linkul aplicației Android
│       │   ├── HomePage.tsx       # Acasă: data, „Bună ziua, {username}”, acțiuni rapide (cheltuială → /expenses,
│       │   │                      #   venit → /incomes, Setări sistem pentru admin), bloc gol pentru rapoarte,
│       │   │                      #   anunțul MobileAppNotice
│       │   ├── ExpensesPage.tsx   # Cheltuieli: filtrele și sortarea în URL (?month, ?category, ?person, ?sort), luna cu săgeți,
│       │   │                      #   tabel cu lățimi fixe (avatarul persoanei, dată sortabilă, categorie / subcategorie,
│       │   │                      #   magazin, sumă sortabilă, acțiuni) cu total și numărul cheltuielilor („5 cheltuieli”); lângă magazin, eticheta „Bon” deschide
│       │   │                      #   linkul bonului în tab nou (noopener noreferrer); lângă sumă, eticheta „Datorie”
│       │   │                      #   (DebtBadge); nota se deschide sub rând la cerere;
│       │   │                      #   ExpenseModal / DeleteExpenseModal, apoi lista se reîncarcă (reloadKey);
│       │   │                      #   butonul „Datorii deschise” (cu bulina open_debts_count) deschide OpenDebtsModal
│       │   ├── IncomesPage.tsx    # Venituri: filtrele în URL (?month, ?person), luna cu săgeți, tabel (avatarul
│       │   │                      #   persoanei, dată, sursă, sumă, acțiuni) cu total; nota se deschide sub rând;
│       │   │                      #   IncomeModal / DeleteIncomeModal, apoi lista se reîncarcă (reloadKey);
│       │   │                      #   butonul „Economii” (doar admin) deschide SavingsModal
│       │   ├── StartPage.tsx      # Creează o gospodărie / alătură-te uneia (câte un modal); doar fără rol
│       │   ├── SettingsPage.tsx   # Layout Setări sistem: titlu, tab-uri, <Outlet />
│       │   ├── settings/
│       │   │   ├── nomenclators.ts        # NOMENCLATORS: Categorii, Subcategorii, Surse de venit, Gospodărie
│       │   │   ├── NomenclatorsPage.tsx   # Layout: meniul lateral al nomenclatoarelor + <Outlet />
│       │   │   ├── CategoriesSection.tsx  # Categorii: fetchCategories(); încărcare / eroare / listă goală;
│       │   │   │                          #   tabel (denumire, stare); CategoryModal pentru adăugare / editare
│       │   │   ├── SubcategoriesSection.tsx # Subcategorii: Select cu categoriile active + butonul de adăugare;
│       │   │   │                          #   subcategoriile categoriei alese (tabel, aceleași stări);
│       │   │   │                          #   SubcategoryModal; stilurile cardului din CategoriesSection.module.css
│       │   │   ├── IncomeSourcesSection.tsx # Surse de venit: fetchIncomeSources(); aceleași stări și tabel ca
│       │   │   │                          #   la Categorii; IncomeSourceModal; stilurile din CategoriesSection.module.css
│       │   │   ├── HouseholdSection.tsx   # Gospodărie: fetchCurrentHousehold(); numele ca titlu + Redenumește
│       │   │   │                          #   (RenameHouseholdModal, apoi refreshUser() pentru antet), codul de
│       │   │   │                          #   invitație + Copiază, tabelul membrilor (utilizator, rol) cu
│       │   │   │                          #   „Fă administrator” la membrii cu rolul user (MakeAdminModal);
│       │   │   │                          #   butonul „Ieși din gospodărie” la final, aliniat la dreapta (LeaveHouseholdModal → refreshUser() → /start);
│       │   │   │                          #   stilurile din CategoriesSection.module.css + HouseholdSection.module.css
│       │   │   ├── TemplatesSection.tsx   # Template-uri: comutator Cheltuieli / Venituri (fetchEntryTemplates(kind));
│       │   │   │                          #   încărcare / eroare / listă goală; carduri (nume, câmpurile completate,
│       │   │   │                          #   „—” / „se completează” la cele goale) cu Editează și ștergere;
│       │   │   │                          #   „Template nou” → EntryTemplateModal de tipul ales; DeleteEntryTemplateModal
│       │   │   └── ComingSoonSection.tsx  # Secțiune temporară: titlu, descriere, „În curând”
│       │   ├── LoginPage.tsx      # Formular login; mesaj după signup; redirecționarea o face paznicul
│       │   ├── SignupPage.tsx     # Formular signup (utilizator, parolă, confirmare); redirect la /login
│       │   ├── AuthPage.module.css # Stiluri comune formularelor (form, alerte)
│       │   ├── StatusPage.tsx     # Apelează fetchHealth(); stări loading / ok / error
│       │   └── NotFoundPage.tsx
│       ├── utils/
│       │   ├── format.ts          # formatAmount() („1.234,50 lei”), formatDate() — Intl, ro-RO;
│       │   │                      #   formatExpenseCount() („1 cheltuială”, „5 cheltuieli”, „20 de cheltuieli”)
│       │   ├── mobileApp.ts       # MOBILE_APP_URL: linkul de descărcare a aplicației Android (ultimul GitHub Release)
│       │   └── months.ts          # Luni ca text 'YYYY-MM': currentMonth(), today(), shiftMonth(), monthRange(),
│       │                          #   formatMonth(), isValidMonth()
│       └── api/
│           ├── client.ts          # apiFetch() (JSON, CSRF, ApiError), getErrorMessage()
│           ├── auth.ts            # csrf, signup, login, logout, changePassword(), fetchCurrentUser + tipurile User,
│           │                      #   PasswordChange
│           ├── households.ts      # createHousehold(), joinHousehold(), fetchCurrentHousehold(),
│           │                      #   renameHousehold(), makeAdmin(), leaveHousehold() + tipurile Household,
│           │                      #   HouseholdDetails, HouseholdMember
│           ├── categories.ts      # fetchCategories(), createCategory(), updateCategory() + tipul Category
│           ├── subcategories.ts   # fetchSubcategories(), createSubcategory(), updateSubcategory() + tipul Subcategory
│           ├── income_sources.ts  # fetchIncomeSources(), createIncomeSource(), updateIncomeSource() + tipul IncomeSource
│           ├── expenses.ts        # fetchExpenses(filtre), createExpense(), updateExpense(), deleteExpense(),
│           │                      #   fetchOpenDebts(), settleDebt(), cancelDebt() + tipurile
│           │                      #   Expense, ExpenseList, ExpenseFilters, ExpenseOrdering, ExpenseInput, SettleDebtInput
│           ├── incomes.ts         # fetchIncomes(filtre), createIncome(), updateIncome(), deleteIncome() + tipurile
│           │                      #   Income, IncomeList, IncomeFilters, IncomeInput
│           ├── savings.ts         # fetchSavingsEntries(), createSavingsEntry(), updateSavingsEntry(),
│           │                      #   deleteSavingsEntry() + tipurile SavingsEntry, SavingsEntryList, SavingsEntryInput
│           ├── entry_templates.ts # fetchEntryTemplates(kind?), createEntryTemplate(), updateEntryTemplate() (fără kind),
│           │                      #   deleteEntryTemplate() + tipurile EntryTemplateKind, EntryTemplate, EntryTemplateInput
│           └── health.ts          # fetchHealth() + tipul HealthResponse
├── mobile/                        # Aplicația mobilă Android (Flutter) — felia 0: login, shell cu tab-uri, Acasă
│   ├── pubspec.yaml               # Pachetul `our_money`; dependențe: flutter_riverpod, go_router, dio,
│   │                              #   flutter_secure_storage, logging, intl, flutter_localizations, material_ui,
│   │                              #   url_launcher (deschiderea linkului bonului în browser);
│   │                              #   fontul Manrope (400, 500, 600, 700, 800)
│   ├── pubspec.lock               # Versiunile exacte (în git)
│   ├── analysis_options.yaml      # flutter_lints
│   ├── lib/
│   │   ├── main.dart              # Pornirea: setupLogging(), log cu adresa API, ProviderScope → OurMoneyApp
│   │   ├── app.dart               # MaterialApp.router: tema, limba română, routerConfig din routerProvider
│   │   ├── routes.dart            # Routes: adresele ecranelor (/splash, /login, /finish-on-web, /home, /expenses,
│   │   │                          #   /expense/new, /expense/edit, /incomes, /income/new, /income/edit, /debts,
│   │   │                          #   /savings, /saving/new, /saving/edit, /more, /account/password) — importat de
│   │   │                          #   ecrane fără tot router-ul
│   │   ├── router.dart            # routerProvider (GoRouter): /splash, /login, /finish-on-web; StatefulShellRoute.indexedStack
│   │   │                          #   cu AppShell și ramurile /home, /expenses, /incomes, /more (fiecare tab își păstrează
│   │   │                          #   starea); formularele /expense/… și /income/… (elementul prin `extra`, altfel → lista)
│   │   │                          #   și /debts, /savings, /saving/… peste tab-uri; savingsRedirect() — funcție pură:
│   │   │                          #   un non-admin pe rutele economiilor → /incomes
│   │   │                          #   peste tab-uri; resolveRedirect() — funcție pură, testată; refreshListenable
│   │   │                          #   legat de authControllerProvider; log FINE pentru fiecare redirect
│   │   ├── core/
│   │   │   ├── config.dart        # AppConfig: apiBaseUrl (--dart-define API_BASE_URL; altfel https://our--money.vercel.app
│   │   │   │                      #   în release și http://10.0.2.2:8000 în debug), apiPrefix /api/v1/
│   │   │   ├── logging.dart       # setupLogging(): toate nivelurile în debug, INFO+ în release; fără secrete în loguri
│   │   │   ├── theme.dart         # AppColors (culorile web-ului), appRadius, buildAppTheme() (Material 3, Manrope)
│   │   │   ├── open_link.dart     # openExternalLink(): deschide un link http(s) în browser, mesaj dacă nu se poate;
│   │   │   │                      #   adresa nu se scrie în log
│   │   │   ├── state/
│   │   │   │   └── selected_month.dart # SelectedMonth / selectedMonthProvider: luna comună a tab-urilor pe lună
│   │   │   ├── forms/
│   │   │   │   └── validators.dart # validateRequiredText / Choice, validateAmount, validateLink (mesajele backend-ului),
│   │   │   │                       #   serverFieldError(), bannerMessage(error, câmpurileFormularului)
│   │   │   ├── widgets/
│   │   │   │   ├── month_header.dart  # MonthHeader: ‹ Decembrie 2026 ›, legat de selectedMonthProvider
│   │   │   │   ├── total_card.dart    # TotalCard: eticheta, suma, numărul de elemente
│   │   │   │   ├── status_views.dart  # ErrorView („Reîncearcă”), EmptyView, DayHeader, DayCard, groupByDay()
│   │   │   │   ├── password_field.dart # PasswordFormField: câmp de parolă cu propriul ochi (arată / ascunde)
│   │   │   │   └── form_parts.dart    # ChoiceOption, ChoiceField (dropdown), DateField + pickFormDate(), ErrorBanner,
│   │   │   │                          #   InfoNote, SaveButton, confirmAction() (dialog generic) / confirmDelete()
│   │   │   ├── format/
│   │   │   │   ├── text.dart      # capitalize() pentru titluri
│   │   │   │   ├── money.dart     # Sume ca text, fără double: formatAmount() („1.234,50 lei”), parseAmountInput(),
│   │   │   │   │                  #   toInputAmount(), formatExpenseCount() / formatIncomeCount() („20 de venituri”),
│   │   │   │   │                  #   amountToCents() (bani întregi, pentru comparații fără double)
│   │   │   │   └── months.dart    # YearMonth (shift, firstDay / lastDay, contains); formatYearMonth(), formatDayHeader(),
│   │   │   │                      #   formatShortDate(), formatApiDate() / parseApiDate()
│   │   │   ├── api/
│   │   │   │   ├── api_client.dart    # apiClientProvider: Dio cu baseUrl, timeouts, JSON; interceptor care pune
│   │   │   │   │                      #   `Authorization: Token <cheie>` și loghează metodă, cale, status, durată
│   │   │   │   │                      #   (FINE succes, WARNING 4xx, SEVERE 5xx / rețea), fără headere sau corp;
│   │   │   │   │                      #   la 401 / 403 în afara căilor `auth/` cheamă onAuthRejectedProvider
│   │   │   │   │                      #   (legat în main.dart de AuthController.handleAuthError())
│   │   │   │   ├── send.dart          # sendRequest(): DioException → ApiException, folosit de toate clasele *Api
│   │   │   │   └── api_exception.dart # ApiException (mesaj, statusCode, fieldErrors, data, isUnauthorized) din erorile
│   │   │   │                          #   DRF {"detail"} / pe câmpuri / non_field_errors și din erorile de rețea;
│   │   │   │                          #   fieldErrors = doar listele de texte, `data` = corpul brut (erori pe rânduri)
│   │   │   └── storage/
│   │   │       └── token_storage.dart # TokenStorage (read / save / clear) peste flutter_secure_storage; tokenStorageProvider
│   │   └── features/
│   │       ├── auth/
│   │       │   ├── data/
│   │       │   │   ├── user.dart      # User (id, username, email, firstName, lastName, role?, household?; hasRole,
│   │       │   │   │                  #   isAdmin, displayName) și Household (id, name, inviteCode?) cu fromJson
│   │       │   │   └── auth_api.dart  # AuthApi: login() → (token, user), logout(), changePassword() → token nou, fetchMe(); authApiProvider
│   │       │   ├── application/
│   │       │   │   └── auth_controller.dart # AuthController (AsyncNotifier<User?>): build() verifică token-ul salvat
│   │       │   │                            #   (401/403 → șterge token-ul; rețea → eroare, token păstrat), login(),
│   │       │   │                            #   logout() (best-effort pe server, mereu local), handleAuthError()
│   │       │   │                            #   (re-verifică /auth/me/ înainte de logout); fără retry automat
│   │       │   └── presentation/
│   │       │       ├── splash_screen.dart       # încărcarea la pornire; la eroare mesajul + „Reîncearcă” (invalidate)
│   │       │       ├── login_screen.dart        # formular cu validare locală, parolă afișare / ascundere, „Intră” cu
│   │       │       │                            #   încărcare; erorile ApiException deasupra formularului / sub câmpuri
│   │       │       └── finish_on_web_screen.dart # cont fără gospodărie: mesaj, „Reîncearcă” (re-verifică me/), „Ieși”
│   │       ├── expenses/
│   │       │   ├── data/
│   │       │   │   ├── expense.dart       # Expense (suma ca text, debts, openDebts / hasOpenDebts), ExpenseDebt (membru sau
│   │       │   │   │                      #   nume, sumă, open / settled / canceled), ExpenseList (total, count,
│   │       │   │   │                      #   openDebtsCount), DebtInput, ExpenseInput (debts = lista completă a
│   │       │   │   │                      #   datoriilor deschise, sau null = netrimisă)
│   │       │   │   └── expenses_api.dart  # ExpensesApi: fetchMonth(YearMonth), create, update (PATCH), delete
│   │       │   ├── application/
│   │       │   │   └── expenses_providers.dart # monthExpensesProvider (family pe lună,
│   │       │   │                               #   autoDispose, fără retry), ExpenseActions.save / delete (invalidează
│   │       │   │                               #   listele și selectează luna cheltuielii)
│   │       │   └── presentation/
│   │       │       ├── expenses_screen.dart    # tab-ul Cheltuieli: antet cu luna (‹ ›), butonul „Datorii deschise” (cu
│   │       │       │                           #   numărul lor), total + număr, rânduri pe zile
│   │       │       │                           #   (nota pe max. 2 rânduri, eticheta „Bon” care deschide linkul, iconiță
│   │       │       │                           #   la datorii deschise), tragere pentru reîncărcare, stări
│   │       │       │                           #   încărcare / eroare („Reîncearcă”) / gol, buton „+”
│   │       │       ├── expense_form_screen.dart # adăugare / editare: dată, categorie, subcategorie (depinde de categorie),
│   │       │       │                           #   persoană (implicit userul), magazin, notă, link, sumă; active + valoarea
│   │       │       │                           #   curentă la editare; buton „Deschide bonul” lângă link; secțiunea de
│   │       │       │                           #   datorii; ștergere cu confirmare
│   │       │       ├── debt_rows.dart          # DebtRowState (rând cu controlere, toInput) + DebtRowsSection: bifa „Alții îmi
│   │       │       │                           #   datorează o parte”, rânduri membru / „Altcineva” + nume / sumă, ✕, „+ Adaugă
│   │       │       │                           #   persoană”, erorile pe rânduri și pe listă
│   │       │       ├── expense_form_logic.dart # expenseFormFields — câmpurile cu loc pe ecran (restul erorilor merg în bandă)
│   │       │       └── debt_errors.dart        # DebtErrors + parseDebtErrors(): erorile `debts` pe listă sau pe rânduri
│   │       ├── debts/
│   │       │   ├── data/
│   │       │   │   ├── open_debt.dart     # OpenDebt (datornic membru / din afară, sumă, cheltuiala: dată, magazin, sumă, plătitor)
│   │       │   │   └── debts_api.dart     # DebtsApi: fetchOpen (expenses/debts/), settle (sumă + dată), cancel
│   │       │   ├── application/
│   │       │   │   └── debts_providers.dart # openDebtsProvider (autoDispose, fără retry), DebtActions.settle / cancel
│   │       │   │                            #   (invalidează datoriile, cheltuielile și veniturile; luna nu se schimbă)
│   │       │   └── presentation/
│   │       │       ├── open_debts_screen.dart # „Datorii deschise”: „X îi datorează lui Y”, dată · magazin · din suma, suma,
│   │       │       │                          #   „Întoarce” și ✕ (anulare cu confirmAction), reîncărcare, gol / eroare
│   │       │       └── settle_debt_sheet.dart # foaia „Datorie întoarsă”: suma (implicit toată, ≤ datoria în bani
│   │       │                                  #   întregi — validateSettleAmount), data (implicit azi), Renunță / Confirmă
│   │       ├── incomes/
│   │       │   ├── data/
│   │       │   │   ├── income.dart        # Income (suma ca text), IncomeList (total, count), IncomeInput
│   │       │   │   └── incomes_api.dart   # IncomesApi: fetchMonth(YearMonth), create, update (PATCH), delete
│   │       │   ├── application/
│   │       │   │   └── incomes_providers.dart # monthIncomesProvider (family pe lună, autoDispose, fără retry),
│   │       │   │                              #   IncomeActions.save / delete (invalidează și selectează luna comună)
│   │       │   └── presentation/
│   │       │       ├── incomes_screen.dart    # tab-ul Venituri: MonthHeader, butonul „Economii” (doar admin), TotalCard,
│   │       │       │                          #   rânduri pe zile (sursa,
│   │       │       │                          #   persoana, nota, suma cu „+” verde), reîncărcare, stări, buton „+”
│   │       │       ├── income_form_screen.dart # adăugare / editare: dată, sursă (active + curenta), persoană
│   │       │       │                          #   (implicit userul), notă, sumă; ștergere cu confirmarea web-ului
│   │       │       └── income_form_logic.dart # incomeFormFields
│   │       ├── lookups/
│   │       │   ├── data/                  # lookups.dart (Category, Subcategory, IncomeSource, Member) + lookups_api.dart
│   │       │   │                          #   (categories/, categories/<id>/subcategories/, income-sources/,
│   │       │   │                          #   households/current/ → membri)
│   │       │   └── application/           # lookups_providers.dart: categoriesProvider, subcategoriesProvider,
│   │       │                              #   incomeSourcesProvider, membersProvider
│   │       ├── account/
│   │       │   ├── data/account_api.dart  # AccountApi.leaveHousehold() (households/leave/)
│   │       │   ├── application/account_actions.dart # AccountActions.leaveHousehold() → invalidează authControllerProvider
│   │       │   │                          #   (fără rol → „Finalizează pe site”)
│   │       │   └── presentation/
│   │       │       ├── more_screen.dart   # tab-ul „Mai mult”: cardul contului (nume, utilizator, gospodăria · rolul);
│   │       │       │                      #   „Schimbă parola”, „Ieși din gospodărie” (confirmAction; refuzul serverului ca
│   │       │       │                      #   SnackBar), „Ieși din cont” (confirmare → logout)
│   │       │       └── change_password_screen.dart # parola actuală / nouă / confirmarea (PasswordFormField, ochi pe fiecare,
│   │       │                                       #   validatePasswordConfirmation), erorile serverului, SnackBar + înapoi
│   │       ├── savings/                   # Economiile (doar admin)
│   │       │   ├── data/
│   │       │   │   ├── savings_entry.dart # SavingsEntry (sumă cu semn: > 0 depunere, < 0 retragere; kind, absoluteAmount),
│   │       │   │   │                      #   SavingsOverview (operațiuni, sold, depuneri, retrageri), SavingsKind,
│   │       │   │   │                      #   signedAmount() (semnul din tip, pe text), SavingsEntryInput
│   │       │   │   └── savings_api.dart   # SavingsApi: fetch (savings/), create, update (PATCH), delete
│   │       │   ├── application/
│   │       │   │   └── savings_providers.dart # savingsProvider (autoDispose, fără retry), SavingsActions.save / delete
│   │       │   │                              #   (reîncarcă doar economiile)
│   │       │   └── presentation/
│   │       │       ├── savings_screen.dart    # „Economii”: „Sold economii”, „Depuneri X · Retrageri Y”, „Operațiuni” (tip,
│   │       │       │                          #   dată · persoană, notă, suma + verde / − roșu), reîncărcare, gol, „+”
│   │       │       ├── savings_entry_form_screen.dart # „Operațiune nouă” / „Editează operațiunea”: SegmentedButton Depunere /
│   │       │       │                          #   Retragere (din semn la editare), sumă fără semn, dată, persoană, notă;
│   │       │       │                          #   ștergere cu textul web-ului
│   │       │       └── savings_form_logic.dart # savingsFormFields
│   │       ├── home/
│   │       │   └── presentation/
│   │       │       ├── home_screen.dart     # Acasă: data, „Bună ziua, …”, gospodăria, „Adaugă cheltuială” și
│   │       │       │                        #   „Adaugă venit” (deschid formularele), „Ieși”
│   │       │       └── home_format.dart     # formatHomeDate() („miercuri, 23 decembrie”), homeIntro() (admin / user)
│   │       └── shell/
│   │           └── app_shell.dart           # Scaffold cu NavigationBar legat de StatefulNavigationShell: Acasă,
│   │                                        #   Cheltuieli, Venituri, Mai mult (goBranch)
│   ├── test/                      # Teste Flutter: user, api_exception, redirect, auth_controller (cu fake-uri), home_format,
│   │                              #   money, months, expense, expenses_providers (API fals), api_client_auth (adaptor HTTP fals),
│   │                              #   validators, expenses_screens (teste de widget: listă, formular, ștergere),
│   │                              #   income, incomes_providers (luna comună), incomes_screens (teste de widget),
│   │                              #   open_debt, debt_errors, debts_providers, open_debts_screen (widget),
│   │                              #   savings_entry, savings_providers, savings_screens (widget), account (Mai mult,
│   │                              #   schimbarea parolei, ieșirea)
│   ├── assets/fonts/              # Manrope-{Regular,Medium,SemiBold,Bold,ExtraBold}.ttf + OFL.txt
│   └── android/
│       ├── key.properties.example # Modelul pentru key.properties (keystore-ul de release + parolele; fișierul real e ignorat)
│       ├── app/build.gradle.kts   # applicationId com.ourmoney.our_money; minSdk / targetSdk / ndkVersion din Flutter;
│       │                          #   semnarea release din key.properties (fără el: cheia de debug)
│       └── app/src/
│           ├── main/AndroidManifest.xml   # INTERNET (singura permisiune); android:label „Our Money”; <queries> pentru
│           │                              #   VIEW http / https (url_launcher)
│           ├── main/res/mipmap-*/         # ic_launcher.png (logo-ul, 48–192 px) + ic_launcher_foreground.png (portofelul cu
│           │                              #   acoperiș, 108–432 px); mipmap-anydpi-v26/ic_launcher.xml = icon adaptiv
│           │                              #   (fundal @color/ic_launcher_background #0E6B5C + foreground)
│           └── debug/AndroidManifest.xml  # INTERNET + usesCleartextTraffic="true" — doar în debug
├── .github/workflows/deploy.yml   # GitHub Actions: la push pe main → migrări pe Neon + publicare pe Vercel
├── .ai-factory/                   # Context AI Factory (descriere, arhitectură, reguli, roadmap)
├── .claude/                       # Skill-uri și agenți Claude Code
├── .env.example                   # Variabilele de mediu necesare (fără valori reale)
├── requirements.txt               # Include ourmoney/requirements.txt + uneltele de dezvoltare (pytest, ruff)
├── vercel.json                    # Publicarea pe Vercel: serviciile frontend + backend, rutarea /api/, regiunea
├── .vercelignore                  # Ce nu se urcă pe Vercel (.env, .venv, node_modules, build-uri locale, mobile/)
├── pytest.ini                     # Configurare pytest-django
├── pyproject.toml                 # Configurare Ruff (lint + formatare backend)
├── .gitattributes                 # Toate fișierele text cu terminații LF (cerut de Prettier)
├── .mcp.json                      # Servere MCP: github, playwright, postgres
├── AGENTS.md
├── CLAUDE.md
└── README.md
```

## Aplicații / module curente

| Modul | Scop | Stare |
|-------|------|-------|
| `ourmoney` (pachet de configurare) | Setări, rutare, entry points ASGI/WSGI | Setări din `.env`, DRF configurat |
| `core` | Funcționalități comune întregului proiect | Doar endpoint-ul de health; fără modele (deci fără `models.py`, `admin.py`, `migrations/`) |
| `users` | Modelul de utilizator și autentificarea | `User` cu `id` UUID, `role` (`admin` / `user` / gol; contul nou nu are rol) și `household` (opțional); API de sesiune |
| `households` | Gospodăriile | Modelul `Household` cu cod de invitație unic; API de creare, alăturare, citirea gospodăriei curente cu membrii, redenumire, promovare la admin; permisiunile pe gospodărie |
| `categories` | Categoriile de cheltuieli | `Category` unic per gospodărie; API de listare, adăugare, editare |
| `subcategories` | Subcategoriile categoriilor | `Subcategory` unic per categorie; API de listare și adăugare pe categorie, editare |
| `income_sources` | Sursele de venit | `IncomeSource` unic per gospodărie; API de listare, adăugare, editare |
| `expenses` | Cheltuielile și datoriile | `Expense` al gospodăriei și `ExpenseDebt` (cine datorează o parte din cheltuială); API de listare cu filtre și total, adăugare, editare, ștergere, datorii deschise, întoarcerea și anularea unei datorii — pentru orice membru |
| `incomes` | Veniturile | `Income` al gospodăriei; API de listare cu filtre (perioadă, persoană) și total, adăugare, editare, ștergere — pentru orice membru |
| `savings` | Economiile | `SavingsEntry` al gospodăriei, cu sumă cu semn (depunere / retragere); API de listare cu sold, adăugare, editare, ștergere — doar pentru admin; soldul nu poate deveni negativ |
| `entry_templates` | Template-urile | `EntryTemplate` al gospodăriei, de tip cheltuială sau venit, cu toate câmpurile de precompletare opționale; API de listare (cu filtru pe tip), adăugare, editare, ștergere — membrii citesc, doar adminul modifică |

**Gospodării:** un user face parte din cel mult o gospodărie (`User.household`, `ForeignKey`).
La ștergerea unei gospodării, membrii rămân fără gospodărie (`on_delete=SET_NULL`) și își pierd
rolul (signal-ul `pre_delete` din `households/signals.py`, care rulează la orice ștergere — model,
`queryset.delete()`, panoul tehnic).

## API curent

| Metodă | URL | Permisiune | Răspuns |
|--------|-----|------------|---------|
| GET | `/api/v1/health/` | public (`AllowAny`) | `200 {"status": "ok"}` |
| GET | `/api/v1/auth/csrf/` | public | `204`, setează cookie-ul `csrftoken` |
| POST | `/api/v1/auth/signup/` | public, cu CSRF | `201` user creat (fără rol); `400` erori de validare. Nu pornește sesiunea |
| POST | `/api/v1/auth/login/` | public, cu CSRF | `200` user + cookie `sessionid`; `400` date greșite |
| POST | `/api/v1/auth/logout/` | autentificat, cu CSRF | `204` |
| GET | `/api/v1/auth/me/` | autentificat (sesiune sau token) | `200` userul curent; `403` fără sesiune / token |
| POST | `/api/v1/auth/token/login/` | public, fără CSRF (client mobil) | `200 {token, user}` — același token la fiecare login; `400` date greșite. Nu creează sesiune |
| POST | `/api/v1/auth/token/logout/` | doar token | `204`, token-ul e șters; `401` fără token valid |
| POST | `/api/v1/auth/password/` | logat (sesiune cu CSRF sau token) | corp `{current_password, new_password}`; `200 {}` pe web (sesiunea curentă rămâne, celelalte se închid) sau `200 {token}` pe mobil (token nou); token-ul mobil vechi se șterge mereu; `400` parola actuală greșită (sub `current_password`) / parola nouă invalidă (sub `new_password`); `403` neautentificat |
| POST | `/api/v1/households/` | autentificat, cu CSRF | `201 {id, name, invite_code}` — userul devine `admin` al gospodăriei; `400` nume invalid sau userul are deja gospodărie |
| GET | `/api/v1/households/current/` | membru al gospodăriei | `200 {id, name, invite_code, members: [{id, username, first_name, last_name, role}]}` — `invite_code` doar pentru admin (altfel `null`); membrii: adminii primii, apoi după username; `403` fără gospodărie |
| PATCH | `/api/v1/households/current/` | admin, cu CSRF | corp `{name}`; `200` gospodăria (aceeași formă ca la GET); `400` nume invalid (sub `name`); `403` membru |
| POST | `/api/v1/households/leave/` | membru al gospodăriei (cu CSRF pe web) | fără corp; `204`, userul rămâne fără gospodărie și fără rol (datele lui rămân în gospodărie); `400 {non_field_errors}` dacă e ultimul membru sau singurul admin; `403` fără gospodărie |
| POST | `/api/v1/households/current/members/<id>/make-admin/` | admin, cu CSRF | fără corp; `200` membrul cu `role: "admin"`; `400 {non_field_errors}` membrul este deja admin; `404` membrul altei gospodării. Rolul admin nu se poate retrage |
| POST | `/api/v1/households/join/` | autentificat, cu CSRF | corp `{invite_code}` (acceptat cu litere mici, fără cratimă, cu spații); `200 {id, name}` — userul devine `user` al gospodăriei; `400` cod invalid (sub `invite_code`) sau userul are deja gospodărie |
| GET | `/api/v1/categories/` | membru al gospodăriei | `200 [{id, name, is_active}]` — doar categoriile gospodăriei userului, după nume; `403` fără gospodărie |
| POST | `/api/v1/categories/` | admin, cu CSRF | corp `{name}`; `201 {id, name, is_active}`; `400` nume invalid sau duplicat (sub `name`); `403` membru |
| PATCH | `/api/v1/categories/<id>/` | admin, cu CSRF | corp `{name?, is_active?}`; `200` categoria; `404` categoria altei gospodării; nu există `DELETE` (categoriile se dezactivează) |
| GET | `/api/v1/categories/<id>/subcategories/` | membru al gospodăriei | `200 [{id, name, is_active}]` — subcategoriile categoriei, după nume; `404` categoria altei gospodării |
| POST | `/api/v1/categories/<id>/subcategories/` | admin, cu CSRF | corp `{name}`; `201 {id, name, is_active}`; `400` nume invalid sau duplicat în categorie (sub `name`); `404` categoria altei gospodării |
| PATCH | `/api/v1/subcategories/<id>/` | admin, cu CSRF | corp `{name?, is_active?}`; `200` subcategoria; `404` subcategoria altei gospodării; categoria nu se poate schimba; nu există `DELETE` |
| GET | `/api/v1/income-sources/` | membru al gospodăriei | `200 [{id, name, is_active}]` — doar sursele de venit ale gospodăriei, după nume; `403` fără gospodărie |
| POST | `/api/v1/income-sources/` | admin, cu CSRF | corp `{name}`; `201 {id, name, is_active}`; `400` nume invalid sau duplicat (sub `name`); `403` membru |
| PATCH | `/api/v1/income-sources/<id>/` | admin, cu CSRF | corp `{name?, is_active?}`; `200` sursa de venit; `404` sursa altei gospodării; nu există `DELETE` (se dezactivează) |
| GET | `/api/v1/expenses/` | membru al gospodăriei | parametri opționali `date_from`, `date_to` (inclusiv), `category`, `subcategory`, `person`, `ordering` (`date`, `-date`, `amount`, `-amount`; implicit cele mai noi primele); `200 {expenses: [{id, date, amount, store, note, link, person, person_name, category, category_name, subcategory, subcategory_name, debts: [{id, debtor, debtor_name, debtor_label, amount, status, settled_at}]}], total, open_debts_count}` — `open_debts_count` pe toată gospodăria, indiferent de filtre — `debts` cu tot istoricul (deschise, întoarse, anulate) — sumele ca text cu 2 zecimale, cele mai noi primele; `400` parametru invalid sau `date_to` înainte de `date_from` |
| POST | `/api/v1/expenses/` | membru, cu CSRF | corp `{date, person, category, subcategory, amount, store, note?, link?, debts?: [{debtor sau debtor_name, amount}]}`; `201` cheltuiala; `400` sumă ≤ 0, link care nu e http(s) sau are peste 1000 de caractere, persoană / categorie / subcategorie din altă gospodărie sau dezactivată, subcategorie din altă categorie; datorii: fără membru și nume sau cu ambele, membru din altă gospodărie, aceeași persoană de două ori, totalul peste suma cheltuielii, plătitorul ca datornic (erorile unui rând sub `debts.<index>`, cele de listă sub `debts`) |
| PATCH | `/api/v1/expenses/<id>/` | membru, cu CSRF | oricare dintre câmpuri; `debts` (dacă e trimis) înlocuiește datoriile deschise: rândurile cu `id` se editează, cele fără se adaugă, cele lipsă se șterg, cele închise rămân; `200` cheltuiala; categoria / subcategoria / persoana curentă se pot păstra chiar dacă sunt dezactivate sau persoana a plecat; `400` aceleași reguli ale datoriilor (verificate și când se schimbă doar suma sau persoana), `id` care nu e o datorie deschisă a cheltuielii; `404` cheltuiala altei gospodării |
| DELETE | `/api/v1/expenses/<id>/` | membru, cu CSRF | `204` (datoriile se șterg odată cu ea); `404` cheltuiala altei gospodării |
| GET | `/api/v1/expenses/debts/` | membru al gospodăriei | `200 {debts: [{id, debtor, debtor_name, debtor_label, amount, status, settled_at, expense, expense_date, expense_store, expense_amount, payer_name}]}` — doar datoriile deschise, din toate lunile, cele mai noi cheltuieli primele |
| POST | `/api/v1/expenses/debts/<id>/settle/` | membru, cu CSRF | corp `{amount, date}`; `204`; datoria devine întoarsă la `date`, cheltuiala inițială rămâne neschimbată; plătitorul primește un venit din sursa „Datorie” (creată automat dacă gospodăria nu o are; dacă există, chiar dezactivată, e refolosită), iar datornicul membru o cheltuială cu aceeași sumă, ambele la `date`; sumă mai mică → restul rămâne deschis pe un rând nou; `400` sumă ≤ 0, peste datorie (sub `amount`), dată lipsă / invalidă, datorie deja închisă (sub `non_field_errors`); `404` datoria altei gospodării |
| POST | `/api/v1/expenses/debts/<id>/cancel/` | membru, cu CSRF | `204`; datoria devine anulată, cheltuiala nu se schimbă; `400` datorie deja închisă; `404` datoria altei gospodării |
| GET | `/api/v1/incomes/` | membru al gospodăriei | parametri opționali `date_from`, `date_to` (inclusiv), `person`; `200 {incomes: [{id, date, amount, note, person, person_name, income_source, income_source_name}], total}` — sumele ca text cu 2 zecimale, cele mai noi primele; `400` parametru invalid sau `date_to` înainte de `date_from` |
| POST | `/api/v1/incomes/` | membru, cu CSRF | corp `{date, person, income_source, amount, note?}`; `201` venitul; `400` sumă ≤ 0, persoană / sursă din altă gospodărie sau sursă dezactivată |
| PATCH | `/api/v1/incomes/<id>/` | membru, cu CSRF | oricare dintre câmpuri; `200` venitul; sursa / persoana curentă se pot păstra chiar dacă sursa e dezactivată sau persoana a plecat; `404` venitul altei gospodării |
| DELETE | `/api/v1/incomes/<id>/` | membru, cu CSRF | `204`; `404` venitul altei gospodării |
| GET | `/api/v1/savings/` | admin | `200 {savings_entries: [{id, date, amount, note, person, person_name}], balance, deposits, withdrawals}` — `amount` cu semn (negativ = retragere), `withdrawals` negativ; sumele ca text cu 2 zecimale (`"0.00"` fără mișcări); cele mai noi primele; `403` membru sau fără gospodărie |
| POST | `/api/v1/savings/` | admin, cu CSRF | corp `{date, person, amount, note?}`; `201` mișcarea; `400` sumă 0, persoană din altă gospodărie sau `{amount: ["Soldul economiilor nu poate deveni negativ."]}` |
| PATCH | `/api/v1/savings/<id>/` | admin, cu CSRF | oricare dintre câmpuri; `200` mișcarea; `400` sumă 0 sau sold negativ (sub `amount`); persoana curentă se poate păstra chiar dacă a plecat; `404` mișcarea altei gospodării |
| DELETE | `/api/v1/savings/<id>/` | admin, cu CSRF | `204`; `400 {non_field_errors}` dacă soldul ar deveni negativ; `404` mișcarea altei gospodării |
| GET | `/api/v1/entry-templates/` | membru al gospodăriei | parametru opțional `kind` (`expense` / `income`); `200 [{id, kind, name, amount, note, category, category_name, subcategory, subcategory_name, store, income_source, income_source_name}]` — câmpurile necompletate `null` (sau `""` la text), suma ca text cu 2 zecimale; ordonate după nume; `400` tip necunoscut |
| POST | `/api/v1/entry-templates/` | admin, cu CSRF | corp `{kind, name, amount?, note?, category?, subcategory?, store?, income_source?}` (`""` = necompletat); `201` template-ul; `400` nume duplicat pe același tip, sumă ≤ 0, câmpuri ale celuilalt tip, subcategorie fără categorie sau din altă categorie, nomenclator din altă gospodărie sau dezactivat; `403` membru |
| PATCH | `/api/v1/entry-templates/<id>/` | admin, cu CSRF | oricare dintre câmpuri, mai puțin `kind` (ignorat — tipul nu se schimbă); `200` template-ul; aceleași reguli ca la POST; nomenclatoarele curente se pot păstra chiar dacă sunt dezactivate; `404` template-ul altei gospodării |
| DELETE | `/api/v1/entry-templates/<id>/` | admin, cu CSRF | `204` (ștergere definitivă); `404` template-ul altei gospodării |

Userul este întors ca `{id, username, email, first_name, last_name, role, household}`; `role` este
`"admin"`, `"user"` sau `null` (fără rol — în baza de date textul gol). `household` este `null` sau
`{id, name}`, plus `invite_code` doar pentru admin.

Toate rutele API sunt sub prefixul `/api/v1/`, inclus din `ourmoney/urls.py`.

## Configurare curentă

- **Variabile de mediu** (`.env` în rădăcina repo-ului, citit cu `django-environ`; model în `.env.example`):
  `SECRET_KEY` (obligatoriu), `DEBUG` (implicit `False`), `ALLOWED_HOSTS` (listă separată prin virgulă;
  local include `10.0.2.2`, adresa calculatorului văzută din emulatorul Android),
  `DATABASE_URL` (obligatoriu), `CSRF_TRUSTED_ORIGINS` (listă, implicit goală; în producție adresa site-ului),
  `LOG_LEVEL` (implicit `INFO`; local `DEBUG`).
  În producție variabilele sunt setate în proiectul Vercel, nu într-un fișier `.env`
- **HTTPS (producție):** `SECURE_PROXY_SSL_HEADER = ('HTTP_X_FORWARDED_PROTO', 'https')` — Django
  află de la proxy-ul Vercel că cererea a venit pe HTTPS; `SESSION_COOKIE_SECURE` și
  `CSRF_COOKIE_SECURE` sunt `not DEBUG` (cookie-uri doar pe HTTPS în producție, și pe HTTP local)
- **Baza de date:** PostgreSQL, configurată prin `DATABASES = {'default': env.db('DATABASE_URL')}`
- **Utilizator:** `AUTH_USER_MODEL = 'users.User'`. Rolul din aplicație este `role` și se primește
  doar din aplicație (creatorul unei gospodării devine `admin`); `createsuperuser` nu dă rol.
  `is_staff` / `is_superuser` controlează doar panoul tehnic `/admin/`, unde modelele proiectului
  nu sunt înregistrate
- **Autentificare:** `DEFAULT_AUTHENTICATION_CLASSES = [SessionAuthentication, TokenAuthentication]`.
  Web-ul: sesiune Django — cookie `sessionid` + protecție CSRF (cookie `csrftoken`, header `X-CSRFToken`);
  signup și login au `csrf_protect` explicit. Clientul mobil: token DRF (`rest_framework.authtoken`,
  header `Authorization: Token <cheie>`, fără CSRF, fără expirare, un token per user), obținut din
  `auth/token/login/` și șters de `auth/token/logout/`. **Ordinea contează:** prima clasă a unui view
  decide codul pentru anonim — sesiunea prima → 403 (pe care se bazează frontend-ul și testele);
  `TokenLogoutView`, care are doar `TokenAuthentication`, răspunde 401
- **Durata sesiunii:** expiră după o zi de inactivitate (`SESSION_COOKIE_AGE = 86400`,
  `SESSION_SAVE_EVERY_REQUEST = True` — fiecare cerere reînnoiește termenul)
- **Limbă:** `LANGUAGE_CODE = 'ro'` — mesajele de validare Django/DRF sunt în română; regula de
  lungime minimă a parolei folosește `users.validators.MinimumLengthValidator` (traducere proprie)
- **DRF:** permisiunea implicită este `IsAuthenticated` — orice endpoint nou cere autentificare,
  cu excepția celor marcate explicit `AllowAny`
- **Calitate cod backend:** Ruff (`pyproject.toml`): reguli E, F, W, I, B, UP, DJ; ghilimele simple;
  rânduri de maximum 100 de caractere; migrațiile sunt excluse
- **Teste:** pytest + pytest-django, rulate din rădăcina repo-ului; `pytest.ini` setează
  `DJANGO_SETTINGS_MODULE = ourmoney.settings` și `pythonpath = ourmoney`. Fixture-urile comune sunt
  în `ourmoney/conftest.py`: `api_client` (fără CSRF), `csrf_client` (CSRF activ, ca browserul),
  `user` (cont fără rol, parola `PASSWORD`). 585 de teste (`core`, `users`, `households`, `categories`, `subcategories`, `income_sources`, `expenses`, `incomes`, `savings`, `entry_templates`)
- **Dependențe:** `ourmoney/requirements.txt` — dependențele aplicației (Django, djangorestframework,
  psycopg[binary], django-environ), singurele instalate pe Vercel; `requirements.txt` din rădăcină
  le include (`-r ourmoney/requirements.txt`) și adaugă uneltele de dezvoltare (pytest, pytest-django, ruff)
- **Logging:** `LOGGING` în `settings.py` — handler `console` (`StreamHandler`, ajunge și în logurile
  Vercel), format `{asctime} {levelname} [{name}] {message}`, rădăcina la `LOG_LEVEL`, logger-ul
  `django` la `WARNING` (`propagate: False`); modulele folosesc `logging.getLogger(__name__)`
- Încă neconfigurate: CORS (nu e nevoie — frontend-ul și API-ul sunt pe același domeniu; clientul
  mobil nativ nu folosește CORS), permisiuni pe roluri

## Publicare (producție)

- **Găzduire:** Vercel, plan Hobby, proiectul `our-money`, adresa `https://our--money.vercel.app`,
  regiunea `fra1` (Frankfurt). Repo-ul aparține unei organizații GitHub, iar planul Hobby nu permite
  integrarea Git a Vercel, așa că publicarea se face prin Vercel CLI (`vercel deploy --prod`), care
  urcă folderul (cu excepțiile din `.vercelignore`) și face build-ul pe Vercel
- **Publicare automată:** `.github/workflows/deploy.yml` rulează la fiecare push pe `main` (deci și
  la merge-ul unui PR) și manual din tab-ul Actions: instalează `ourmoney/requirements.txt`, rulează
  `migrate --noinput` pe Neon, apoi `npx vercel@66.5.0 deploy --prod`. Dacă migrarea eșuează, deploy-ul
  nu pornește. Un singur deploy rulează odată (`concurrency`). Secretele repo-ului GitHub:
  `VERCEL_TOKEN` (token de cont Vercel), `VERCEL_ORG_ID` și `VERCEL_PROJECT_ID` (din
  `.vercel/project.json`), `DATABASE_URL` (Neon). `SECRET_KEY` din workflow e doar o valoare de
  umplutură pentru pornirea Django la migrări. `vercel deploy --prod` de pe calculatorul local rămâne
  posibil, dar urcă și modificările necomise
- **`vercel.json`** folosește Vercel Services (Beta): serviciul `frontend` (`frontend/`, Vite, build
  în `dist/`, orice cale necunoscută → `index.html` pentru React Router) și serviciul `backend`
  (`ourmoney/`, funcție Python cu entrypoint-ul `ourmoney.wsgi:application`). Rutarea: `/api/(.*)` →
  `backend` (calea ajunge neschimbată la Django), restul → `frontend`. Un singur domeniu, deci
  cookie-ul de sesiune și CSRF funcționează ca în dezvoltare. `/admin/` nu e expus în producție
- **Baza de date:** Neon (PostgreSQL), regiunea AWS Europe Central 1 (Frankfurt), conexiune directă
  (fără pooling) în `DATABASE_URL`, cu `sslmode=require`
- **Migrările** nu rulează la build-ul Vercel, ci în workflow-ul GitHub, înaintea deploy-ului. Manual
  se pot rula de pe calculatorul local, cu `DATABASE_URL` setat temporar la adresa Neon
- **Variabile pe Vercel (Production):** `SECRET_KEY` și `DATABASE_URL` (Secret), `DEBUG=False`,
  `ALLOWED_HOSTS=our--money.vercel.app`, `CSRF_TRUSTED_ORIGINS=https://our--money.vercel.app`.
  O variabilă schimbată se aplică doar la următorul deploy

## Frontend

### Comunicarea cu backend-ul

- În dezvoltare rulează două servere: Django pe `127.0.0.1:8000` și Vite pe `localhost:5173`.
- Frontend-ul face cereri la adrese relative (`/api/v1/...`); proxy-ul Vite (`vite.config.ts`) le
  trimite la Django. Browserul vorbește doar cu `:5173`, deci CORS nu este necesar.
- Proxy-ul păstrează header-ul `Host` (`changeOrigin: false`), ca verificarea CSRF a Django
  (`Origin` vs `Host`) să treacă — la fel ca în producție, unde frontend-ul și API-ul sunt pe același domeniu.
- Toate cererile trec prin `apiFetch()` (`api/client.ts`): trimite cookie-urile, adaugă `X-CSRFToken`
  la metodele care modifică date și transformă răspunsurile de eroare în `ApiError(status, data)`.
- Starea de autentificare stă în `AuthProvider`: la pornire cere cookie-ul CSRF și `/me/`;
  componentele o citesc prin `useAuth()`.
- Rutele sunt protejate de paznici (`auth/RequireAuth`, `auth/RedirectIfAuthenticated`), puși ca
  rute-layout în `App.tsx`; cât timp `isLoading` e `true` afișează `PageLoader`.
- Direcționarea după rol: un user logat fără rol vede doar `/start`; unul cu rol vede aplicația
  (Layout). Rolul se primește din modalurile de pe `/start`: creând o gospodărie (`admin`) sau
  alăturându-te uneia cu codul de invitație (`user`). După succes, `refreshUser()` reîncarcă
  `/me/`, iar paznicul `RequireNoRole` trimite userul pe Acasă.
- Flux: componentă din `pages/` → funcție din `api/` (`fetch`) → proxy Vite → `ourmoney/urls.py` →
  `<app>/urls.py` → view → răspuns JSON → înapoi în componentă, care își actualizează state-ul.

### Organizarea codului (`frontend/src/`)

| Folder | Conține | Regulă |
|--------|---------|--------|
| `pages/` | O componentă per rută (sub-paginile Setărilor în `pages/settings/`) | Afișează date și state; nu apelează `fetch` direct |
| `components/` | Componente reutilizabile (`Layout`, `AuthLayout`, `PageLoader`, `Avatar`, `Button`, `TextField`, `Select`, `Modal`); fiecare în folderul ei, cu CSS Module | Fără apeluri la API |
| `households/`, `categories/`, `subcategories/`, `income_sources/`, `expenses/`, `incomes/`, `savings/` | Componente de domeniu (modalurile gospodăriei, categoriei, subcategoriei, sursei de venit, cheltuielii, venitului, economiilor), folosite din `pages/` | Pot apela funcții din `api/` |
| `utils/` | Funcții pure de formatare (sume, date) și de lucru cu lunile | Fără React, fără API |
| `api/` | `client.ts` (apiFetch) + o funcție per endpoint + tipurile răspunsurilor | Singurul loc unde se folosește `fetch`, doar prin `apiFetch` |
| `auth/` | Contextul de autentificare (`AuthProvider`, `useAuth`) și paznicii de rute | Componentele citesc userul doar prin `useAuth()` |

Culorile, raza și fontul sunt variabile CSS în `index.css` (`--color-*`, `--radius`, `--font`);
componentele le folosesc prin `var(...)`, nu valori hardcodate.

### Reguli

- ✅ `pages` → `api` → backend; `pages` și `components` pot folosi `components`
- ❌ `fetch` în afara folderului `api/`
- ✅ Adresele API se termină cu `/` (ca rutele Django), altfel Django răspunde cu redirect 301
- ✅ Componentele se numesc în PascalCase, iar numele funcției este identic cu numele fișierului
- ✅ Datele încărcate de la API au cele trei stări tratate explicit: încărcare, succes, eroare
- ✅ Efectele care fac cereri au cleanup (`ignore`), pentru `StrictMode` și pentru navigarea în afara paginii
- ✅ Formatarea este făcută de Prettier (`npm run format`); ESLint doar semnalează probleme de cod

## Reguli de dependență (backend)

Se aplică fiecărei aplicații Django adăugate în `ourmoney/`:

- ✅ `urls → views → services/selectors → models`; `serializers` sunt folosite doar de `views`
- ✅ `views` validează input-ul și apelează un singur service (scriere) sau selector (citire)
- ✅ Endpoint-urile se scriu cu `APIView`: o clasă per adresă (ex. `CategoryListView` cu `get`/`post`,
  `CategoryDetailView` cu `patch`), rutele cu `path()` în `urls.py` al aplicației
- ❌ Fără `ViewSet`/router sau generic views (`ListCreateAPIView` etc.): ascund pașii și ocolesc
  `services`/`selectors` prin hook-uri (`perform_create`, `serializer.save()`)
- ✅ Regulile de domeniu (invariante, calcule) stau în `models`; `services` doar orchestrează și persistă
- ✅ O aplicație poate apela funcțiile publice din `services`/`selectors` ale altei aplicații
- ❌ `views` nu interoghează direct ORM-ul și nu conțin logică de business
- ❌ `models` nu importă din `services`, `views` sau `serializers`
- ❌ O aplicație nu importă `views`/`serializers` ale alteia
- ❌ Dependențe circulare între aplicații

## Comunicarea între straturi și module

- View → Service/Selector: apel de funcție cu argumente explicite (keyword-only), nu cu `request` întreg
- Service → Model: metode pe model pentru reguli; service-ul le compune și salvează
- Între aplicații: doar prin funcții publice din `services.py` / `selectors.py`
- Sisteme externe: izolate în module adaptor dedicate în aplicația care le folosește

## Principii cheie

1. **Banii sunt `Decimal` + cod de valută (ISO 4217).** Niciodată `float`.
2. **Izolarea datelor pe gospodărie.** Orice query pe date de domeniu filtrează după gospodăria utilizatorului autentificat: citirile
   pornesc de la un selector filtrat pe `household_id`, iar o înregistrare a altei gospodării răspunde
   `404`. Accesul se verifică cu permisiunile din `households/permissions.py`.
3. **Modele bogate, services subțiri.** Invariantele trăiesc în modele.
4. **Scrierile pe mai multe rânduri sunt atomice** (`transaction.atomic()`).
5. **Endpoint-urile sunt private implicit.** Doar endpoint-urile marcate explicit `AllowAny` sunt publice.
6. **Documentul reflectă realitatea.** Orice schimbare de structură actualizează acest fișier, `AGENTS.md`, `README.md` și, dacă e cazul, `.ai-factory/DESCRIPTION.md`.

## Anti-pattern-uri

- ❌ Logică de business în views sau serializers
- ❌ Modele anemice cu toate regulile în services
- ❌ `float` pentru sume de bani
- ❌ Query-uri pe date de domeniu nefiltrate după gospodăria utilizatorului
- ❌ Import circular între aplicații
- ❌ `fetch` direct în componente, în loc de o funcție din `frontend/src/api/`
- ❌ Documentarea în acest fișier a unor module care nu există încă în cod
