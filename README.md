# Lista 3 — Persistência de Dados com Flutter

Exercícios práticos de persistência de dados em Flutter: JSON local, backend Node.js e SQLite.

---

## Estrutura dos Projetos

```
lista-3/
├── exercise1_user_profile/        # Perfil de Usuário (Flutter + Node.js)
│   ├── backend/                   # API REST em Node.js/Express
│   └── lib/main.dart              # App Flutter
├── exercise2_expense_manager/     # Gerenciador de Despesas (Flutter + JSON local)
├── exercise3_attendance_register/ # Registro de Frequência (Flutter + SQLite)
├── exercise4_inventory_control/   # Controle de Estoque (Flutter + SQLite)
└── README.md
```

---

## Exercício 1 — Perfil de Usuário

**Tecnologias:** Flutter · Node.js · Express · JSON

### Descrição

Interface Flutter com campos de **nome** e **e-mail**. Os dados são persistidos em um **arquivo JSON no servidor Node.js**, que expõe uma API REST. Ao reiniciar o app, o perfil é carregado automaticamente do backend.

### Atendimento às especificações

| Requisito | Atendido |
|---|---|
| Interface para capturar nome e e-mail | ✅ |
| Dados persistidos em arquivo JSON | ✅ (no servidor) |
| Ao reiniciar, carrega e exibe as informações | ✅ |
| Backend em Node.js | ✅ |

### Como rodar

#### 1. Iniciar o backend

```bash
cd exercise1_user_profile/backend
npm install       # apenas na primeira vez
npm start
# Servidor rodando em http://localhost:3001/profile
```

#### 2. Iniciar o app Flutter

```bash
cd exercise1_user_profile
flutter pub get   # apenas na primeira vez
flutter run
```

> **Dispositivo físico:** altere a constante `_baseUrl` em `lib/main.dart` para o IP da sua máquina (ex: `http://192.168.1.10:3001`).

### Endpoints da API

| Método | Rota | Descrição |
|---|---|---|
| `GET` | `/profile` | Retorna o perfil salvo |
| `POST` | `/profile` | Salva `{ "name": "...", "email": "..." }` |

---

## Exercício 2 — Gerenciador de Despesas

**Tecnologias:** Flutter · `path_provider` · JSON local

### Descrição

Permite adicionar gastos com **descrição** e **valor**. A lista completa é salva e recuperada de um único arquivo `expenses.json` no diretório de documentos do dispositivo. Exibe histórico de gastos com total acumulado e permite remover itens.

### Atendimento às especificações

| Requisito | Atendido |
|---|---|
| Adicionar descrição e valor de cada gasto | ✅ |
| Lista armazenada em arquivo JSON único | ✅ |
| Recupera e exibe histórico de gastos salvos | ✅ |

### Como rodar

```bash
cd exercise2_expense_manager
flutter pub get   # apenas na primeira vez
flutter run
```

---

## Exercício 3 — Registro de Frequência

**Tecnologias:** Flutter · `sqflite` · SQLite

### Descrição

Lista de presença que permite **inserir nomes** e visualizá-los em uma lista. Todos os dados são armazenados obrigatoriamente em banco de dados **SQLite** (`attendance.db`), garantindo persistência entre sessões.

### Atendimento às especificações

| Requisito | Atendido |
|---|---|
| Inserção de nomes pela interface | ✅ |
| Visualização da lista de nomes | ✅ |
| Dados armazenados em SQLite | ✅ |
| Persistência dos nomes inseridos | ✅ |

### Como rodar

```bash
cd exercise3_attendance_register
flutter pub get   # apenas na primeira vez
flutter run
```

### Localização do banco de dados

O arquivo `attendance.db` é criado automaticamente pelo `sqflite` na primeira execução. Caminho confirmado via `adb`:

| Plataforma | Caminho |
|---|---|
| Android emulator/device | `/data/data/com.fatec.attendance_register/app_flutter/attendance.db` |
| iOS Simulator | `~/Library/Developer/CoreSimulator/Devices/<id>/data/Containers/Data/Application/<id>/Documents/attendance.db` |

Para inspecionar via adb (emulador Android):

```bash
adb shell "run-as com.fatec.attendance_register find /data/data/com.fatec.attendance_register -name '*.db'"
# /data/data/com.fatec.attendance_register/app_flutter/attendance.db
```

---

## Exercício 4 — Controle de Estoque

**Tecnologias:** Flutter · `sqflite` · SQLite

### Descrição

Cadastro de mercadorias com **nome do produto** e **quantidade**. Utiliza **SQLite** para todas as operações (salvar, buscar, atualizar e excluir). Exibe os itens em lista ordenada por nome, indica visualmente produtos sem estoque e permite editar a quantidade.

### Atendimento às especificações

| Requisito | Atendido |
|---|---|
| Cadastrar nome do produto e quantidade | ✅ |
| Salvar itens usando SQLite | ✅ |
| Buscar e exibir itens em listagem | ✅ |
| Editar quantidade e excluir produto | ✅ (extra) |

### Como rodar

```bash
cd exercise4_inventory_control
flutter pub get   # apenas na primeira vez
flutter run
```

### Localização do banco de dados

O arquivo `inventory.db` é criado automaticamente pelo `sqflite` via `getApplicationDocumentsDirectory()` na primeira execução do app. Estrutura da tabela:

```sql
CREATE TABLE products (
  id       INTEGER PRIMARY KEY AUTOINCREMENT,
  name     TEXT    NOT NULL,
  quantity INTEGER NOT NULL
)
```

| Plataforma | Caminho |
|---|---|
| Android emulator/device | `/data/data/com.fatec.inventory_control/app_flutter/inventory.db` |
| iOS Simulator | `~/Library/Developer/CoreSimulator/Devices/<id>/data/Containers/Data/Application/<id>/Documents/inventory.db` |

Para confirmar e inspecionar via adb (emulador Android):

```bash
# Verificar existência do arquivo
adb shell "run-as com.fatec.inventory_control find /data/data/com.fatec.inventory_control -name '*.db'"
# /data/data/com.fatec.inventory_control/app_flutter/inventory.db

# Consultar os dados diretamente
adb shell "run-as com.fatec.inventory_control sqlite3 /data/data/com.fatec.inventory_control/app_flutter/inventory.db 'SELECT * FROM products;'"
```

> O banco só é criado após o primeiro `flutter run` e abertura do app.

---

## Requisitos Gerais

- Flutter SDK ≥ 3.x (`flutter --version`)
- Node.js ≥ 18 e npm (apenas exercício 1)
- Emulador Android/iOS ou dispositivo físico conectado

### Verificar dispositivos disponíveis

```bash
flutter devices
```
