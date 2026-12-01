USE PI2;

START TRANSACTION;

-- =========================================================
-- CRIA NOTAS DEMONSTRATIVAS PARA VENDAS SEM NOTA ATIVA
-- =========================================================

INSERT INTO nota (
    venda_id,
    numero,
    natureza_operacao,
    valor_total,
    status,
    link_pdf
)
SELECT
    v.id,
    CONCAT('NF-DEMO-', LPAD(v.id, 6, '0')),
    'Venda de mercadoria',
    v.valor_total,
    'emitida',
    '/notas/nota-demonstrativa.pdf'
FROM venda v
WHERE NOT EXISTS (
    SELECT 1
    FROM nota n
    WHERE n.venda_id = v.id
      AND n.status = 'emitida'
);

-- =========================================================
-- COPIA OS PRODUTOS DAS VENDAS PARA AS NOTAS
-- =========================================================

INSERT INTO nota_item (
    nota_id,
    produto_id,
    quantidade,
    preco_unitario,
    subtotal
)
SELECT
    n.id,
    pi.produto_id,
    pi.quantidade,
    pi.preco_unitario,
    pi.subtotal
FROM nota n
INNER JOIN venda v
    ON v.id = n.venda_id
INNER JOIN pedido_item pi
    ON pi.pedido_id = v.pedido_id
WHERE n.numero LIKE 'NF-DEMO-%'
  AND NOT EXISTS (
      SELECT 1
      FROM nota_item ni
      WHERE ni.nota_id = n.id
  );

COMMIT;

-- =========================================================
-- CONFERÊNCIA: NÃO DEVE RETORNAR NENHUMA LINHA
-- =========================================================

SELECT
    v.id AS venda_id,
    v.pedido_id
FROM venda v
LEFT JOIN nota n
    ON n.venda_id = v.id
   AND n.status = 'emitida'
WHERE n.id IS NULL;