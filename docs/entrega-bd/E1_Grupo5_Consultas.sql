-- E1 - Banco de Dados I | Grupo 5
-- Consultas DQL para o schema academico PI2_E1_GRUPO5.
USE PI2_E1_GRUPO5;

-- 1. Pedidos com identificacao do cliente.
SELECT p.id AS pedido_id, u.nome AS cliente, u.email, p.status, p.previsao_busca, p.criado_em
FROM pedido p
INNER JOIN usuario u ON u.id = p.cliente_id
WHERE p.status <> 'cancelado'
ORDER BY p.criado_em DESC, p.id DESC;

-- 2. Itens de pedidos; subtotal calculado, nao armazenado.
SELECT pe.id AS pedido_id, u.nome AS cliente, pr.nome AS produto,
       pi.quantidade, pi.preco_unitario,
       pi.quantidade * pi.preco_unitario AS subtotal_calculado
FROM pedido_item pi
INNER JOIN pedido pe ON pe.id = pi.pedido_id
INNER JOIN usuario u ON u.id = pe.cliente_id
INNER JOIN produto pr ON pr.id = pi.produto_id
WHERE pe.status IN ('entregue', 'pronto_retirada')
ORDER BY pe.id DESC, pr.nome ASC;

-- 3. Total de vendas por cliente, calculado a partir dos itens historicos.
SELECT u.id AS cliente_id, u.nome AS cliente,
       COUNT(DISTINCT v.id) AS quantidade_vendas,
       SUM(pi.quantidade * pi.preco_unitario) AS total_comprado
FROM usuario u
INNER JOIN pedido pe ON pe.cliente_id = u.id
INNER JOIN venda v ON v.pedido_id = pe.id
INNER JOIN pedido_item pi ON pi.pedido_id = pe.id
GROUP BY u.id, u.nome
HAVING SUM(pi.quantidade * pi.preco_unitario) >= 500.00
ORDER BY total_comprado DESC, u.nome ASC;

-- 4. Entradas, saidas e saldo calculado por produto.
SELECT pr.id AS produto_id, pr.nome AS produto,
       SUM(CASE WHEN me.tipo = 'entrada' THEN me.quantidade ELSE 0 END) AS total_entradas,
       SUM(CASE WHEN me.tipo = 'saida' THEN me.quantidade ELSE 0 END) AS total_saidas,
       SUM(CASE WHEN me.tipo = 'entrada' THEN me.quantidade
                WHEN me.tipo = 'saida' THEN -me.quantidade ELSE 0 END) AS saldo_calculado
FROM produto pr
INNER JOIN movimentacao_estoque me ON me.produto_id = pr.id
GROUP BY pr.id, pr.nome
HAVING SUM(CASE WHEN me.tipo = 'saida' THEN me.quantidade ELSE 0 END) >= 10
ORDER BY pr.nome ASC;

-- 5. Historico de notas demonstrativas; total calculado pelos itens da nota.
SELECT n.numero AS numero_demonstrativo, n.status, n.data_emissao,
       SUM(ni.quantidade * ni.preco_unitario) AS total_calculado_itens,
       v.id AS venda_id, pe.id AS pedido_id, u.nome AS cliente
FROM nota n
INNER JOIN venda v ON v.id = n.venda_id
INNER JOIN pedido pe ON pe.id = v.pedido_id
INNER JOIN usuario u ON u.id = pe.cliente_id
INNER JOIN nota_item ni ON ni.nota_id = n.id
WHERE n.status = 'emitida'
GROUP BY n.id, n.numero, n.status, n.data_emissao, v.id, pe.id, u.nome
ORDER BY n.data_emissao DESC, n.id DESC;

-- 6. Produtos ativos com preco acima da media dos produtos ativos.
SELECT pr.id, pr.nome, pr.preco_unitario
FROM produto pr
WHERE pr.ativo = TRUE
  AND pr.preco_unitario > (
      SELECT AVG(pr2.preco_unitario)
      FROM produto pr2
      WHERE pr2.ativo = TRUE
  )
ORDER BY pr.preco_unitario DESC;

-- 7. Saldo calculado somente pelo historico de movimentacoes.
SELECT pr.id AS produto_id, pr.nome AS produto,
       COALESCE(SUM(CASE
           WHEN me.tipo = 'entrada' THEN me.quantidade
           WHEN me.tipo = 'saida' THEN -me.quantidade
           ELSE 0
       END), 0) AS saldo_calculado
FROM produto pr
LEFT JOIN movimentacao_estoque me ON me.produto_id = pr.id
GROUP BY pr.id, pr.nome
ORDER BY pr.nome ASC;
