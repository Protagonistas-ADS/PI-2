USE PI2;

START TRANSACTION;

UPDATE movimentacao_estoque
SET motivo = REPLACE(
    motivo,
    CONCAT('pedido nº ', pedido_id),
    CONCAT('pedido ', LPAD(pedido_id, 6, '0'))
)
WHERE pedido_id IS NOT NULL
  AND motivo LIKE '%pedido nº %';

COMMIT;

SELECT id, pedido_id, motivo
FROM movimentacao_estoque
WHERE pedido_id IS NOT NULL
ORDER BY id DESC;