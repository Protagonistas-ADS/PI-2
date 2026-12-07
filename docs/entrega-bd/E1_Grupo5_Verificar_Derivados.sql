-- E1 - Grupo 5 | Verifica ausencia dos cinco atributos derivados.
USE PI2_E1_GRUPO5;
SELECT TABLE_NAME, COLUMN_NAME
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = 'PI2_E1_GRUPO5'
  AND (
       (TABLE_NAME = 'produto' AND COLUMN_NAME = 'quantidade_estoque')
    OR (TABLE_NAME = 'pedido_item' AND COLUMN_NAME = 'subtotal')
    OR (TABLE_NAME = 'nota_item' AND COLUMN_NAME = 'subtotal')
    OR (TABLE_NAME = 'venda' AND COLUMN_NAME = 'valor_total')
    OR (TABLE_NAME = 'nota' AND COLUMN_NAME = 'valor_total')
  );
-- Resultado esperado: zero registros.
