# Our Money — Descrierea proiectului

## Prezentare generală

**Our Money** este o aplicație web de finanțe personale care înlocuiește un fișier Excel folosit
în prezent pentru evidența banilor. În Excel se introduc cheltuieli (dată, persoană, categorie,
subcategorie, sumă și alte detalii), venituri și economii, iar pe baza lor se generează rapoarte.
Aplicația trebuie să facă același lucru, dar mai frumos și mai elegant. Backend-ul este un API
Django, iar interfața va fi o aplicație React + TypeScript separată.

Proiectul are și un scop de **învățare**: dezvoltarea lui este drumul prin care se învață
Python (Django) și React + TypeScript. Aplicația pornește de la zero — istoricul din Excel nu se importă.

Stadiul curent: fundațiile backend și frontend și autentificarea sunt gata. Utilizatorii își creează
singuri contul (fără rol), se autentifică prin sesiune Django și sunt direcționați după rol: fără rol →
pagina de început, cu rol → aplicația (Acasă cu acțiuni rapide și anunțul aplicației Android, cu link de descărcare). Rolurile sunt `admin` și `user`.
Pagina „Contul meu” (din numele din antet) arată datele contului, are linkul aplicației Android și schimbă parola (celelalte sesiuni și
aplicația mobilă cer din nou autentificarea). Ieșirea din gospodărie e în Setări sistem → Gospodărie.
Un user fără rol își poate crea o gospodărie (devine admin) sau se poate alătura uneia cu codul de
invitație (devine user); adminul are Setări sistem, cu secțiunile Nomenclatoare
(Categorii, Subcategorii, Surse de venit, Gospodărie), Template-uri și Rapoarte. Funcționează
Categorii: adminul adaugă, redenumește și dezactivează categoriile gospodăriei (datele sunt izolate
pe gospodărie), și Subcategorii: adminul alege o categorie activă și îi adaugă, redenumește și
dezactivează subcategoriile, și Surse de venit: adminul adaugă, redenumește și dezactivează sursele
de venit ale gospodăriei, și Gospodărie: adminul redenumește gospodăria, vede codul de invitație și membrii și poate
face administrator un membru (rolul nu se mai retrage); celelalte
secțiuni sunt „În curând”. Pagina Cheltuieli (pentru orice membru) arată cheltuielile unei luni,
cu filtre pe categorie și persoană, sortare după dată sau sumă, și totalul lor, cu numărul cheltuielilor; din ea se adaugă, se editează și se șterg
cheltuieli (sumele se scriu cu virgulă); o cheltuială poate avea linkul bonului, deschis din eticheta „Bon”
de lângă magazin. La o cheltuială se pot trece datorii (un membru sau cineva din afară datorează o parte);
cheltuiala cu datorii deschise are eticheta „Datorie” lângă sumă, iar butonul „Datorii deschise” (cu numărul lor
într-o bulină) arată datoriile din toate lunile, de unde se marchează ca întoarse (integral sau parțial, la o
dată aleasă) sau se anulează. Pagina Venituri (pentru orice membru) arată veniturile
unei luni, cu filtru pe persoană și totalul lor; din ea se adaugă, se editează și se șterg venituri.
Economiile (doar pentru admin) se deschid din butonul „Economii” de pe pagina Venituri, într-un popup cu
soldul, totalul depunerilor și al retragerilor și lista operațiunilor; din el se adaugă, se editează și
se șterg depuneri și retrageri. Soldul nu poate deveni negativ. Economiile sunt o evidență separată și
nu se scad din banii lunii.
Template-urile (de cheltuială sau de venit) precompletează formularul de adăugare: au un nume, iar restul
câmpurilor sunt opționale. Persoana nu face parte din template: rămâne cea aleasă în formular
(implicit userul curent). Adminul le gestionează în Setări sistem → Template-uri (comutator Cheltuieli /
Venituri, adăugare, editare, ștergere); orice membru alege un template din dropdown-ul din dreapta titlului
modalului „Adaugă cheltuială” / „Adaugă venit”, iar formularul se precompletează.
Planul de implementare este în `.ai-factory/ROADMAP.md`.

## Funcționalități principale

- **Conturi și roluri** — înregistrare, autentificare; rolurile `admin` (gestionează setările de
  sistem) și `user` (cheltuieli și venituri).
- **Gospodării** — un user creează o gospodărie (devine admin) sau se alătură uneia cu un cod de
  invitație (devine user); fiecare user face parte din cel mult o gospodărie. Un membru poate ieși din
  gospodărie (datele lui rămân în ea), cu excepția ultimului membru și a singurului administrator.
