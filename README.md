# PokerMetrics

Aplicação completa para gerenciamento de bankroll, resultados e desempenho em poker.

## Stack

| Camada | Tecnologia |
|---|---|
| Mobile | Flutter 3.x + Dart |
| Backend | Java 21 + Spring Boot 3 |
| Banco de dados | PostgreSQL 16 |
| Autenticação | JWT (access + refresh tokens) |
| Migrations | Flyway |
| Containerização | Docker Compose |

---

## Pré-requisitos

- Java 21+
- Maven 3.9+
- Flutter 3.19+
- Docker & Docker Compose
- PostgreSQL 16 (ou use o Docker Compose)

---

## Rodando o Backend

### Opção 1 — Docker Compose (recomendado)

```bash
# Na raiz do projeto
docker compose up -d
```

A API estará disponível em `http://localhost:8080/api`  
Swagger UI: `http://localhost:8080/api/swagger-ui.html`

### Opção 2 — Local (com PostgreSQL instalado)

```bash
cd backend

# Configure as variáveis de ambiente
export DATABASE_URL=jdbc:postgresql://localhost:5432/pokermetrics
export DATABASE_USERNAME=postgres
export DATABASE_PASSWORD=postgres
export JWT_SECRET=sua-chave-secreta-muito-longa-aqui

# Compile e rode
mvn clean package -DskipTests
java -jar target/pokermetrics-api-1.0.0-SNAPSHOT.jar
```

---

## Rodando o Flutter

```bash
cd flutter_app

# Instalar dependências
flutter pub get

# Gerar código (Riverpod, JSON, Freezed)
flutter pub run build_runner build --delete-conflicting-outputs

# Rodar no emulador/dispositivo
flutter run

# Rodar com URL personalizada da API
flutter run --dart-define=API_BASE_URL=http://SEU_IP:8080/api
```

> **Nota Android Emulator**: use `http://10.0.2.2:8080/api` para acessar o localhost da máquina host.  
> **Nota iOS Simulator**: use `http://localhost:8080/api`.

---

## Variáveis de ambiente (Backend)

| Variável | Padrão | Descrição |
|---|---|---|
| `DATABASE_URL` | `jdbc:postgresql://localhost:5432/pokermetrics` | URL JDBC do PostgreSQL |
| `DATABASE_USERNAME` | `postgres` | Usuário do banco |
| `DATABASE_PASSWORD` | `postgres` | Senha do banco |
| `JWT_SECRET` | *(valor padrão inseguro)* | Chave secreta para assinar JWTs (mude em produção!) |
| `PORT` | `8080` | Porta HTTP |
| `CORS_ORIGINS` | `http://localhost:3000,...` | Origens permitidas pelo CORS |

---

## Estrutura de pastas

```
pokermetrics/
├── backend/                  # Spring Boot API
│   ├── src/main/java/com/pokermetrics/
│   │   ├── config/           # SecurityConfig, CORS
│   │   ├── controller/       # REST controllers
│   │   ├── service/          # Business logic
│   │   ├── repository/       # JPA repositories
│   │   ├── entity/           # JPA entities
│   │   ├── dto/              # Request/Response DTOs
│   │   ├── security/         # JWT filter & service
│   │   ├── enums/            # TournamentType, Period, etc.
│   │   └── exception/        # Global error handling
│   └── src/main/resources/
│       ├── application.yml
│       └── db/migration/     # Flyway SQL scripts
│
├── flutter_app/              # Flutter mobile app
│   └── lib/
│       ├── core/
│       │   ├── theme/        # AppTheme, AppColors
│       │   ├── network/      # Dio client + auth interceptor
│       │   └── router/       # go_router config
│       ├── features/
│       │   ├── auth/         # Login, Register, AuthProvider
│       │   ├── bankroll/     # Dashboard, charts, metrics
│       │   ├── tournaments/  # CRUD, detail, add form
│       │   ├── performance/  # Stats, ROI, ITM
│       │   ├── history/      # List + filters
│       │   └── settings/     # Preferences, dark mode
│       └── shared/
│           └── widgets/      # PmTextField, PmButton, skeletons
│
└── docker-compose.yml
```

---

## Endpoints principais

| Método | Endpoint | Descrição |
|---|---|---|
| POST | `/api/auth/register` | Cadastro |
| POST | `/api/auth/login` | Login |
| POST | `/api/auth/refresh` | Renovar token |
| GET | `/api/dashboard?period=30D` | Dashboard + gráfico |
| GET | `/api/bankroll/history?period=30D` | Histórico de bankroll |
| GET | `/api/performance?period=30D` | Desempenho e métricas |
| GET | `/api/risk-analysis` | Análise de risco e buy-in recomendado |
| POST | `/api/tournaments` | Adicionar torneio |
| GET | `/api/tournaments` | Listar torneios (paginado, com filtros) |
| PUT | `/api/tournaments/{id}` | Editar torneio |
| DELETE | `/api/tournaments/{id}` | Excluir torneio |
| GET | `/api/settings` | Configurações do usuário |
| PUT | `/api/settings` | Atualizar configurações |

---

## Fórmulas de cálculo

```
Lucro líquido   = Σ(prêmios) − Σ(buy-ins × entries)
ROI             = (lucro / total investido) × 100
ABI             = total investido / nº de torneios
ITM             = (torneios com prêmio / total) × 100
Bankroll atual  = bankroll inicial + lucro líquido
Buy-in recomendado = bankroll atual / 100
```

**Classificação de risco:**

| Nível | Buy-ins disponíveis |
|---|---|
| Conservador | ≥ 150 |
| Recomendado | 85 – 149 |
| Agressivo | 30 – 84 |
| Alto risco | < 30 |

---

## Rodando os testes

```bash
# Backend
cd backend
mvn test

# Flutter
cd flutter_app
flutter test
```

---

## Deploy em produção

1. Configure as variáveis de ambiente com valores seguros
2. Use um `JWT_SECRET` com pelo menos 64 caracteres aleatórios
3. Use HTTPS (Nginx reverse proxy ou serviço gerenciado)
4. Configure backups do PostgreSQL
5. Supabase, Railway ou Render funcionam bem para hospedar o backend gratuitamente

---

## Próximos passos sugeridos

- [ ] Push notifications para metas atingidas
- [ ] Exportar histórico em CSV/PDF
- [ ] Suporte a multi-currency com cotação em tempo real
- [ ] Comparar desempenho por plataforma
- [ ] Gráfico de distribuição de resultados (histogram)
- [ ] Modo offline com sincronização
# PokerMetrics
