# Relatório – Mange Flix

**Escola e Faculdade de Tecnologia SENAI "Roberto Mange"**
**Atividade:** Avaliação Somativa – Aplicativo Flutter integrado a API Django REST Framework
**Aluno(a):** ______________________  **Data:** ____/____/______
**Repositório:** ______________________

---

## 1. Visão geral da solução

O projeto é dividido em duas partes que se comunicam por HTTP (JSON):

```
┌──────────────────┐   POST /api/usuarios/cadastro/    ┌──────────────────────┐      ┌──────────┐
│  App Flutter     │   POST /api/token/   (JWT)        │  API Django REST     │ ORM  │  SQLite  │
│  Login/Cadastro  │ ───────────────────────────────▶  │  Framework +         │ ───▶ │ usuários │
│  MoviesScreen    │   GET  /api/filmes/  (Bearer JWT) │  SimpleJWT           │      │ filmes   │
└──────────────────┘ ◀─────────────────────────────── └──────────────────────┘      └──────────┘
```

| Camada | Tecnologia |
|---|---|
| Aplicativo | Flutter 3.47 / Dart 3.13, pacote `http` |
| API | Python 3.11, Django 5.2, Django REST Framework 3.18 |
| Autenticação | Sistema de usuários do Django + `djangorestframework-simplejwt` (JWT) |
| Banco de dados | SQLite (`backend/db.sqlite3`) |
| Versionamento | Git + GitHub |

---

## 2. Backend Django – passo a passo

### 2.1 Criação do ambiente virtual Python

```powershell
mkdir mangeflix\backend
cd mangeflix\backend
python -m venv venv
.\venv\Scripts\activate          # Linux/macOS: source venv/bin/activate
```

O ambiente virtual isola as bibliotecas do projeto das bibliotecas globais do Python.

### 2.2 Instalação do Django e Django REST Framework

```powershell
pip install django djangorestframework djangorestframework-simplejwt django-cors-headers
pip freeze > requirements.txt
```

| Pacote | Função |
|---|---|
| `django` | Framework web (ORM, usuários, admin) |
| `djangorestframework` | Criação da API REST (serializers, views genéricas) |
| `djangorestframework-simplejwt` | Geração e validação de tokens JWT |
| `django-cors-headers` | Libera requisições do Flutter Web/navegador |

Criação do projeto e do app:

```powershell
django-admin startproject config .
python manage.py startapp api
```

### 2.3 Configuração do banco de dados

O SQLite já é o banco padrão do Django. Em `config/settings.py`:

```python
DATABASES = {
    'default': {
        'ENGINE': 'django.db.backends.sqlite3',
        'NAME': BASE_DIR / 'db.sqlite3',
    }
}
```

Também foram registrados os apps e ajustados idioma e fuso horário (mensagens de erro da API em português):

```python
ALLOWED_HOSTS = ['*']   # permite acesso pelo emulador (10.0.2.2) e pela rede local

INSTALLED_APPS = [
    ...,
    'rest_framework',
    'rest_framework_simplejwt',
    'corsheaders',
    'api',
]

MIDDLEWARE = ['corsheaders.middleware.CorsMiddleware', ...]

LANGUAGE_CODE = 'pt-br'
TIME_ZONE = 'America/Sao_Paulo'
CORS_ALLOW_ALL_ORIGINS = True
```

### 2.4 Criação dos modelos

Os **usuários** usam o model `User` nativo do Django (senha gravada com hash). Para os **filmes** foi criado o model `Filme` em `api/models.py`:

```python
class Filme(models.Model):
    titulo  = models.CharField('título', max_length=200, unique=True)
    imagem  = models.URLField('pôster (URL)', max_length=500)
    duracao = models.CharField('duração', max_length=50)
    ano     = models.PositiveIntegerField('ano de lançamento')
    nota    = models.DecimalField('nota de avaliação', max_digits=3, decimal_places=1)

    class Meta:
        ordering = ['titulo']
```

Geração das tabelas:

```powershell
python manage.py makemigrations api
python manage.py migrate
```

#### Importação dos filmes do JSON de referência

O arquivo `https://raw.githubusercontent.com/danielvieira95/DESM-2/master/filmes.json` tem os campos `nome`, `imagem`, `duração`, `ano de lançamento` e `nota`. Foi criado o comando `importar_filmes` (`api/management/commands/importar_filmes.py` + `api/importador.py`), que converte cada item para o model `Filme`. Ele usa `update_or_create`, então pode ser rodado várias vezes sem duplicar registros.

