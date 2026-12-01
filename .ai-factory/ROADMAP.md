# Roadmap proiect

> O aplicație web frumoasă și elegantă care înlocuiește fișierul Excel de cheltuieli, venituri și economii, construită ca drum de învățare pentru Python (Django) și React + TypeScript.

Abordare: **verticală** — fiecare milestone livrează funcționalitatea completă (model + API Django + ecran React), ca rezultatul să fie vizibil în browser la fiecare pas.

## Milestones

- [x] **Scaffold Django** — proiectul Django inițial creat cu `startproject`
- [x] **Fundația backend** — PostgreSQL, setări din `.env`, Django REST Framework, pytest, fișier de dependențe
- [x] **Fundația frontend** — aplicație React + TypeScript (Vite), layout, routing, conectare la API
- [x] **Autentificare** — signup, login/logout cu sesiune, rute protejate, rol opțional și direcționare după rol
- [x] **Gospodării** — creare (creatorul devine admin), alăturare cu cod de invitație (devine user), datele izolate pe gospodărie
- [x] **Acasă și Setări sistem** — pagina Acasă, scheletul Setărilor (tab-uri, meniul nomenclatoarelor)
- [x] **Categorii** — adăugare, redenumire, dezactivare; doar adminul modifică
- [x] **Subcategorii** — subcategoriile fiecărei categorii
- [x] **Surse de venit** — nomenclatorul surselor de venit
- [x] **Gospodărie** — numele, codul de invitație și membrii, în Nomenclatoare → Gospodărie
- [x] **Cheltuieli** — adăugare/editare cu dată, persoană, categorie, subcategorie, sumă, notă; listă cu filtre
- [x] **Venituri** — înregistrarea și lista veniturilor
- [x] **Economii (savings)** — depuneri/retrageri și soldul economiilor (obiectivele de economisire, mai târziu)
- [x] **Template-uri** — template-uri de cheltuială și de venit care precompletează formularul de adăugare
- [ ] **Dashboard și rapoarte** — sumar lunar, pe categorii și persoane, venituri vs cheltuieli, grafice
- [ ] **Bugete** — buget lunar pe categorie, semnalarea depășirii
- [ ] **Multi-valută** — sume în valute diferite, conversie la valuta de bază
- [ ] **Import/export** — import CSV din extrase bancare, export CSV/Excel
- [ ] **Finisaj UI și mobil** — design elegant, responsive, dark mode
- [ ] **Lansare** — Docker, CI, deploy în producție

## Finalizate

| Milestone | Data |
|-----------|------|
| Scaffold Django | 2026-10-16 |
| Fundația backend | 2026-10-16 |
| Fundația frontend | 2026-10-19 |
| Autentificare | 2026-10-23 |
| Gospodării | 2026-10-28 |
| Acasă și Setări sistem | 2026-10-29 |
| Categorii | 2026-10-29 |
| Subcategorii | 2026-10-30 |
| Surse de venit | 2026-11-02 |
| Gospodărie | 2026-11-03 |
| Cheltuieli | 2026-11-18 |
| Venituri | 2026-11-18 |
| Economii | 2026-11-24 |
| Template-uri | 2026-11-30 |
