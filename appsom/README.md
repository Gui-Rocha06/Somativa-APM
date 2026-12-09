# ViceFlix — App Mobile (Flutter)

Aplicativo mobile da Situação de Aprendizagem **Mange Flix**, com a identidade visual **ViceFlix**: um pôr do sol neon sobre o roxo da noite. O app consome a API REST em Django REST Framework do repositório de backend. Nele o usuário:

- cria uma conta;
- faz login com JWT;
- navega pelo catálogo de filmes;
- salva os filmes favoritos.

## Telas

| Tela | Arquivo | O que faz |
| :--- | :--- | :--- |
| Abertura | `screens/splash_screen.dart` | Mostra o logo. Se já houver sessão salva no aparelho, abre direto o catálogo. |
| Login | `screens/login_screen.dart` | Campos de usuário (ou e-mail) e senha, enviados por `POST /api/token/`. Mostra erros de validação, de senha incorreta e de falta de conexão. |
| Cadastro | `screens/cadastro_screen.dart` | Campos de usuário, e-mail, senha e confirmação, enviados por `POST /api/usuarios/cadastro/`. Erros da API (ex.: e-mail repetido) aparecem embaixo do campo certo. |
| Início | `screens/movies_screen.dart` (**`MoviesScreen`**) | Faz `GET /api/filmes/` sempre que a tela abre. Mostra um carrossel "Filmes em Destaque" e uma lista (`ListView` + `Card` + `Image` + `Text`) com pôster, título, duração, ano e nota. Puxar a lista para baixo atualiza. |
| Catálogo | `screens/catalogo_screen.dart` | Grade de pôsteres com busca por título e filtro por gênero. |
| Favoritos | `screens/favoritos_screen.dart` | Filmes salvos na conta (`/api/favoritos/`, exige JWT). |
| Perfil | `screens/perfil_screen.dart` | Dados do usuário, servidor em uso e botão de sair. |
| Detalhes | `screens/detalhes_filme_screen.dart` | Pôster grande, duração, lançamento, nota em estrelas, sinopse e botão de favoritar. |

Em todas as requisições o app mostra um indicador de carregamento. Quando algo falha, aparece uma mensagem em português e um botão **Tentar novamente**.

## Como executar

Pré-requisitos: Flutter 3.27 ou superior e um emulador ou celular Android.

```bash
flutter pub get
flutter run
```

Por padrão o app usa o backend publicado no Railway: `https://backend-som-apw-production.up.railway.app/api/`.

Para usar outro servidor, há duas opções:

- **Na hora de compilar:**
  ```bash
  flutter run --dart-define=API_URL=http://10.0.2.2:8000/api/
  ```
  `10.0.2.2` é o endereço do computador visto de dentro do emulador Android.
- **Dentro do app:** toque na engrenagem da tela de login. O endereço fica salvo no aparelho.

Para gerar o APK:

```bash
flutter build apk --release   # build/app/outputs/flutter-apk/app-release.apk
```

## Testes

```bash
flutter analyze
flutter test
```

São 22 testes. Eles usam uma API falsa (`MockClient`), então não precisam de internet. Cobrem:

- **Leitura dos filmes:** a conversão dos filmes nos dois formatos, o da API (`titulo`, `ano_lancamento`, `duracao`) e o do JSON de referência (`nome`, `ano de lançamento`, `duração`).
- **Login:** grava o JWT no aparelho, e senha errada ou falta de conexão geram uma mensagem amigável.
- **Cadastro:** campos enviados e erros de validação mostrados no campo certo.
- **Token expirado:** o app renova o token sozinho (`/api/token/refresh/`).
- **Favoritos:** adicionar e remover.
- **Fluxo completo das telas:** validação do formulário, login, carregamento, erro e "Tentar novamente", cadastro, reabrir o app já logado e logout.

## Estrutura

```text
lib/
├── main.dart                 # carrega a sessão salva e inicia o app
├── app.dart                  # MaterialApp, rotas e tema
├── app_scope.dart            # injeção dos serviços nas telas
├── config/api_config.dart    # endereço da API (Railway, --dart-define ou engrenagem)
├── core/theme/               # cores e tema ViceFlix (Montserrat, gradiente #E8729B → #FFB773)
├── core/utils/               # formatação de duração, números e iniciais
├── models/                   # Filme e Usuario
├── services/                 # ApiService (HTTP + JWT), Auth, Filmes, Favoritos, SessaoStorage
├── controllers/              # estado da sessão e dos favoritos (ChangeNotifier)
├── screens/                  # telas listadas acima
└── widgets/                  # logo, botão gradiente, pôster com fallback, cartão do filme...
```

