USE PI2;

START TRANSACTION;

-- Primeiro, atribui números temporários exclusivos.
UPDATE nota
SET numero = CONCAT('TMP-NOTA-', id);

-- Depois, aplica os números definitivos.
UPDATE nota n
INNER JOIN venda v ON v.id = n.venda_id
SET
    n.numero = CASE
        WHEN n.status = 'cancelada' THEN
            CONCAT('NF-DEMO-', LPAD(v.id, 6, '0'), '-C', n.id)
        ELSE
            CONCAT('NF-DEMO-', LPAD(v.id, 6, '0'))
    END,
    n.link_pdf = '/notas/nota-demonstrativa.pdf';

COMMIT;

-- Conferência
SELECT
    id,
    venda_id,
    numero,
    status,
    link_pdf
FROM nota
ORDER BY id;