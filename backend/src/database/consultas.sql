-- Consultas DQL da atividade de Banco de Dados I
-- Projeto Integrador II - S Ferraretto
--
-- Pré-requisitos:
--   1. Executar backend/src/database/schema.sql.
--   2. Executar backend/src/database/seed.sql.
--
-- Este arquivo contém somente consultas SELECT. Não insere, atualiza ou remove dados.

USE PI2;

-- 1. Pedidos com identificação do cliente.
-- Demonstra: INNER JOIN, WHERE e ORDER BY.
SELECT
    p.id AS pedido_id,
    u.nome AS cliente,
    u.email,
    p.status,
    p.previsao_busca,
    p.criado_em
FROM pedido AS p
INNER JOIN usuario AS u
    ON u.id = p.cliente_id
WHERE p.status <> 'cancelado'
ORDER BY p.criado_em DESC, p.id DESC;


-- 2. Itens de pedidos com os dados dos produtos e do cliente.
-- Demonstra: JOIN entre quatro tabelas e filtro com WHERE.
SELECT
    pe.id AS pedido_id,
    u.nome AS cliente,
    pr.nome AS produto,
    pi.quantidade,
    pi.preco_unitario,
    (pi.quantidade * pi.preco_unitario) AS subtotal_calculado
FROM pedido_item AS pi
INNER JOIN pedido AS pe
    ON pe.id = pi.pedido_id
INNER JOIN usuario AS u
    ON u.id = pe.cliente_id
INNER JOIN produto AS pr
    ON pr.id = pi.produto_id
WHERE pe.status IN ('entregue', 'pronto_retirada')
ORDER BY pe.id DESC, pr.nome ASC;


-- 3. Total de vendas (recalculado pelos itens) e quantidade de vendas por cliente.
-- Demonstra: JOIN, função de agregação, GROUP BY e HAVING.
SELECT
    u.id AS cliente_id,
    u.nome AS cliente,
    COUNT(DISTINCT v.id) AS quantidade_vendas,
    SUM(pi.quantidade * pi.preco_unitario) AS total_comprado
FROM usuario AS u
INNER JOIN pedido AS pe
    ON pe.cliente_id = u.id
INNER JOIN venda AS v
    ON v.pedido_id = pe.id
INNER JOIN pedido_item AS pi
    ON pi.pedido_id = pe.id
GROUP BY u.id, u.nome
HAVING SUM(pi.quantidade * pi.preco_unitario) >= 500.00
ORDER BY total_comprado DESC, u.nome ASC;


-- 4. Resumo de entradas e saídas registradas por produto.
-- Demonstra: JOIN, GROUP BY, SUM, CASE e HAVING.
SELECT
    pr.id AS produto_id,
    pr.nome AS produto,
    SUM(
        CASE
            WHEN me.tipo = 'entrada' THEN me.quantidade
            ELSE 0
        END
    ) AS total_entradas,
    SUM(
        CASE
            WHEN me.tipo = 'saida' THEN me.quantidade
            ELSE 0
        END
    ) AS total_saidas,
    SUM(
        CASE
            WHEN me.tipo = 'entrada' THEN me.quantidade
            WHEN me.tipo = 'saida' THEN -me.quantidade
            ELSE 0
        END
    ) AS saldo_calculado
FROM produto AS pr
INNER JOIN movimentacao_estoque AS me
    ON me.produto_id = pr.id
GROUP BY pr.id, pr.nome
HAVING SUM(CASE WHEN me.tipo = 'saida' THEN me.quantidade ELSE 0 END) >= 10
ORDER BY pr.nome ASC;


-- 5. Histórico de notas demonstrativas emitidas, com venda, pedido e cliente.
-- Demonstra: múltiplos JOINs, WHERE, GROUP BY, SUM e ORDER BY.
SELECT
    n.numero AS numero_demonstrativo,
    n.status,
    n.data_emissao,
    SUM(ni.quantidade * ni.preco_unitario) AS total_calculado_itens,
    v.id AS venda_id,
    pe.id AS pedido_id,
    u.nome AS cliente
FROM nota AS n
INNER JOIN venda AS v
    ON v.id = n.venda_id
INNER JOIN pedido AS pe
    ON pe.id = v.pedido_id
INNER JOIN usuario AS u
    ON u.id = pe.cliente_id
INNER JOIN nota_item AS ni
    ON ni.nota_id = n.id
WHERE n.status = 'emitida'
GROUP BY n.id, n.numero, n.status, n.data_emissao, v.id, pe.id, u.nome
ORDER BY n.data_emissao DESC, n.id DESC;


-- 6. Produtos cujo preço atual está acima da média dos preços cadastrados.
-- Demonstra: subconsulta escalar e função AVG.
SELECT
    pr.id,
    pr.nome,
    pr.preco_unitario
FROM produto AS pr
WHERE pr.preco_unitario > (
    SELECT AVG(pr2.preco_unitario)
    FROM produto AS pr2
    WHERE pr2.ativo = TRUE
)
AND pr.ativo = TRUE
ORDER BY pr.preco_unitario DESC;


-- 7. Comparação entre o saldo armazenado em produto e o saldo calculado
-- a partir do histórico de movimentações.
-- Demonstra: LEFT JOIN, CASE, SUM, GROUP BY e COALESCE.
-- A consulta ajuda a conferir a consistência do saldo operacional.
-- Com o schema.sql e o seed.sql atuais, a diferença esperada é zero para cada produto.
SELECT
    pr.id AS produto_id,
    pr.nome AS produto,
    pr.quantidade_estoque AS saldo_armazenado,
    COALESCE(
        SUM(
            CASE
                WHEN me.tipo = 'entrada' THEN me.quantidade
                WHEN me.tipo = 'saida' THEN -me.quantidade
                ELSE 0
            END
        ),
        0
    ) AS saldo_calculado,
    pr.quantidade_estoque - COALESCE(
        SUM(
            CASE
                WHEN me.tipo = 'entrada' THEN me.quantidade
                WHEN me.tipo = 'saida' THEN -me.quantidade
                ELSE 0
            END
        ),
        0
    ) AS diferenca
FROM produto AS pr
LEFT JOIN movimentacao_estoque AS me
    ON me.produto_id = pr.id
GROUP BY pr.id, pr.nome, pr.quantidade_estoque
ORDER BY pr.nome ASC;
