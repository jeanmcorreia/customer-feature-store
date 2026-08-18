# 📊 Customer Feature Store & Behavioral Analytics

Pipeline para análise de comportamento, engajamento e retenção de clientes/assistentes do canal da Twitch do Téo Calvo.

---

## 🏗️ Arquitetura da Solução

O fluxo de dados consiste na ingestão de transações relacionais, transformação temporal via SQL parametrizado por data de corte e carga incremental particionada na Feature Store, consumida diretamente por um painel interativo no Power BI.

![Arquitetura da Feature Store](reports/figures/architecture_feature_store.png)

---

## 📂 Estrutura do Projeto

```text
customer-feature-store/
├── data/
│   └── database.db                 # Banco de dados relacional SQLite (Origem e Feature Store)
├── docs/                           # Documentações adicionais do projeto
├── reports/
│   ├── figures/
│   │   ├── architecture_feature_store.png # Diagrama visual da arquitetura
│   │   └── Dashboard.png                  # Screenshot do Dashboard Power BI
│   └── pbi/
│       └── Análise de Comportamento.pbix  # Relatório completo no Power BI
├── sql/
│   └── feature_store_cliente.sql   # Query de transformação e engenharia de features
├── src/
│   └── main.py                     # Script Python de orquestração e carga temporal (Backfill)
├── .gitignore                      # Configuração de arquivos ignorados pelo Git
├── README.md                       # Documentação principal do projeto
└── requirements.txt                # Dependências do projeto Python