# 📋 Documentação do Ecossistema EatUP

Esta documentação descreve a arquitetura, as tecnologias e os requisitos do sistema de gestão de restaurantes EatUP.

---

## 1. Visão Geral da Arquitetura
O sistema opera em uma topologia em estrela, utilizando o protocolo **WebSocket** para comunicação bidirecional de baixa latência. O servidor central gerencia o estado das mesas e sincroniza todos os clientes conectados em tempo real.

### Componentes do Ecossistema:
*   **EatUP Server (Backend):** Núcleo desenvolvido em Python que centraliza as conexões, o estado das mesas e o catálogo de produtos.
*   **EatUP Desktop (Gestão & Caixa):** Aplicação para administração desenvolvida em Flutter, responsável pelo cadastro de produtos, fechamento de contas e geração de tokens de segurança.
*   **EatUP Garçom (Operacional Mobile):** Aplicativo móvel em Flutter para que a equipe de salão realize pedidos de forma ágil.
*   **Cardápio Digital (Interface Web):** Interface responsiva em HTML/JavaScript que permite ao cliente visualizar o catálogo diretamente de seu dispositivo via QR Code.

---

## 2. Requisitos Funcionais (RF)
*   **RF01 - Lançamento de Pedidos em Tempo Real:** O sistema deve permitir que o garçom adicione itens às mesas, com atualização imediata para todos os outros módulos.
*   **RF02 - Monitoramento de Mesas (Dashboard):** O painel administrativo deve exibir visualmente o status (aberta/fechada) e o consumo detalhado de todas as mesas.
*   **RF03 - Geração de QR Codes com Token:** O sistema deve gerar QR Codes únicos para cada mesa, contendo um token de validação para o acesso do cliente.
*   **RF04 - Gestão de Catálogo Dinâmico:** O sistema deve permitir o gerenciamento de produtos (preço, categoria, descrição) e propagar alterações automaticamente.
*   **RF05 - Fechamento e Liberação de Mesa:** O operador de caixa deve ser capaz de finalizar o atendimento, zerar o consumo e liberar a mesa para novos clientes.

---

## 3. Requisitos Não Funcionais (RNF)
*   **RNF01 - Baixa Latência (Performance):** A comunicação via WebSocket deve garantir sincronização de dados entre dispositivos em menos de 200ms.
*   **RNF02 - Segurança de Acesso (Integridade):** O acesso ao cardápio digital deve ser restrito através de tokens válidos para evitar pedidos externos não autorizados.
*   **RNF03 - Responsividade (Usabilidade):** A interface web do cliente deve ser totalmente adaptável a diferentes tamanhos de tela (Mobile-First).
*   **RNF04 - Disponibilidade Local:** O sistema deve ser capaz de operar em rede local (Intranet) de forma independente de conexão com a internet externa.
*   **RNF05 - Escalabilidade de Conexões:** O servidor deve gerenciar múltiplas conexões simultâneas de forma assíncrona, mantendo a estabilidade do sistema.

---

## 4. Protocolo de Comunicação (JSON)
| Evento | Origem | Descrição |
| :--- | :--- | :--- |
| `identificar` | Cliente | Define o perfil do cliente conectado (caixa, garçom ou cardápio). |
| `pedido_novo` | Garçom/Web | Adiciona um ou mais itens a uma mesa específica. |
| `mesa_atualizada`| Servidor | Notifica todos os módulos sobre alterações de consumo ou status de uma mesa. |
| `estado_completo`| Servidor | Envia o catálogo atualizado e o status de todo o salão para sincronização inicial. |

---
*Documentação técnica consolidada do projeto EatUP.*
