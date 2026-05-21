📚 Sistema de Gerenciamento de Coleções

Aplicativo desenvolvido em Flutter para gerenciamento de coleções pessoais, permitindo cadastrar, organizar, visualizar e controlar itens de diferentes categorias como livros, jogos, filmes, miniaturas, action figures, moedas, cartas, tênis, camisetas, entre outros.

---

# 🎯 Objetivo do Projeto

O objetivo do aplicativo é substituir controles feitos em papel, planilhas ou anotações, oferecendo uma solução digital organizada e intuitiva para colecionadores.

O sistema permite:

- cadastrar itens;
- editar informações;
- excluir registros;
- pesquisar itens;
- aplicar filtros;
- acompanhar status da coleção;
- controlar valores investidos;
- visualizar estatísticas gerais.

---

# 🛠️ Tecnologias Utilizadas

- Flutter
- Dart
- SQLite
- Provider
- Material Design 3

---

# 📁 Estrutura do Projeto

```bash
lib/
│
├── models/
│   └── item_colecao.dart
│
├── providers/
│   └── colecao_provider.dart
│
├── services/
│   └── database_service.dart
│
├── screens/
│   ├── dashboard_screen.dart
│   ├── lista_itens_screen.dart
│   ├── detalhe_item_screen.dart
│   └── form_item_screen.dart
│
├── utils/
│   └── tema.dart
│
└── main.dart
```

---

# ⚙️ Funcionalidades

## ✅ CRUD Completo

O sistema permite:

- Criar itens
- Listar itens
- Atualizar itens
- Excluir itens

---

## 🔎 Busca e Filtros

O aplicativo possui:

- busca por nome;
- filtro por categoria;
- filtro por status;
- filtro por raridade.

---

## 📊 Dashboard

O painel principal exibe:

- total de itens;
- itens na coleção;
- itens desejados;
- itens emprestados;
- valor total investido;
- valor estimado da coleção;
- itens repetidos;
- quantidade por categoria.

---

## 🖼️ Imagens

Cada item pode possuir uma imagem personalizada armazenada localmente.

---

## 💾 Persistência de Dados

Os dados são armazenados localmente utilizando SQLite.

As informações permanecem salvas mesmo após fechar o aplicativo.

---

# ▶️ Como Executar o Projeto

## 1. Instalar o Flutter

Download oficial:

https://flutter.dev/docs/get-started/install

---

## 2. Clonar o Projeto

```bash
git clone URL_DO_REPOSITORIO
```

Ou baixar o projeto compactado.

---

## 3. Abrir no VS Code

Abra a pasta do projeto no Visual Studio Code.

---

## 4. Instalar Dependências

No terminal execute:

```bash
flutter pub get
```

---

# ▶️ Executar no Chrome

```bash
flutter run -d chrome
```

---

# ▶️ Executar no Windows Desktop

## Requisitos

Instalar:

- Visual Studio Community
- Desenvolvimento para Desktop com C++

Download:

https://visualstudio.microsoft.com/pt-br/vs/community/

---

## Depois executar:

```bash
flutter run -d windows
```

---

# 🗄️ Banco de Dados

O aplicativo utiliza SQLite local.

O banco é criado automaticamente na primeira execução do sistema.

Tabela principal:

```sql
collection_items
```

---

# 📌 Regras de Negócio

O sistema permite:

- diferenciar itens da coleção e lista de desejos;
- identificar itens vendidos;
- identificar itens emprestados;
- identificar itens trocados;
- controlar itens repetidos;
- calcular valor investido;
- calcular valor estimado da coleção.

---

# 🎨 Interface

A interface foi desenvolvida utilizando Material Design 3 com foco em:

- organização visual;
- facilidade de uso;
- navegação intuitiva;
- responsividade.

---

# 📷 Evidências do Funcionamento

Durante os testes foram validadas as seguintes operações:

- cadastro;
- edição;
- exclusão;
- busca;
- filtros;
- persistência SQLite;
- atualização automática da lista.

---

# 🚧 Melhorias Futuras

Possíveis melhorias futuras:

- autenticação de usuários;
- backup em nuvem;
- sincronização online;
- exportação PDF;
- gráficos avançados;
- favoritos;
- scanner de código de barras;
- integração com APIs externas.

---

# 👨‍💻 Autor

Rickelmy Ferreira de Souza Ribeiro

Curso: Análise e Desenvolvimento de Sistemas  
Instituição: UNINTER