- **Cheltuieli** — dată, persoană, categorie, subcategorie, sumă, magazin, notă, link la bon (opțional); listă cu filtre.
  Datorii: o parte dintr-o cheltuială poate fi datorată de un membru sau de cineva din afară; la întoarcere
  cheltuiala inițială rămâne neschimbată: plătitorul primește un venit din sursa „Datorie” (creată
  automat de aplicație), iar datornicul membru o cheltuială, ambele la data întoarcerii; anularea schimbă doar starea datoriei.
- **Venituri** — înregistrarea și lista veniturilor.
- **Economii (savings)** — depuneri/retrageri și soldul economiilor (doar admin, evidență separată);
  obiectivele de economisire mai târziu.
- **Template-uri** — precompletează formularul de cheltuială sau de venit (nume + câmpuri opționale);
  le gestionează adminul, le folosesc toți membrii.
- **Categorii, subcategorii, surse de venit și persoane** — nomenclatoarele folosite la înregistrare.
- **Rapoarte și grafice** — sumar lunar, pe categorii și persoane, venituri vs cheltuieli.
- **Bugete** — buget lunar pe categorie, semnalare la depășire.
- **Multi-valută și import/export** — sume în valute diferite, import CSV din extrase bancare, export CSV/Excel.

## Tech Stack

- **Limbaj (backend):** Python 3
- **Framework (backend):** Django 6.1 + Django REST Framework (API REST)
- **Bază de date:** PostgreSQL 18
- **ORM:** Django ORM
- **Configurare:** django-environ (`.env` local, variabile de mediu Vercel în producție)
- **Găzduire:** Vercel (frontend + backend pe același domeniu, prin Vercel Services), baza de date pe Neon (PostgreSQL)
- **Publicare:** GitHub Actions — la fiecare push pe `main`, migrări pe Neon și deploy cu Vercel CLI
- **Frontend:** React + TypeScript, Vite, React Router (aplicație separată în `frontend/`, consumă API-ul)
- **Mobil:** Flutter (Dart), doar Android, în `mobile/` — Riverpod (stare), go_router (navigare), dio (HTTP),
  flutter_secure_storage (token), url_launcher (linkul bonului în browser), fontul Manrope; distribuită privat ca APK; deocamdată: login pe token, ecranul „finalizează pe site” pentru contul fără gospodărie, un ecran Acasă minim, cheltuielile și veniturile (lista lunii comune cu total, adăugare, editare, ștergere), datoriile (în formularul cheltuielii; lista celor deschise cu întoarcere și anulare), economiile (doar admin: sold, operațiuni, adăugare, editare, ștergere) și tab-ul Mai mult (contul, schimbarea parolei, ieșirea din gospodărie, ieșirea din cont) — fără template-uri și filtre
- **Autentificare:** sesiune Django (cookie `sessionid` + CSRF) pentru web; token DRF
  (`rest_framework.authtoken`, endpoint-urile `auth/token/login/` și `auth/token/logout/`) pentru
  clientul mobil; model de utilizator propriu cu rol; schimbarea parolei (`auth/password/`) revocă token-ul
  mobil (telefon pierdut)
- **Calitate cod:** Ruff (backend), ESLint + Prettier (frontend)
- **Teste:** pytest + pytest-django
- **Integrări:** import CSV extrase bancare; sursă de cursuri valutare (de stabilit)

## Note de arhitectură

- Backend-ul expune exclusiv un API REST (DRF); nu se folosesc Django templates pentru UI.
- Proiectul Django se află în `ourmoney/` (`ourmoney/manage.py`, pachetul de setări `ourmoney/ourmoney/`).
  Aplicațiile de domeniu (ex. `accounts`, `transactions`, `budgets`, `reports`) vor fi adăugate în `ourmoney/`.
- Frontend-ul React trăiește separat, în `frontend/`, și comunică doar prin API (în dezvoltare, prin proxy-ul Vite).
- Sumele de bani: întotdeauna `Decimal` / `DecimalField` (niciodată `float`), stocate împreună cu
  codul valutei (ISO 4217).
- Datele vor fi izolate pe gospodărie — fiecare query va filtra după gospodăria utilizatorului
  autentificat.

## Arhitectură

Ghidurile detaliate de arhitectură sunt în `.ai-factory/ARCHITECTURE.md`.
Pattern: Structured Modules (Technical Layer)

## Cerințe non-funcționale

- **Logging:** modulul standard `logging` din Python, nivel configurabil prin `LOG_LEVEL`.
- **Tratarea erorilor:** răspunsuri de eroare structurate (format DRF consistent), validare în serializers.
- **Configurare:** secrete și setări per mediu din variabile de mediu (`.env`), nu în cod.
- **Securitate:** autentificare obligatorie pe toate endpoint-urile, izolare strictă a datelor
  între utilizatori, CORS restrâns la originea frontend-ului, validarea fișierelor CSV importate.
- **Precizie financiară:** calcule cu `Decimal`, rotunjire explicită, fără pierderi la conversia valutară.
