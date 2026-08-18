WITH tb_transacoes AS (
    SELECT IdTransacao,
           IdCliente,
           QtdePontos,
           DATETIME(SUBSTR(DtCriacao, 1, 19)) AS DtCriacao,
           JULIANDAY('{date}') - JULIANDAY(SUBSTR(DtCriacao, 1, 10)) AS diffDate,
           CAST(STRFTIME('%H', SUBSTR(DtCriacao, 1, 19)) AS INTEGER) AS dtHora
    FROM transacoes
    WHERE DtCriacao < '{date}'
),

tb_cliente AS (
    SELECT IdCliente,
           DATETIME(SUBSTR(DtCriacao, 1, 19)) AS DtCriacao,
           JULIANDAY('{date}') - JULIANDAY(SUBSTR(DtCriacao, 1, 10)) AS idadeBase
    FROM clientes
),

tb_sumario_transacoes AS (
    SELECT IdCliente,
        COUNT(IdTransacao) AS qtdeTransacoesVida,
        COUNT(CASE WHEN diffDate <= 56 THEN IdTransacao END) AS qtdeTransacoesD56,
        COUNT(CASE WHEN diffDate <= 28 THEN IdTransacao END) AS qtdeTransacoesD28,
        COUNT(CASE WHEN diffDate <= 14 THEN IdTransacao END) AS qtdeTransacoesD14,
        COUNT(CASE WHEN diffDate <= 7 THEN IdTransacao END) AS qtdeTransacoesD7,
        MIN(diffDate) AS diaUltimaInteracao,
        SUM(QtdePontos) AS saldoPontos,
        SUM(CASE WHEN QtdePontos > 0 THEN QtdePontos END) AS QtdePontosPositivosVida,
        
        sum(CASE WHEN QtdePontos > 0 AND diffDate <= 56 THEN QtdePontos END) AS qtdePontosPositivos56,
        sum(CASE WHEN QtdePontos > 0 AND diffDate <= 28 THEN QtdePontos END) AS qtdePontosPositivos28,
        sum(CASE WHEN QtdePontos > 0 AND diffDate <= 14 THEN QtdePontos END) AS qtdePontosPositivos14,
        sum(CASE WHEN QtdePontos > 0 AND diffDate <= 7 THEN QtdePontos END) AS qtdePontosPositivos7,

        sum(CASE WHEN QtdePontos < 0 AND diffDate <= 56 THEN QtdePontos END) AS qtdePontosNegativo56,
        sum(CASE WHEN QtdePontos < 0 AND diffDate <= 28 THEN QtdePontos END) AS qtdePontosNegativo28,
        sum(CASE WHEN QtdePontos < 0 AND diffDate <= 14 THEN QtdePontos END) AS qtdePontosNegativo14,
        sum(CASE WHEN QtdePontos < 0 AND diffDate <= 7 THEN QtdePontos END) AS qtdePontosNegativo7 

    FROM tb_transacoes
    GROUP BY IdCliente
),

tb_transacao_produto AS (
    SELECT t1.*,
        t3.DescProduto,
        t3.DescCateogriaProduto
    FROM tb_transacoes AS t1
    LEFT JOIN transacao_produto AS t2
    ON t1.IdTransacao = t2.IdTransacao
    LEFT JOIN produtos AS t3
    ON t2.IdProduto = t3.IdProduto
),

tb_cliente_produto AS (
    SELECT IdCliente,
        DescProduto,
        count(*) AS qtdeVida,
        count( CASE WHEN diffDate <= 56 THEN IdTransacao END) AS qtdeD56,
        count( CASE WHEN diffDate <= 28 THEN IdTransacao END) AS qtdeD28,
        count( CASE WHEN diffDate <= 14 THEN IdTransacao END) AS qtdeD14,
        count( CASE WHEN diffDate <= 7 THEN IdTransacao END) AS qtdeD7
    FROM tb_transacao_produto
    GROUP BY IdCliente, DescProduto 
),

