# Arquitetura ERP com Persistência Poliglota

Este projeto apresenta a divisão de um sistema **ERP** em três contextos de negócio (**Financeiro**, **Estoque** e **Vendas**), aplicando **Persistência Poliglota** e **Domain-Driven Design (DDD)** para escolher o SGBD mais adequado a cada necessidade.

## 1. Contextos, Entidades e Escolha de SGBD

- **Contexto Financeiro (`/financeiro` — PostgreSQL / Relacional)**
  - **Limites:** emissão e controle de faturas, saldos financeiros, pagamentos, estornos e conferência contábil.
  - **Entidades principais:** `Fatura`, `ClienteSaldo`, `Pagamento`.
  - **Justificativa:** operações financeiras exigem consistência forte, integridade e transações ACID (`BEGIN`, `COMMIT`, `ROLLBACK`) para não perder registros nem aprovar cobranças sem saldo.

- **Contexto de Estoque (`/estoque` — MongoDB / NoSQL Documentos)**
  - **Limites:** catálogo de itens, disponibilidade em estoque e especificações técnicas por tipo de produto.
  - **Entidades principais:** `Produto`, `MovimentacaoEstoque`.
  - **Justificativa:** produtos de um ERP têm atributos muito diferentes (um celular tem tela, RAM e bateria; uma camiseta tem tamanho, cor e material). Um banco orientado a documentos suporta estruturas variáveis sem criar várias tabelas extras ou `JOIN`s complexos.

- **Contexto de Vendas (`/vendas` — Redis / NoSQL Chave-Valor em Memória)**
  - **Limites:** sessão ativa do usuário, montagem rápida do carrinho de compras, alteração de quantidades e início do pedido.
  - **Entidades principais:** `CarrinhoSessao`, `ItemCarrinho`.
  - **Justificativa:** o carrinho sofre leituras e escritas frequentes durante a navegação. Armazenar em memória garante baixa latência, alivia o banco principal e permite expirar carrinhos abandonados automaticamente via `TTL` (`EXPIRE`).

## 2. Integração Assíncrona Entre os Contextos

Quando o cliente finaliza a compra no contexto de **Vendas (Redis)**:

1. O serviço de **Vendas** consolida os itens do carrinho, cria o pedido e publica um evento assíncrono (por exemplo, `VendaFinalizada` em uma fila/broker como RabbitMQ ou Kafka), removendo o carrinho temporário do Redis (`DEL`).
2. O contexto de **Estoque (MongoDB)** consome o evento `VendaFinalizada` e dá baixa na `quantidade` dos produtos comprados.
3. O contexto **Financeiro (PostgreSQL)** consome o mesmo evento para gerar a `Fatura` e debitar o valor dentro de uma transação ACID (`BEGIN` / `COMMIT` ou `ROLLBACK`).

Comunicar por eventos assíncronos evita que um contexto trave o outro e mantém cada banco focado no seu papel.

## 3. Reflexão: O que é Persistência Poliglota?

**Persistência Poliglota (*Polyglot Persistence*)** é o uso de diferentes tipos de banco de dados dentro de uma mesma aplicação, escolhendo cada tecnologia de acordo com o tipo de dado, o padrão de acesso e o nível de consistência exigido.

Grandes sistemas como ERPs e E-commerces não usam um único banco para tudo porque cada parte tem prioridades diferentes (por exemplo, consistência transacional no Financeiro, flexibilidade de atributos no Estoque e alta velocidade com expiração no Carrinho). Usar o banco certo para cada problema reduz gargalos de performance e simplifica a modelagem.