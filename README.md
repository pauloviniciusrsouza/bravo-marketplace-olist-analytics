# 🛒 Bravo Marketplace — E-Commerce Analytics (Olist)

Uma solução *end-to-end* de Business Intelligence desenvolvida para analisar a **eficiência operacional, logística (SLA), financeira, de produtos e de satisfação de clientes** de um grande e-commerce brasileiro (**Bravo Marketplace**), utilizando o dataset público da **Olist**.

<p align="center"> <img width="768" height="431" alt="img_dashboard_powerbi" src="https://github.com/user-attachments/assets/88834d98-d1bc-412d-bde2-7e2c34b56336"/> </p>

---

💡 **Experimente na prática!** Você não precisa baixar nenhuma base de dados para navegar no painel. Acesse a versão interativa diretamente na web pelo link abaixo:

[`🌐 Acesse o Dashboard Interativo`](https://app.powerbi.com/view?r=eyJrIjoiOWVhMTdiNjgtN2FkZC00YzhhLWE1YTQtM2NjNzRlZTcxOTMyIiwidCI6IjliODhkOWRhLWYxN2QtNDgyYy1hZmQxLTU0M2IwYTMyYmI4MyJ9&pageName=97bafde0ce0154e9697a)

[`📁 Acesse o Repositório no GitHub`](https://github.com/pauloviniciusrsouza/bravo-marketplace-olist-analytics.git)

[`📽️ Assista ao Tour no YouTube`](https://youtu.be/h-nmVlPupj8?si=t4PGBTcQ0XEWEL7X)

---

## 📌 1. Visão Geral do Projeto

No mercado de e-commerce, equilibrar crescimento de receita com eficiência logística, controle de cancelamentos e satisfação do cliente é essencial para a sustentabilidade do negócio.

Desenvolvi este **Dashboard Executivo e Interativo** no Power BI — abastecido por uma arquitetura dimensional modelada no **PostgreSQL** — para responder às seguintes perguntas estratégicas de negócio:

* Qual é o panorama geral de faturamento, volume de pedidos, ticket médio e satisfação ao longo do tempo?
* Quais categorias concentram o maior impacto comercial e quais geram maior perda por cancelamento?
* Quais métodos de pagamento prevalecem nas compras e qual é o comportamento de parcelamento?
* Qual é o perfil regional dos compradores, a taxa de recompra e os principais temas citados nas avaliações (*review_comment_message*)?
* Os pedidos estão sendo entregues dentro do prazo previsto (SLA) e como os atrasos impactam a nota de satisfação dos clientes?
* Como o desempenho evolui ao comparar dois recortes temporais distintos (**Período A vs. Período B**)?

---

## 🎨 2. Design, Prototipação & Navegação

### 🖌️ Prototipação e Identidade Visual
Antes de construir os visuais no Power BI, planejei a estrutura de navegação lateral e os blocos analíticos no **Excalidraw**, apoiado por documentação e roteiro de SQL no **Notion** e acabamento de interface no **Canva**.

<p align="center"> <img width="877" height="3664" alt="img_excalidraw_bravo" src="https://github.com/user-attachments/assets/583cdf1e-7d4d-411b-9e08-9ce156d07e9f"/> </p>

### 🧭 Estrutura de Páginas do Dashboard
O relatório foi estruturado com navegação lateral contínua e ícones informativos (`i`) em KPIs e gráficos-chave:

1. **Visão Executiva (Home):** Panorama geral com faturamento, ticket médio, pedidos faturados, nota média de satisfação, evolução mensal, mapa do Brasil e top categorias.
2. **Visão Produtos:** Itens vendidos, categorias ativas, taxa de cancelamento, evolução mensal por categoria, matriz de top categorias por estado e ranking de perdas por cancelamento.
3. **Visão Financeira:** Faturamento total, parcelamento médio, perdas e volume de cancelamentos, preferência de pagamento por categoria (100% empilhado), participação por método e evolução mensal.
4. **Visão Clientes:** Total de clientes únicos, taxa de recompra, nota média geral, CSAT (notas 4 e 5), distribuição de avaliações por nota, reputação regional por UF e nuvem de palavras dos comentários.
5. **Visão Logística:** Taxa de entrega no prazo, atraso médio em dias, total de pedidos entregues, satisfação específica de frete/prazo, mapa logístico regional, entregas (prazo vs. atraso) x satisfação e estados com maior incidência proporcional de atrasos.
6. **Comparativo (Head-to-Head / VS):** Simulações dinâmicas lado a lado entre **Período A** e **Período B** (com seletores independentes e sem conflito de filtros cruzados) divididas em 4 visões: *Geral, Produtos, Logística e Clientes*.
7. **Sobre o Projeto:** Contextualização, competências, stacks, changelog e botões clicáveis para contato profissional.

---

## 🏗️ 3. Arquitetura da Solução & Stack Técnica

```
 ┌────────────────┐      ┌─────────────────────────┐      ┌──────────────────┐      ┌──────────────────┐
 │ Olist Dataset  │ ───> │ PostgreSQL (SQL Engine) │ ───> │ Modelagem        │ ───> │ Power BI         │
 │ (E-Commerce)   │      │ Limpeza & Views Analít. │      │ Star Schema      │      │ DAX & Dashboards │
 └────────────────┘      └─────────────────────────┘      └──────────────────┘      └──────────────────┘
```

### 🛠️ Stack de Ferramentas
* **PostgreSQL:** Limpeza, tratamento de dados, modelagem dimensional (**Star Schema**) e criação de *views* analíticas.
* **Power BI (DAX & Power Query):** Desenvolvimento dos dashboards, navegação lateral, *bookmarks*, isolamento de filtros via *Editar Interações* e *tooltips* informativos.
* **Excalidraw:** Wireframe e arquitetura de layout.
* **Notion:** Documentação técnica, rascunhos de SQL, regras de negócio e roteiro.
* **Canva:** Apoio visual e identidade gráfica da interface.

### 🧠 Destaques Técnicos no Power BI
* **Comparativo A/B (Head-to-Head) sem conflito:** Uso de **Editar Interações** para isolar os dois conjuntos de segmentadores (*Período A* e *Período B*), permitindo comparações independentes com eixos X fixos para evitar distorção visual de escala.
* **Cards de Contexto Temporal dinâmicos:** Uso de `ISFILTERED` combinado com `FORMAT(..., "mmm/yyyy")` para exibir o intervalo ativo de forma limpa e permanecer em branco quando não há seleção.
* **Reputação Regional & CSAT:** Classificação proporcional por estado separando boa reputação (notas 4 e 5) e má reputação (notas 1, 2 e 3).
* **Índice de Satisfação (Frete/Prazo):** Média das avaliações cujos comentários (`review_comment_message`) contêm palavras-chave relacionadas à logística.

---

## 📈 4. Principais KPIs & Resultados Encontrados

Consolidado para o período completo analisado (**2016–2018**) na base da **Olist**:

| Pilar | Métrica Executiva | Valor Apurado |
| :--- | :--- | :---: |
| **Geral** | **Faturamento Total** | **R$ 16.008.872** |
| **Geral** | **Ticket Médio** | **R$ 162,25** |
| **Geral** | **Pedidos Faturados** | **96.478** |
| **Produtos** | **Itens Vendidos / Categorias Ativas** | **112.650** / **74** |
| **Produtos / Fin.** | **Taxa de Cancelamento** | **1,25%** |
| **Financeiro** | **Parcelamento Médio** | **2,85** |
| **Financeiro** | **Perda por Cancelamento / Pedidos Cancelados** | **R$ 97.242,96** / **1.234** |
| **Clientes** | **Total de Clientes Únicos** | **96.096** |
| **Clientes** | **Taxa de Recompra** | **3,12%** |
| **Clientes** | **Nota Média Geral / CSAT** | **4,09** / **77,07%** |
| **Logística** | **Taxa de Entrega no Prazo** | **91,89%** |
| **Logística** | **Atraso Médio (Dias)** | **8,9** |
| **Logística** | **Total de Pedidos Entregues** | **96.470** |
| **Logística** | **Satisfação Frete/Prazo** | **4,16** |

---

## 🛡️ 5. Origem dos Dados & Conformidade (LGPD)

Os dados públicos utilizados neste projeto fazem parte do dataset **Brazilian E-Commerce Public Dataset by Olist**, amplamente reconhecido na comunidade de dados.

* 🔗 **Fonte do Dataset:** [Brazilian E-Commerce Public Dataset by Olist - Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)
* 🔒 **Privacidade & LGPD:** Todas as informações da base são anonimizadas e não contêm dados pessoais identificáveis (PII), respeitando as diretrizes da **Lei Geral de Proteção de Dados (LGPD)**.

---

## ⚙️ 6. Como Replicar o Projeto

### Pré-requisitos
* PostgreSQL
* Power BI Desktop

### Passo a Passo
1. **Clonar o Repositório:**
   ```bash
   git clone https://github.com/pauloviniciusrsouza/bravo-marketplace-olist-analytics.git
   cd bravo-marketplace-olist-analytics
   ```

2. **Configurar o Banco de Dados:**
   * Importe os arquivos CSV do dataset da Olist para o PostgreSQL.
   * Execute os scripts SQL disponíveis na pasta `/sql` para criar a estrutura dimensional e as *views* analíticas.

3. **Abrir o Dashboard no Power BI:**
   * Abra o arquivo `.pbix` na pasta `/pbix`.
   * Atualize as credenciais de conexão da fonte PostgreSQL para o seu ambiente local (`Transform Data -> Data source settings`).
   * Clique em **Refresh**.

---

## 📋 7. Changelog

* **22.12.2026** — Lançamento oficial do dashboard com as visões principais do projeto (Geral, Produtos, Financeira, Clientes, Logística e Head-to-Head).

---

## 👤 Autor

**Paulo Vinícius R. Souza**, *Aspirante a Analista de Dados & Business Intelligence*

* 💼 **LinkedIn:** [pauloviniciusrsouza](https://www.linkedin.com/in/pauloviniciusrsouza/)
* 🐙 **GitHub:** [pauloviniciusrsouza](https://github.com/pauloviniciusrsouza)
* 🌐 **Portfólio:** [bit.ly/portfolio-pauloviniciusrsouza](https://bit.ly/portfolio-pauloviniciusrsouza)
* 📧 **E-mail:** pauloviniciusrsouza@gmail.com

*Projeto desenvolvido para fins de portfólio e análise de inteligência de negócios utilizando dados públicos da Olist.*