tb_cliente_produto_rn AS (
    SELECT *,
        ROW_NUMBER() OVER (PARTITION BY IdCliente ORDER BY qtdeVida DESC) AS rnVida,
        ROW_NUMBER() OVER (PARTITION BY IdCliente ORDER BY qtdeD56 DESC) AS rnD56,
        ROW_NUMBER() OVER (PARTITION BY IdCliente ORDER BY qtdeD28 DESC) AS rnD28,
        ROW_NUMBER() OVER (PARTITION BY IdCliente ORDER BY qtdeD14 DESC) AS rnD14,
        ROW_NUMBER() OVER (PARTITION BY IdCliente ORDER BY qtdeD7 DESC) AS rnD7
    FROM tb_cliente_produto 
),

tb_cliente_dia AS (
    SELECT IdCliente,
        STRFTIME('%w', DtCriacao) AS dtDia,
        COUNT(*) AS qtdTransacao
    FROM tb_transacoes
    GROUP BY IdCliente, dtDia
),

tb_cliente_dia_rn AS (
    SELECT *,
        ROW_NUMBER() OVER (PARTITION BY IdCliente ORDER BY qtdTransacao DESC) AS rnDia
    FROM tb_cliente_dia
),

tb_cliente_periodo AS (
    SELECT 
        IdCliente,
        CASE 
                WHEN dtHora BETWEEN 7 AND 12 THEN 'manhã'
                WHEN dtHora BETWEEN 13 AND 18 THEN 'tarde'
                WHEN dtHora BETWEEN 19 AND 23 THEN 'noite'
                ELSE 'madrugada'
            END AS Periodo,
        COUNT(*) AS qtdeTransacao
    FROM tb_transacoes
    WHERE diffDate <= 28
    GROUP BY 1, 2
),

tb_cliente_periodo_rn AS (
    SELECT *,
        ROW_NUMBER() OVER (PARTITION BY IdCliente ORDER BY qtdeTransacao DESC) AS rnPeriodo
    FROM tb_cliente_periodo
),

tb_join AS (
    SELECT t1.*,
           t2.idadeBase,
           t3.DescProduto AS produtoVida,
           t4.DescProduto AS produtoD56,
           t5.DescProduto AS produtoD28,
           t6.DescProduto AS produtoD14,
           t7.DescProduto AS produtoD7,
           COALESCE(t8.dtDia, -1) AS dtDia,
           COALESCE(t9.Periodo, 'sem info') AS periodoMaisTransacao28
    FROM tb_sumario_transacoes AS t1
    LEFT JOIN tb_cliente AS t2
    ON t1.IdCliente = t2.IdCliente

    LEFT JOIN tb_cliente_produto_rn AS t3
    ON t1.IdCliente = t3.IdCliente
    AND t3.rnVida = 1

    LEFT JOIN tb_cliente_produto_rn AS t4
    ON t1.IdCliente = t4.IdCliente
    AND t4.rnD56 = 1

    LEFT JOIN tb_cliente_produto_rn AS t5
    ON t1.IdCliente = t5.IdCliente
    AND t5.rnD28 = 1

    LEFT JOIN tb_cliente_produto_rn AS t6
    ON t1.IdCliente = t6.IdCliente
    AND t6.rnD14 = 1

    LEFT JOIN tb_cliente_produto_rn AS t7
    ON t1.IdCliente = t7.IdCliente
    AND t7.rnD7 = 1

    LEFT JOIN tb_cliente_dia_rn AS t8
    ON t1.IdCliente = t8.IdCliente
    AND t8.rnDia = 1
    
    LEFT JOIN tb_cliente_periodo_rn AS t9
    ON t1.IdCliente = t9.IdCliente
    AND t9.rnPeriodo = 1
)

SELECT '{date}' AS dtRef,
       *,
       1. * qtdeTransacoesD28 /  qtdeTransacoesVida AS engajamento28Vida,
       CASE WHEN diaUltimaInteracao BETWEEN 0 AND 7 THEN 'Ativo'
            WHEN diaUltimaInteracao BETWEEN 8 AND 28 THEN 'Atenção'
            WHEN diaUltimaInteracao BETWEEN 29 AND 56 THEN 'Risco'
            ELSE 'Churn'
       END AS statusRetencao 
FROM tb_join;