## Integração com o backend

| Ação | Endpoint | Autenticação |
| :--- | :--- | :--- |
| Cadastro | `POST /api/usuarios/cadastro/` | Pública |
| Login | `POST /api/token/` com `username` e `password`, que devolve `access`, `refresh` e `user` | Pública |
| Renovar token | `POST /api/token/refresh/` | Pública |
| Catálogo | `GET /api/filmes/` | Pública |
| Favoritos | `GET`/`POST /api/favoritos/` e `DELETE /api/favoritos/{id}/` | `Authorization: Bearer <access>` |

Os tokens e os dados do usuário ficam no `shared_preferences`. Por isso, ao reabrir o app, ele continua logado e busca os filmes de novo na API.

---

## Relatório: configuração e execução do backend Django

### 1. Ambiente virtual Python

```bash
cd Backend
python -m venv venv
source venv/bin/activate          # Windows: .\venv\Scripts\Activate.ps1
```

### 2. Instalação do Django e do Django REST Framework

```bash
pip install -r requirements.txt
```

O arquivo instala Django, djangorestframework, djangorestframework-simplejwt (JWT), django-cors-headers, além de dj-database-url, gunicorn e whitenoise para o deploy.

### 3. Configuração do banco de dados

- **Local:** com `DEBUG=True` e sem `DATABASE_URL`, o Django usa **SQLite** (`db.sqlite3`).
- **No Railway:** a variável `DATABASE_URL` aponta para o PostgreSQL.

```bash
python manage.py migrate
python manage.py popular_filmes    # importa os filmes do JSON de referência e outros do catálogo
```

### 4. Modelos, serializers, views e rotas

| Camada | Onde fica | Conteúdo |
| :--- | :--- | :--- |
| Modelos | `produtos/models.py` | `Filme` (título, sinopse, gênero, ano de lançamento, imagem, duração, nota de 1 a 5) e `Favorito` (usuário e filme, sem repetição) |
| Serializers | `produtos/serializers.py` | `FilmeSerializer`, `FavoritoSerializer`, `CadastroMangeFlixSerializer` (valida e-mail e usuário únicos, senha forte e confirmação) e `LoginMangeFlixSerializer` (JWT por usuário ou e-mail) |
| Views | `produtos/views.py` | `FilmeViewSet` (leitura pública), `FavoritoViewSet` (só os favoritos do usuário do token), `CadastroMangeFlixView` e `LoginView` |
| Rotas | `loja/urls.py` | `api/usuarios/cadastro/`, `api/token/`, `api/token/refresh/`, `api/filmes/` e `api/favoritos/` |

### 5. Configuração da autenticação

Em `loja/settings.py` ficam o `REST_FRAMEWORK` com `JWTAuthentication` e o `SIMPLE_JWT`. O token de acesso vale 12 horas e o de renovação, 7 dias. As rotas de favoritos exigem `IsAuthenticated`. O usuário é sempre o dono do token, nunca um id enviado pelo app.

### 6. Execução e testes da API

```bash
python manage.py runserver
python manage.py test               # 13 testes automatizados
```

Testes manuais com curl:

```bash
curl -X POST http://127.0.0.1:8000/api/usuarios/cadastro/ -H "Content-Type: application/json" \
  -d '{"username":"aluno","nome":"Aluno","email":"aluno@exemplo.com","password":"SenhaForte123!","confirmacao_senha":"SenhaForte123!"}'
curl -X POST http://127.0.0.1:8000/api/token/ -H "Content-Type: application/json" \
  -d '{"username":"aluno","password":"SenhaForte123!"}'
curl http://127.0.0.1:8000/api/filmes/
```

### 7. Integração do app Flutter com o backend

1. O `ApiService` (`lib/services/api_service.dart`) monta as URLs a partir de `ApiConfig`. Ele envia JSON, acrescenta o cabeçalho `Authorization: Bearer` nas rotas protegidas e converte os erros do DRF em mensagens em português.
2. Com o backend no computador, rode o app com `--dart-define=API_URL=http://10.0.2.2:8000/api/` (emulador). Num celular físico, use o IP do computador na rede e libere esse host em `ALLOWED_HOSTS`.
3. Em produção, o app usa o domínio público do Railway (`*.up.railway.app`). O endereço `*.railway.internal` só funciona entre serviços dentro do Railway e não é acessível pelo celular.
