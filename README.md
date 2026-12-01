# Abrigo Patinhas – App de adoção de cães e gatos (Flutter + Docker)

Aplicativo móvel que lista animais de um abrigo fictício. Na Avaliação II os dados
estáticos em JSON foram substituídos por um back-end em containers Docker.

## Funcionalidades
- Lista de animais com **lazy-loading** (15 por vez, conforme a rolagem)
- Tela de detalhes (porte, temperamento, história)
- Sem login: visualiza lista e detalhes
- Com login: favorita/desfavorita animais (salvo no banco)
- Usuário de teste: `admin` / `1234`

## Arquitetura

| Container | Tecnologia | Porta | Função |
|---|---|---|---|
| `db` | PostgreSQL 16 | interna | animais, usuários e favoritos |
| `animais` | Python / FastAPI | 8001 | lista paginada e detalhes |
| `autenticacao` | Python / FastAPI | 8002 | login com token JWT |
| `favoritos` | Python / FastAPI | 8003 | favoritos do usuário logado |
| `arquivos` | Nginx | 8080 | servidor das imagens |

Os três serviços compartilham o mesmo banco. As credenciais no `docker-compose.yml`
são apenas para o ambiente de desenvolvimento do trabalho.

## Como executar

Requisitos: Docker (Docker Desktop), Flutter SDK e Android Studio.

### 1. Back-end
```bash
cd backend
docker compose up --build
```
Para conferir no navegador:
- http://localhost:8001/animais
- http://localhost:8001/docs (também nas portas 8002 e 8003)
- http://localhost:8080/imagens/thor.jpg

### 2. Aplicativo
Em outro terminal, na raiz do projeto:
```bash
flutter pub get
flutter run
```
No emulador Android nada precisa ser configurado (`10.0.2.2` aponta para o computador).
Em celular físico, na mesma rede Wi-Fi, informe o IP do computador:
```bash
flutter run --dart-define=HOST=192.168.0.10
```

### Comandos úteis
```bash
docker compose ps                 # containers em execução
docker compose logs -f animais    # ver cada página sendo pedida
docker compose down               # parar
docker compose down -v            # parar e apagar o banco (recria pelo init.sql)
```

## API

| Método | Rota | Descrição |
|---|---|---|
| GET | `:8001/animais?pagina=1&limite=15` | página da lista |
| GET | `:8001/animais/{id}` | detalhes |
| POST | `:8002/login` | recebe `usuario` e `senha`, devolve o token |
| GET | `:8003/favoritos` | favoritos (exige token) |
| PUT / DELETE | `:8003/favoritos/{id}` | marca / desmarca (exige token) |

## Estrutura
- `lib/services/api.dart` – chamadas HTTP ao back-end
- `lib/models/animal.dart` – modelos
- `lib/state/app_state.dart` – sessão e favoritos
- `lib/screens/` – telas de lista, detalhes e login
- `backend/` – `docker-compose.yml`, serviços, banco e imagens
