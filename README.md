# Mange Flix 🎬

Aplicativo mobile em **Flutter** integrado a uma API REST em **Django REST Framework**, com cadastro, login via **JWT** e catálogo de filmes armazenado em **SQLite**.

| Login | Catálogo |
|---|---|
| <img src="docs/prints/login.png" width="260"> | <img src="docs/prints/catalogo.png" width="260"> |

## Estrutura

```
mangeflix/
├── backend/          API Django REST Framework
│   ├── config/       settings.py e urls.py do projeto
│   └── api/          models, serializers, views, urls, importador e testes
├── mobile/           Aplicativo Flutter (mobile)
│   └── lib/
│       ├── config/   URL da API
│       ├── models/   classe Filme
│       ├── services/ ApiService (requisições HTTP)
│       ├── screens/  LoginScreen, CadastroScreen, MoviesScreen
│       ├── widgets/  componentes reutilizáveis (MovieCard, botões, campos)
│       └── theme/    cores e tema
└── RELATORIO.md      passo a passo completo da atividade
```

## Endpoints

| Método | Endpoint | Função | Autenticação |
|---|---|---|---|
| POST | `/api/usuarios/cadastro/` | Cadastrar usuário | pública |
| POST | `/api/token/` | Login, retorna JWT (`access` e `refresh`) | pública |
| POST | `/api/token/refresh/` | Renovar o token de acesso | pública |
| GET | `/api/filmes/` | Listar filmes | `Authorization: Bearer <token>` |

## Como executar

**Backend** (Windows / PowerShell):

```powershell
cd backend
python -m venv venv
.\venv\Scripts\activate
pip install -r requirements.txt
python manage.py migrate
python manage.py importar_filmes        # carrega os 7 filmes no SQLite
python manage.py runserver 0.0.0.0:8000
```

**App Flutter** (em outro terminal):

```powershell
cd mobile
flutter pub get
flutter run                     # emulador Android usa http://10.0.2.2:8000 automaticamente
# celular físico: flutter run --dart-define=API_URL=http://<IP-do-PC>:8000
```

**Testes:** `python manage.py test api` (backend) e `flutter test` (app).

## Deploy no Railway

O backend está pronto para o Railway (`backend/Procfile`): a cada deploy ele roda
`migrate`, `importar_filmes`, `collectstatic` e sobe o `gunicorn`.

1. No Railway: **New Project → Deploy from GitHub repo** e escolha este repositório.
2. Em **Settings → Source → Root Directory**, coloque `backend`.
3. Em **Variables**, defina `SECRET_KEY` (um valor aleatório) e `DEBUG=False`.
4. (Recomendado) **+ New → Database → PostgreSQL** e, nas variáveis do serviço,
   adicione `DATABASE_URL=${{Postgres.DATABASE_URL}}`. Sem isso o SQLite é apagado a cada deploy.
5. Em **Settings → Networking → Generate Domain** para obter a URL pública.

**Site:** o Django também serve a versão web do app na raiz (`/`), a partir de
`backend/frontend/`. Depois de mudar o código do app, gere e copie o build de novo:

```powershell
cd mobile
flutter build web --release
Remove-Item -Recurse -Force ..\backend\frontend; Copy-Item -Recurse build\web ..\backend\frontend
```

App rodando localmente, apontando para a API publicada:

```powershell
flutter run -d chrome --dart-define=API_URL=https://<seu-app>.up.railway.app
```

O passo a passo detalhado está em [RELATORIO.md](RELATORIO.md).
