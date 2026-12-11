# Inteligência Comercial com SQL

Projeto de portfólio de análise de dados de um e-commerce fictício, utilizando PostgreSQL para transformar transações em indicadores de negócio.

## Dados sintéticos
2.000 clientes, 100 produtos, 12.000 pedidos e 36.000 itens de pedidos (2024–2025). Dados gerados com semente fixa, sem representar uma empresa real.

## Modelo relacional
```mermaid
erDiagram
 CUSTOMERS ||--o{ ORDERS : places
 ORDERS ||--|{ ORDER_ITEMS : contains
 PRODUCTS ||--o{ ORDER_ITEMS : references
```

## Análises
| Indicador | Técnica SQL |
|---|---|
| Faturamento, lucro bruto e ticket médio | SUM, COUNT DISTINCT, NULLIF |
| Crescimento mensal | CTE, LAG |
| Ranking de produtos | DENSE_RANK |
| Desempenho regional | JOIN, GROUP BY |
| Segmentação RFM | NTILE, CASE |
| Retenção por coorte | DATE_TRUNC, AGE, CTE |
| Cancelamentos e devoluções | Window functions |
| Clientes sem compras concluídas | NOT EXISTS |
| Participação por categoria | SUM OVER |
| Plano de execução | EXPLAIN ANALYZE, índices |

## Execução
Com Docker Desktop, execute na raiz:
```sh
docker compose up -d
docker compose logs db
```
Após a inicialização:
```sh
docker compose exec -T db psql -U analyst -d retail -v ON_ERROR_STOP=1 -f /docker-entrypoint-initdb.d/05_quality.sql
docker compose cp sql/04_analysis.sql db:/tmp/analysis.sql
docker compose exec -T db psql -U analyst -d retail -v ON_ERROR_STOP=1 -f /tmp/analysis.sql
```
DBeaver: localhost, porta 5433, banco retail, usuário analyst, senha local_demo_only (somente demonstração local). Sem Docker, execute os scripts 01 a 05 em um banco vazio PostgreSQL 16.

## Regras e limitações
Somente pedidos concluídos entram na receita. Lucro bruto exclui impostos, frete e despesas. RFM usa 01/01/2026 como referência e considera compradores; quintis podem separar empates. Retenção mede atividade mensal, omitindo meses sem atividade. Preços e margens são simplificados. Os testes verificam volumes, datas, itens e reconciliação de receita. Não há resultados executados ou benchmarks validados ainda. Próximo passo: dashboard Power BI com resultados reais da execução.

## Dashboard interativo

[Dashboard web](https://ykaro-ayres.github.io/Inteligencia_comercial_sql/) (requer ativação do GitHub Pages em Settings > Pages > main > /docs). O dashboard usa dados sintéticos gerados em JavaScript, independentes da execução PostgreSQL; os valores não são resultados das consultas SQL. A integração por exportação SQL é uma etapa futura.
