# Dicionário de Dados — Bravo Marketplace

Este documento reúne as regras de negócio, a estrutura esperada de tabelas/views e as definições dos principais indicadores (KPIs) utilizados no projeto **Bravo Marketplace**, alinhados aos protótipos de tela do Excalidraw.

> **Nota de governança:** Como o JSON do Excalidraw não traz DDL/SQL do warehouse nem fórmulas DAX literais, as estruturas de tabelas e expressões abaixo refletem a modelagem semântica esperada pelo dashboard e devem ser ajustadas caso os nomes físicos das colunas/views no seu ambiente difiram.

---

## 1. Visão Geral do Modelo (Fato e Dimensões)

O modelo segue o padrão *Star Schema* (esquema estrela), separando eventos transacionais (fatos) de entidades descritivas e calendário (dimensões):

### 1.1 Tabelas / Views Fato

| Tabela / View | Grão | Descrição | Campos-chave / Uso nos wireframes |
| :--- | :--- | :--- | :--- |
| `fact_pedidos` (ou `vw_pedidos`) | 1 linha por pedido | Cabeçalho e ciclo de vida do pedido (faturamento, cancelamento, prazos de entrega). | `order_id`, `customer_id`, `order_status`, `order_purchase_timestamp`, `order_delivered_customer_date`, `order_estimated_delivery_date`, `valor_pedido` |
| `fact_itens_pedido` | 1 linha por item do pedido | Detalhamento comercial de produtos vendidos, preços e frete. | `order_id`, `order_item_id`, `product_id`, `price`, `freight_value`, `quantidade` |
| `fact_pagamentos` | 1 linha por transação/parcela de pagamento | Meios de pagamento utilizados e parcelamento. | `order_id`, `payment_type` (`credit_card`, `boleto`, `voucher`, `debit_card`), `payment_installments`, `payment_value` |
| `fact_avaliacoes` | 1 linha por avaliação | Notas e comentários qualitativos pós-compra. | `review_id`, `order_id`, `review_score`, `review_comment_message`, `review_creation_date` |

### 1.2 Tabelas / Dimensões

| Tabela / View | Chave Primária | Descrição | Uso nos wireframes |
| :--- | :--- | :--- | :--- |
| `dim_clientes` | `customer_id` (e/ou `customer_unique_id`) | Cadastro e localização do cliente para análises geográficas e recorrência. | `customer_state`, `customer_city`, identificador único de cliente |
| `dim_produtos` | `product_id` | Catálogo de produtos e categorização comercial. | `product_category_name` (agrupamentos Top 5 / Top 10 e `"Outras"`) |
| `dim_calendario` | `data_key` / `data` | Tabela calendário contínua para segmentação temporal e comparações *Head-to-Head*. | `ano`, `mes`, `ano_mes`, `trimestre` |

---

## 2. Métricas e Indicadores (KPIs)

### 2.1 Visão Executiva
* **Faturamento Total:** Soma do valor financeiro dos pedidos válidos/faturados no período selecionado (respeitando filtros de ano e geografia).
* **Volume de Pedidos Faturados:** Contagem distinta de pedidos (`COUNTD(order_id)`) faturados/concluídos no recorte.
* **Ticket Médio:** Razão entre o **Faturamento Total** e o **Volume de Pedidos Faturados** ($\text{Faturamento Total} / \text{Pedidos Faturados}$).
* **Nota Média de Satisfação:** Média aritmética de `review_score` associada aos pedidos do período.

### 2.2 Visão Produtos
* **Total de Itens Vendidos:** Soma das quantidades/linhas de itens comercializados (`fact_itens_pedido`) em pedidos válidos.
* **Total de Categorias Ativas:** Contagem distinta de categorias de produtos com ao menos uma venda/registro no período.
* **Taxa de Cancelamento (%):** Percentual de pedidos com status cancelado (ou devolvido/cancelado conforme regra do projeto) sobre o total de pedidos no período.

### 2.3 Visão Financeira
* **Parcelamento Médio:** Média de `payment_installments` nos pedidos/pagamentos (geralmente segmentável por meio de pagamento, como cartão de crédito).
* **Total de Pedidos Cancelados:** Contagem distinta de pedidos cancelados no período.
* **Valor Total Perdido em Cancelamentos:** Soma do valor monetário dos pedidos cancelados (receita não realizada / impacto financeiro do cancelamento).
* **Participação no Faturamento por Meio de Pagamento:** Distribuição percentual e absoluta do valor por método (`Cartão de Crédito`, `Boleto`, `Voucher` e `Débito`).

### 2.4 Visão Clientes
* **Total de Clientes Únicos:** Contagem distinta de clientes reais (preferencialmente via chave única de pessoa/cliente, evitando duplicidade por endereço/pedido).
* **Taxa de Recompra (%):** Proporção de clientes únicos que realizaram **2 ou mais pedidos** em relação ao total de clientes únicos (ou clientes recorrentes no período conforme janela definida).
* **Nota Média Geral (Review Score):** Média geral das avaliações recebidas.
* **% de Satisfação (CSAT):** Percentual de avaliações consideradas satisfatórias (ex.: `review_score >= 4` ou `== 5` sobre o total de respostas válidas — confirmar a régua exata no relatório).

### 2.5 Visão Logística
* **Taxa de Entrega no Prazo:** Percentual de pedidos entregues em que `order_delivered_customer_date <= order_estimated_delivery_date` sobre o total de pedidos entregues com data válida.
* **Atraso Médio (dias):** Média da diferença em dias entre a data de entrega real e a data estimada, considerando pedidos atrasados (ou métrica assinada conforme regra de negócio).
* **Total Pedidos Entregues:** Contagem distinta de pedidos com entrega concluída.
* **Satisfação Frete/Prazo:** Cruzamento/média de avaliação (`review_score`) comparando entregas no prazo vs. atrasadas (e incidência proporcional de atrasos por UF).

### 2.6 Análise Head-to-Head
* Comparação lado a lado dos KPIs principais entre dois períodos selecionados (ex.: Ano A vs. Ano B ou intervalo customizado), destacando variação absoluta e/ou percentual.

---

## 3. Regras de Visualização e Consistência (Wireframes)

* **Filtro global:** Segmentação por **Ano** presente no cabeçalho das visões analíticas.
* **Agrupamento de cauda longa:** Rankings de categorias em gráficos temporais ou por estado limitam os destaques (Top 5 / Top 10) e consolidam o restante em **`"Outras"`**.
* **Feedback qualitativo:** Temas recorrentes de `review_comment_message` contrastam menções positivas e críticas para apoio operacional.
