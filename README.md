# Our Money

## Cerințe

- Python 3.13+
- PostgreSQL 18
- Node.js 24+
- Pentru aplicația mobilă: Flutter (stable) și Android Studio (Android SDK, emulator, NDK `28.2.13676358`
  din SDK Manager → SDK Tools → NDK (Side by side))

## Rulare locală

### Backend

**1. Instalează dependențele**

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
```

**2. Creează baza de date** (în pgAdmin → Query Tool, ca user `postgres`)

```sql
CREATE ROLE ourmoney WITH LOGIN PASSWORD 'parola-ta' CREATEDB;
CREATE DATABASE ourmoney OWNER ourmoney;
```

**3. Creează `.env`**

```powershell
Copy-Item .env.example .env
```

În `.env` completează `SECRET_KEY` (generată cu comanda de mai jos, pusă între ghilimele simple) și parola din `DATABASE_URL`. `LOG_LEVEL=DEBUG` afișează în consolă toate mesajele de log ale aplicației.

```powershell
python -c "from django.core.management.utils import get_random_secret_key; print(get_random_secret_key())"
```

**4. Pornește backend-ul**

```powershell
python ourmoney\manage.py migrate
python ourmoney\manage.py runserver
```

Deschide http://127.0.0.1:8000/api/v1/health/ — trebuie să vezi `{"status": "ok"}`.

### Frontend

Într-un al doilea terminal, cu backend-ul pornit:

```powershell
cd frontend
npm install
npm run dev
```

Deschide http://localhost:5173 — apare pagina de autentificare.

- **Cont nou:** „Creează unul” → după înregistrare te autentifici și ajungi pe pagina de început.
- **Acces la aplicație:** pe pagina de început alege „Creează o gospodărie” (devii administratorul ei)
  sau „Alătură-te unei gospodării” cu codul de invitație din Setări sistem ale administratorului.

### Aplicația mobilă (Flutter)

În `.env`, `ALLOWED_HOSTS` trebuie să conțină `10.0.2.2` (adresa calculatorului văzută din emulator).
Cu backend-ul pornit, pornește emulatorul și aplicația:

```powershell
flutter emulators --launch <id-emulator>
cd mobile
flutter pub get
flutter run
```

În terminalul cu `flutter run`: `r` = hot reload, `R` = hot restart, `q` = oprire.

Implicit, în debug, aplicația vorbește cu Django local (`http://10.0.2.2:8000`); APK-ul de release folosește
serverul public. Ca debug-ul să folosească serverul public:

```powershell
flutter run --dart-define=API_BASE_URL=https://our--money.vercel.app
```

Pe telefon te autentifici cu un cont creat pe site; contul trebuie să facă parte dintr-o gospodărie.
Ca să ștergi login-ul salvat din emulator (aplicația pornește din nou pe Login):

```powershell
& "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" shell pm clear com.ourmoney.our_money
```

APK-ul de release: copiază `android/key.properties.example` în `android/key.properties` (fișierul nu intră în
git), completează calea către keystore (păstrat în afara proiectului) și parolele, apoi din `mobile/`:

```powershell
flutter build apk --release
```

Fișierul rezultat: `mobile/build/app/outputs/flutter-apk/app-release.apk`.

## Publicare (Vercel + Neon)

Aplicația publică: https://our--money.vercel.app

Publicarea e automată: la fiecare push pe `main` (inclusiv merge-ul unui PR), workflow-ul
`.github/workflows/deploy.yml` rulează migrările pe Neon și publică pe Vercel. Se poate porni și
manual: GitHub → **Actions** → **Deploy** → **Run workflow**.

Secretele necesare în repo (GitHub → Settings → Secrets and variables → Actions): `VERCEL_TOKEN`,
`VERCEL_ORG_ID`, `VERCEL_PROJECT_ID` (din `.vercel/project.json`, creat de `vercel link`) și `DATABASE_URL` (Neon).

**Manual, de pe calculator** (doar în situații speciale; o singură dată înainte: `npm install -g vercel`,
`vercel login`, `vercel link`), din rădăcina repo-ului, cu `.venv` activ:

```powershell
$env:DATABASE_URL = 'postgresql://...adresa-neon...?sslmode=require'
python ourmoney\manage.py migrate
Remove-Item Env:DATABASE_URL
vercel deploy --prod
```

Variabilele de mediu din producție (`SECRET_KEY`, `DEBUG`, `ALLOWED_HOSTS`, `CSRF_TRUSTED_ORIGINS`,
`DATABASE_URL`) se gestionează cu `vercel env ls` / `vercel env add`; o schimbare se aplică la următorul deploy.

## Teste și verificări

Din rădăcina repo-ului, cu `.venv` activ:

```powershell
pytest
ruff check ourmoney
ruff format --check ourmoney
```

```powershell
cd frontend
npm run lint
npm run format:check
```

```powershell
cd mobile
dart format lib test
flutter analyze
flutter test
```
