# Customer Feature Store

Projeto de ETL desenvolvido em SQL e Python para geração de uma **Feature Store** de clientes a partir de uma base de dados relacional.

Os dados são extraídos de um banco SQLite, transformados por meio de consultas SQL e carregados em uma tabela final contendo atributos (features) que podem ser utilizados em análises, dashboards ou modelos de Machine Learning.

## Objetivos

* Automatizar a geração de features de clientes.
* Centralizar regras de negócio em SQL.
* Demonstrar um pipeline simples de ETL utilizando SQL e Python.
* Disponibilizar uma base consolidada para consumo por ferramentas de BI.

## Tecnologias

* SQL (SQLite)
* Python
* Pandas
* SQLAlchemy

## Estrutura do projeto

```text
├── data/
├── docs/
├── notebooks/
├── sql/
├── src/
├── README.md
└── requirements.txt
```

## Pipeline

```
SQLite Database
        │
        ▼
SQL (Feature Engineering)
        │
        ▼
Python (Automação)
        │
        ▼
Feature Store
        │
        ▼
Power BI
```

## Fonte dos dados

[TeoMeWhy-Loyalty-System](https://www.kaggle.com/datasets/teocalvo/teomewhy-loyalty-system)

## Como executar

1. Clone o repositório.
2. Instale as dependências:

```bash
pip install -r requirements.txt
```

3. Execute o pipeline:

```bash
python src/run.py
```

Ao final da execução, a tabela `feature_store_cliente` será atualizada no banco de dados.