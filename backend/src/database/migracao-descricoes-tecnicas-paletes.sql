USE PI2;

-- Atualiza somente as descrições dos três paletes ativos.
-- A operação é segura para bancos já utilizados: não altera preços, estoque,
-- imagens, IDs, pedidos, vendas nem relacionamentos históricos.

UPDATE produto
SET descricao = 'Medidas: 1.200 × 1.000 × 130 mm
Capacidade de carga dinâmica: 2.000 kg | estática: 3.000 kg
Entradas: 4 (2 livres + 2 com cava)
Palete de madeira compacto e versátil para armazenagem e movimentação de mercadorias.'
WHERE id = 2 AND nome = 'Palete Cavinha';

UPDATE produto
SET descricao = 'Medidas: 1.200 × 800 × 144 mm
Capacidade de carga dinâmica: 1.500 kg | estática: 4.000 kg
Entradas: 4 livres
Palete padronizado e reforçado para armazenagem e transporte de mercadorias.'
WHERE id = 3 AND nome = 'Palete Euro (EPAL)';

UPDATE produto
SET descricao = 'Medidas: 1.200 × 1.000 × 137 mm
Capacidade de carga dinâmica: 1.500 kg | estática: 3.000 kg
Entradas: 4 livres
Palete de madeira com nove blocos de apoio, amplamente utilizado na logística brasileira.'
WHERE id = 1 AND nome = 'Palete PBR';