```powershell
python manage.py importar_filmes            # usa a cópia local api/data/filmes.json
python manage.py importar_filmes --online   # baixa direto do GitHub
```

Saída:

```
Lendo filmes de: https://raw.githubusercontent.com/danielvieira95/DESM-2/master/filmes.json
Importação concluída: 7 criado(s), 0 atualizado(s). Total no banco: 7.
```

Os filmes também podem ser vistos/editados no painel `/admin/` (`python manage.py createsuperuser`).

### 2.5 Serializers (`api/serializers.py`)

- **`FilmeSerializer`** – converte `Filme` em JSON: `id, titulo, imagem, duracao, ano, nota`.
- **`CadastroSerializer`** – valida o cadastro:
  - `username` único (validação nativa do `User`);
  - `email` obrigatório e único;
  - `password` e `password2` precisam ser iguais;
  - a senha passa pelos validadores do Django (mínimo de 8 caracteres, não pode ser comum, nem só números, nem parecida com o usuário);
  - o usuário é criado com `User.objects.create_user()`, que grava a senha com hash.

### 2.6 Views (`api/views.py`)

```python
class CadastroView(generics.CreateAPIView):      # POST /api/usuarios/cadastro/
    serializer_class = CadastroSerializer
    permission_classes = [AllowAny]               # rota pública

class FilmeListView(generics.ListAPIView):        # GET /api/filmes/
    queryset = Filme.objects.all()
    serializer_class = FilmeSerializer
    permission_classes = [IsAuthenticated]        # exige token JWT
```

O login (`/api/token/`) usa a view pronta `TokenObtainPairView` do SimpleJWT, que valida usuário e senha com o sistema de autenticação do Django.

### 2.7 Rotas

`api/urls.py`:

```python
urlpatterns = [
    path('usuarios/cadastro/', CadastroView.as_view()),
    path('token/', TokenObtainPairView.as_view()),
    path('token/refresh/', TokenRefreshView.as_view()),
    path('filmes/', FilmeListView.as_view()),
]
```

`config/urls.py`: `path('api/', include('api.urls'))` e `path('admin/', admin.site.urls)`.

| Método | Endpoint | Funcionalidade | Respostas |
|---|---|---|---|
| POST | `/api/usuarios/cadastro/` | Cadastrar novo usuário | 201 criado · 400 dados inválidos |
| POST | `/api/token/` | Autenticar e retornar JWT | 200 `{access, refresh}` · 401 credenciais inválidas |
| GET | `/api/filmes/` | Listar filmes | 200 lista · 401 sem token/token inválido |

### 2.8 Configuração da autenticação (JWT)

Em `config/settings.py`:

```python
REST_FRAMEWORK = {
    'DEFAULT_AUTHENTICATION_CLASSES': (
        'rest_framework_simplejwt.authentication.JWTAuthentication',
    ),
    'DEFAULT_PERMISSION_CLASSES': (
        'rest_framework.permissions.IsAuthenticated',
    ),
}

SIMPLE_JWT = {
    'ACCESS_TOKEN_LIFETIME': timedelta(hours=2),
    'REFRESH_TOKEN_LIFETIME': timedelta(days=1),
    'AUTH_HEADER_TYPES': ('Bearer',),
}
```

Fluxo: o app envia usuário e senha para `/api/token/` → recebe o `access` → manda esse token no cabeçalho `Authorization: Bearer <token>` ao pedir `/api/filmes/`.

### 2.9 Execução e testes da API

```powershell
python manage.py runserver 0.0.0.0:8000
```

`0.0.0.0` deixa a API acessível pelo emulador Android e por celulares na mesma rede.

#### Testes automatizados (`api/tests.py`)

```powershell
python manage.py test api -v 2
```

```
test_cadastro_com_sucesso ... ok
test_senha_fraca ... ok
test_senhas_diferentes ... ok
test_usuario_duplicado ... ok
test_filmes_com_token ... ok
test_filmes_sem_token_e_bloqueado ... ok
test_importacao_dos_filmes ... ok
test_importacao_nao_duplica ... ok
test_login_invalido ... ok
test_login_retorna_jwt ... ok
----------------------------------------------------------------------
Ran 10 tests in 4.002s
OK
```

#### Testes manuais com o servidor rodando (PowerShell)

```powershell
# Cadastro
Invoke-RestMethod -Method Post http://127.0.0.1:8000/api/usuarios/cadastro/ `
  -ContentType 'application/json' `
  -Body '{"username":"aluno","email":"aluno@senai.br","password":"Mange#2026","password2":"Mange#2026"}'

# Login (JWT)
$r = Invoke-RestMethod -Method Post http://127.0.0.1:8000/api/token/ `
  -ContentType 'application/json' -Body '{"username":"aluno","password":"Mange#2026"}'

