# EatUP — Ecossistema de Gestão de Restaurante Real-time

O **EatUP** é uma solução completa para digitalização de restaurantes, permitindo o controle de mesas, pedidos de garçons e cardápio digital para clientes, tudo sincronizado em tempo real via WebSockets.

## 🚀 Estrutura do Projeto

O ecossistema é dividido em 4 módulos principais:

*   **`websc/` (Servidor):** O coração do sistema. Um servidor WebSocket em Python que gerencia o estado das mesas e sincroniza todos os dispositivos.
*   **`lab/` (Desktop Admin/Caixa):** Aplicativo Flutter Desktop para gestão total: mapa de mesas, cadastro de produtos e geração de QR Codes com tokens de segurança.
*   **`garcom/` (App Garçom):** Aplicativo Flutter Mobile para que os garçons realizem pedidos de forma ágil e sem papel.
*   **`cardapio/` (Web Cliente):** Interface web moderna para o cliente final consultar o menu em tempo real diretamente do celular.

## 🛠️ Tecnologias Utilizadas

*   **Frontend Mobile/Desktop:** [Flutter](https://flutter.dev)
*   **Backend:** [Python](https://www.python.org) com `websockets`
*   **Web Cliente:** HTML5, CSS3 e JavaScript Nativo
*   **Comunicação:** WebSockets (JSON)

## 🏁 Como Iniciar

### 1. Inicie o Servidor
Navegue até a pasta do servidor e execute:
```bash
python websc/servidor_ws.py
```

### 2. Execute o Dashboard (Caixa)
Na pasta `lab/`, execute:
```bash
flutter run -d windows
```

### 3. Execute o App do Garçom
Na pasta `garcom/`, execute:
```bash
flutter run
```

### 4. Cardápio Digital
Basta abrir o arquivo `cardapio/cardapio.html` em qualquer navegador ou acessá-lo via rede local.

---
## 📋 Documentação Detalhada
Para informações sobre Requisitos Funcionais e Não Funcionais, consulte o arquivo [DOCUMENTACAO_SISTEMA.md](./DOCUMENTACAO_SISTEMA.md).