# Filmes com o token
Invoke-RestMethod http://127.0.0.1:8000/api/filmes/ -Headers @{Authorization = "Bearer $($r.access)"}
```

Log dos testes realizados:

| Teste | Status | Resposta (resumo) |
|---|---|---|
| Cadastro válido | **201** | `{"mensagem":"Usuário cadastrado com sucesso.","usuario":{"id":1,"username":"aluno",...}}` |
| Cadastro com senha `123` | **400** | erros de validação da senha |
| Login com senha errada | **401** | credenciais inválidas |
| Login correto | **200** | `{"refresh":"eyJhbGciOiJIUzI1NiIs...","access":"eyJ..."}` |
| Filmes sem token | **401** | acesso negado |
| Filmes com token | **200** | `[{"id":6,"titulo":"A Forja","imagem":"https://...","duracao":"2 horas","ano":2024,"nota":5.0}, ...]` (7 filmes) |

Também é possível testar pelo navegador na interface do DRF (`http://127.0.0.1:8000/api/usuarios/cadastro/`) ou por Postman/Insomnia.

---

## 3. Integração do aplicativo Flutter com o backend

### 3.1 Criação do projeto e dependência HTTP

```powershell
flutter create --org br.senai.mangeflix --project-name mange_flix app
cd mobile
flutter pub add http
```

### 3.2 Organização do código (`mobile/lib`)

| Pasta / arquivo | Responsabilidade |
|---|---|
| `config/api_config.dart` | Endereço da API conforme a plataforma |
| `models/filme.dart` | Classe `Filme` com `fromJson` |
| `services/api_service.dart` | `login()`, `cadastrar()`, `listarFilmes()` e tratamento de erros |
| `screens/login_screen.dart` | Tela inicial (usuário e senha) |
| `screens/cadastro_screen.dart` | Cadastro de novo usuário |
| `screens/movies_screen.dart` | **`MoviesScreen` (StatefulWidget)** – catálogo |
| `widgets/` | `MovieCard`, `PasswordField`, `LoadingButton`, `MessageBanner`, `Logo`, `AuthLayout` |
| `theme/app_theme.dart` | Cores, tipografia e estilo dos componentes |

As telas não fazem requisições diretamente: toda a comunicação fica no `ApiService`, o que deixa o código modular e fácil de testar.

### 3.3 Endereço da API

`localhost` dentro do emulador Android aponta para o próprio emulador, por isso o app usa:

| Onde o app roda | URL usada |
|---|---|
| Emulador Android | `http://10.0.2.2:8000` (automático) |
| Windows, Web, simulador iOS | `http://127.0.0.1:8000` (automático) |
| Celular físico | `flutter run --dart-define=API_URL=http://<IP-do-PC>:8000` |

Permissões adicionadas:
- **Android** (`AndroidManifest.xml`): `android.permission.INTERNET` e `android:usesCleartextTraffic="true"` (a API local usa HTTP).
- **iOS** (`Info.plist`): `NSAppTransportSecurity > NSAllowsArbitraryLoads`.

### 3.4 Requisições

```dart
// Login – POST /api/token/
final resposta = await http.post(
  Uri.parse('$baseUrl/api/token/'),
  headers: {'Content-Type': 'application/json; charset=utf-8'},
  body: jsonEncode({'username': usuario, 'password': senha}),
);
final token = jsonDecode(resposta.body)['access'];

// Filmes – GET /api/filmes/
final filmes = await http.get(
  Uri.parse('$baseUrl/api/filmes/'),
  headers: {'Authorization': 'Bearer $token'},
);
```

Tratamento de erros (requisito J), todos exibidos ao usuário em português:

| Situação | Mensagem no app |
|---|---|
| Usuário/senha incorretos (401) | "Usuário ou senha incorretos." |
| Erros de cadastro (400) | Mensagens do Django por campo, ex.: "Usuário: Um usuário com este nome de usuário já existe." / "Senha: Esta senha é muito comum." |
| API desligada / sem rede | "Não foi possível conectar à API (http://...). Verifique sua conexão e se o servidor está ligado." |
| Demora maior que 10 s | "O servidor demorou para responder..." |
| Token expirado no catálogo | Volta ao login com "Sua sessão expirou. Faça login novamente." |

### 3.5 Telas e navegação

1. **Login** (tela inicial) – campos usuário e senha com validação, botão "Entrar" com indicador de carregamento, mostrar/ocultar senha e link "Cadastre-se".
2. **Cadastro** – usuário, e-mail, senha e confirmação, validados no app e no backend. Ao concluir, volta ao login com o usuário já preenchido e a mensagem "Conta criada com sucesso!".
3. **Catálogo (`MoviesScreen`)** – aberta só após login bem-sucedido (`pushReplacement`, então o botão voltar não retorna ao login). Mostra o **pôster, título, duração, ano e nota** (com estrelas) de cada filme em `ListView` + `Card` + `Image.network` + `Text`. Também tem busca por título, "puxar para atualizar", botão atualizar e botão sair.

**Requisito O:** a `MoviesScreen` chama `_carregarFilmes()` no `initState()`. Os filmes não ficam salvos no aparelho: toda vez que a tela abre (inclusive depois de fechar e reabrir o app e fazer login) eles são buscados de novo na API.

**Requisito R:** `CircularProgressIndicator` no botão durante login/cadastro, na abertura do catálogo e em cada pôster carregando; `LinearProgressIndicator` ao atualizar; tela de erro com "Tentar novamente".

### 3.6 Princípios de UX aplicados

- **Identidade visual consistente:** tema escuro com vermelho de destaque, como na referência da Mange Flix.
- **Hierarquia visual:** logo → título → subtítulo → formulário; no card, título em destaque e informações secundárias em cinza com ícones.
- **Feedback imediato:** carregamento em toda requisição, mensagens de sucesso/erro em destaque, botão desabilitado enquanto envia (evita envio duplo).
- **Prevenção de erros:** validação dos campos antes de enviar, confirmação de senha, dica do formato de senha.
- **Responsividade:** conteúdo com largura máxima (420 px nos formulários, 720 px no catálogo), `SafeArea`, rolagem e `Wrap` para não quebrar em telas pequenas ou fontes grandes.
- **Acessibilidade:** `tooltip` nos ícones, `semanticLabel` nos pôsteres, nota lida como "Nota 5.0 de 5", campos com `autofillHints`.

### 3.7 Testes do aplicativo

```powershell
flutter analyze     # No issues found!
flutter test
```

```
00:00 +1: Filme.fromJson converte os campos da API
00:00 +2: cadastro exibe a mensagem de erro do backend
00:00 +3: login valida campos vazios
00:01 +4: login com senha errada mostra mensagem
00:01 +5: login correto abre o catálogo com os filmes
00:01 +6: busca filtra os filmes pelo título
00:01 +7: token inválido volta para o login
00:02 +7: All tests passed!
```

Os testes usam um `MockClient` que imita as respostas do Django. Durante os testes foi encontrado e corrigido um problema real: a linha "Não tem uma conta? Cadastre-se" estourava a largura (`RenderFlex overflowed`) em telas estreitas. A solução foi trocar `Row` por `Wrap`.

Teste integrado (app + API reais): com o servidor Django rodando, o app fez login com o usuário `aluno`, recebeu o JWT e exibiu os 7 filmes com pôster, título, duração, ano e nota.

| Login | Catálogo |
|---|---|
| <img src="docs/prints/login.png" width="260"> | <img src="docs/prints/catalogo.png" width="260"> |

---

## 4. Como executar o projeto completo

```powershell
# Terminal 1 – backend
cd backend
python -m venv venv
.\venv\Scripts\activate
pip install -r requirements.txt
python manage.py migrate
python manage.py importar_filmes
python manage.py runserver 0.0.0.0:8000

# Terminal 2 – app
cd mobile
flutter pub get
flutter run
```

---

## 5. Versionamento (Git / GitHub)

```powershell
git init
git add .
git commit -m "Mange Flix: API Django REST + app Flutter"
git branch -M main
git remote add origin https://github.com/<usuario>/mangeflix.git
git push -u origin main
```

O `.gitignore` deixa de fora o ambiente virtual (`venv/`), o banco local (`db.sqlite3`) e os arquivos de build do Flutter. Para recriar tudo em outra máquina, basta seguir a seção 4.

---

## 6. Conclusão

O Mange Flix cumpre todos os requisitos da atividade: a API Django REST Framework gerencia usuários com o sistema de autenticação do Django e JWT, guarda usuários e filmes em SQLite e disponibiliza o catálogo importado do JSON de referência. O app Flutter consome a API com requisições **POST** (cadastro e login) e **GET** (filmes), navega entre login, cadastro e catálogo, mostra indicadores de carregamento e mensagens de erro claras, e apresenta os filmes numa interface organizada e responsiva. Backend (10 testes) e app (7 testes) têm testes automatizados passando.
