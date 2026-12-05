-- =====================================================================
-- ENTREGA E2 - BANCO DE DADOS I
-- Projeto Integrador II - S Ferraretto
-- Grupo: Protagonistas ADS
--
-- Arquivo consolidado com DDL + DML + DQL.
-- Execute em uma instância MySQL/MariaDB de TESTE.
-- ATENÇÃO: o bloco DDL cria o banco PI2 e as tabelas;
-- o bloco DML insere dados fictícios de demonstração;
-- o bloco DQL executa sete consultas de leitura.
-- Este arquivo recria a estrutura, não deve ser executado sobre
-- um banco com dados que precisem ser preservados.
-- =====================================================================

-- ====================== DDL - ESTRUTURA ======================
CREATE DATABASE IF NOT EXISTS PI2
DEFAULT CHARACTER SET utf8mb4;

USE PI2;

-- ====================== USUÁRIO ======================
CREATE TABLE IF NOT EXISTS usuario (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    senha VARCHAR(255) NOT NULL,
    perfil ENUM('cliente', 'administrador') NOT NULL,
    criado_em DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- ====================== TELEFONE (vários por usuário) ======================
/*
CREATE TABLE IF NOT EXISTS telefone (
    id INT AUTO_INCREMENT PRIMARY KEY,
    usuario_id INT NOT NULL,
    numero VARCHAR(20) NOT NULL,
    tipo ENUM('celular','comercial','residencial') DEFAULT 'celular',
    CONSTRAINT fk_telefone_usuario
    FOREIGN KEY (usuario_id) REFERENCES usuario(id) ON DELETE CASCADE
);
*/
-- ====================== ENDEREÇO (preparação para frete) ======================
/*
CREATE TABLE IF NOT EXISTS endereco (
    id INT AUTO_INCREMENT PRIMARY KEY,
    usuario_id INT NOT NULL,
    rua VARCHAR(255),
    numero VARCHAR(20),
    bairro VARCHAR(100),
    cidade VARCHAR(100),
    estado VARCHAR(50),
    cep VARCHAR(15),
    FOREIGN KEY (usuario_id) REFERENCES usuario(id) ON DELETE CASCADE
);
*/
-- ====================== produto ======================
CREATE TABLE IF NOT EXISTS produto (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(255) NOT NULL,
    descricao VARCHAR(255),
    preco_unitario DECIMAL(10,2) NOT NULL,
    quantidade_estoque INT NOT NULL DEFAULT 0,
    imagem VARCHAR(255), -- só o nome do arquivo em backend/uploads (ex.: 'palete-pbr.jpg')
    ativo BOOLEAN DEFAULT true
);

-- ====================== PEDIDO ======================
CREATE TABLE IF NOT EXISTS pedido (
    id INT AUTO_INCREMENT PRIMARY KEY,
    cliente_id INT NOT NULL,
    -- endereco_id INT DEFAULT NULL,
    -- Fluxo: pendente -> confirmado -> pronto_retirada -> entregue (ou cancelado)
    -- O estoque baixa quando o administrador confirma o pedido.
    status ENUM('pendente','confirmado','pronto_retirada','entregue','cancelado') NOT NULL DEFAULT 'pendente',
    previsao_busca DATETIME, -- data em que o cliente pretende retirar (opcional)
    observacao VARCHAR(500), -- recado do cliente para a loja (opcional)
    criado_em DATETIME DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_pedido_cliente
    FOREIGN KEY (cliente_id) REFERENCES usuario(id)
    -- CONSTRAINT fk_pedido_endereco
    -- FOREIGN KEY (endereco_id) REFERENCES endereco(id)
);

CREATE TABLE IF NOT EXISTS pedido_item (
    id INT AUTO_INCREMENT PRIMARY KEY,
    pedido_id INT NOT NULL,
    produto_id INT NOT NULL,
    quantidade INT NOT NULL,
    preco_unitario DECIMAL(10,2) NOT NULL,
    subtotal DECIMAL(10, 2) NOT NULL,
    CONSTRAINT fk_pedido_item_pedido
    FOREIGN KEY (pedido_id) REFERENCES pedido(id) ON DELETE CASCADE,
    CONSTRAINT fk_pedido_item_produto
    FOREIGN KEY (produto_id) REFERENCES produto(id)
);

-- ====================== VENDA ======================
CREATE TABLE IF NOT EXISTS venda (
    id INT AUTO_INCREMENT PRIMARY KEY,
    pedido_id INT NOT NULL UNIQUE,
    valor_total DECIMAL(10,2) NOT NULL,
    data_venda DATETIME DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_venda_pedido
    FOREIGN KEY (pedido_id) REFERENCES pedido(id)
);

-- ====================== NOTA FISCAL ======================
-- A nota é emitida no Emitte; aqui o sistema guarda os dados e o link do PDF.
-- Uma venda pode ter só UMA nota 'emitida' (regra conferida no backend);
-- se ela for cancelada, dá para registrar outra para a mesma venda.
CREATE TABLE IF NOT EXISTS nota (
    id INT AUTO_INCREMENT PRIMARY KEY,
    venda_id INT NOT NULL,
    numero VARCHAR(30) NOT NULL UNIQUE,
    natureza_operacao VARCHAR(100) DEFAULT 'Venda de mercadoria',
    valor_total DECIMAL(10,2) NOT NULL,
    status ENUM('emitida','cancelada') NOT NULL DEFAULT 'emitida',
    link_pdf VARCHAR(500) DEFAULT NULL, -- endereço da nota no Emitte (http/https)
    data_emissao DATETIME DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_nota_venda (venda_id),
    CONSTRAINT fk_nota_venda
    FOREIGN KEY (venda_id) REFERENCES venda(id)
);

CREATE TABLE IF NOT EXISTS nota_item (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nota_id INT NOT NULL,
    produto_id INT NOT NULL,
    quantidade INT NOT NULL,
    preco_unitario DECIMAL(10,2) NOT NULL,
    subtotal DECIMAL(10,2) NOT NULL,
    CONSTRAINT fk_nota_item_nota FOREIGN KEY (nota_id) REFERENCES nota(id) ON DELETE CASCADE,
    CONSTRAINT fk_nota_item_produto FOREIGN KEY (produto_id) REFERENCES produto(id)
);

-- ====================== MOVIMENTAÇÃO DE ESTOQUE ======================
-- Histórico de tudo que entrou e saiu do estoque: quem fez, por quê e de qual pedido.
-- Confirmar um pedido gera 'saida' (com pedido_id); cancelar um confirmado gera 'entrada';
-- o administrador também registra entradas/saídas manuais (sem pedido, com motivo).
CREATE TABLE IF NOT EXISTS movimentacao_estoque (
    id INT AUTO_INCREMENT PRIMARY KEY,
    produto_id INT NOT NULL,
    pedido_id INT DEFAULT NULL,  -- pedido que causou a movimentação (manual = NULL)
    usuario_id INT DEFAULT NULL, -- administrador responsável
    tipo ENUM('entrada','saida') NOT NULL,
    quantidade INT NOT NULL,
    motivo VARCHAR(255) DEFAULT NULL,
    data_mov DATETIME DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_movimentacao_estoque_produto
    FOREIGN KEY (produto_id) REFERENCES produto(id),
    CONSTRAINT fk_movimentacao_estoque_pedido
    FOREIGN KEY (pedido_id) REFERENCES pedido(id),
    CONSTRAINT fk_movimentacao_estoque_usuario
    FOREIGN KEY (usuario_id) REFERENCES usuario(id)
);

-- ====================== DML - DADOS DE TESTE ======================
USE PI2;

-- =====================================================================
-- DADOS DE DEMONSTRAÇÃO
-- Execute este arquivo apenas uma vez, depois do schema.sql, em um banco vazio.
-- (No Windows, rode pelo MySQL Workbench para os acentos saírem certos.)
--
-- As datas são RELATIVAS ao dia em que o seed roda (ex.: NOW() - INTERVAL 10 DAY).
-- Assim o painel sempre tem "pedido para retirar hoje" e "vendas do mês",
-- não importa o dia da apresentação.
--
-- Os clientes e empresas abaixo são FICTÍCIOS (só para demonstração).
--
-- CONTAS DE TESTE
--   Administrador: admin@teste.com    / Admin@123456
--   Clientes:      usuario@gmail.com  / Cliente@123456  (todos os clientes usam a mesma senha)
-- =====================================================================

-- ====================== USUÁRIOS ======================
INSERT INTO usuario (id, nome, email, senha, perfil, criado_em) VALUES
(1, 'Cliente Teste', 'usuario@gmail.com', '$2b$10$8afLr3ac9O0eW3x/PZtdlewp.wr3EY1fGuuzumeCyugbXYzvge3cS', 'cliente', NOW() - INTERVAL 88 DAY),
(2, 'Administrador Teste', 'admin@teste.com', '$2b$10$3nrY0hmaIH5oE5KR2J66muG7yv2yuDCoPbiV84B8IGHeh/asV1Cwy', 'administrador', NOW() - INTERVAL 95 DAY),
(3, 'Transportadora Rota Sul Ltda', 'compras@rotasul.com.br', '$2b$10$8afLr3ac9O0eW3x/PZtdlewp.wr3EY1fGuuzumeCyugbXYzvge3cS', 'cliente', NOW() - INTERVAL 85 DAY),
(4, 'Mercado Bom Preço', 'contato@mercadobompreco.com.br', '$2b$10$8afLr3ac9O0eW3x/PZtdlewp.wr3EY1fGuuzumeCyugbXYzvge3cS', 'cliente', NOW() - INTERVAL 70 DAY),
(5, 'Marcenaria Irmãos Duarte', 'irmaosduarte@hotmail.com', '$2b$10$8afLr3ac9O0eW3x/PZtdlewp.wr3EY1fGuuzumeCyugbXYzvge3cS', 'cliente', NOW() - INTERVAL 50 DAY),
(6, 'Ana Paula Ribeiro', 'anapaula.ribeiro@outlook.com', '$2b$10$8afLr3ac9O0eW3x/PZtdlewp.wr3EY1fGuuzumeCyugbXYzvge3cS', 'cliente', NOW() - INTERVAL 60 DAY),
(7, 'Logística Itu Express', 'financeiro@ituexpress.com.br', '$2b$10$8afLr3ac9O0eW3x/PZtdlewp.wr3EY1fGuuzumeCyugbXYzvge3cS', 'cliente', NOW() - INTERVAL 40 DAY),
(8, 'Rafael Moreira', 'rafael.moreira@yahoo.com.br', '$2b$10$8afLr3ac9O0eW3x/PZtdlewp.wr3EY1fGuuzumeCyugbXYzvge3cS', 'cliente', NOW() - INTERVAL 5 DAY);

-- TELEFONE e ENDEREÇO: tabelas ainda não criadas no schema (fora do escopo desta entrega)

-- ====================== PRODUTOS ======================
-- Produtos reais e preços fornecidos pela S Ferraretto.
-- Os estoques iniciais são coerentes com as movimentações
-- registradas ao final deste arquivo.
--
-- Os IDs 1, 2 e 3 são mantidos para preservar os relacionamentos
-- com pedidos, notas fiscais e movimentações de demonstração.
-- O ID 4 permanece inativo para preservar o histórico.
-- O ID 5 é um registro fictício inativo, usado apenas como dado de teste acadêmico.
-- A S Ferraretto comercializa somente os três paletes de madeira ativos.

INSERT INTO produto
    (id, nome, descricao, preco_unitario, quantidade_estoque, ativo, imagem)
VALUES
(
    1,
    'Palete PBR',
    'Medidas: 1.200 × 1.000 × 137 mm
Capacidade de carga dinâmica: 1.500 kg | estática: 3.000 kg
Entradas: 4 livres
Palete de madeira com nove blocos de apoio, amplamente utilizado na logística brasileira.',
    65.00,
    142,
    TRUE,
    'palete-pbr.jpg'
),
(
    2,
    'Palete Cavinha',
    'Medidas: 1.200 × 1.000 × 130 mm
Capacidade de carga dinâmica: 2.000 kg | estática: 3.000 kg
Entradas: 4 (2 livres + 2 com cava)
Palete de madeira compacto e versátil para armazenagem e movimentação de mercadorias.',
    42.00,
    128,
    TRUE,
    'palete-cavinha.jpg'
),
(
    3,
    'Palete Euro (EPAL)',
    'Medidas: 1.200 × 800 × 144 mm
Capacidade de carga dinâmica: 1.500 kg | estática: 4.000 kg
Entradas: 4 livres
Palete padronizado e reforçado para armazenagem e transporte de mercadorias.',
    48.00,
    65,
    TRUE,
    'palete-euro-epal.jpg'
),
(
    4,
    'Produto de demonstração (inativo)',
    'Registro inativo mantido para preservar dados históricos de teste.',
    120.00,
    9,
    FALSE,
    NULL
),
(
    5,
    'Palete de Plástico (inativo — teste)',
    'Registro fictício mantido exclusivamente para demonstração acadêmica de produto inativo. Não é comercializado pela S Ferraretto, que vende apenas paletes de madeira.',
    0.00,
    0,
    FALSE,
    NULL
);

-- ====================== PEDIDOS ======================
-- Fluxo: pendente -> confirmado -> pronto_retirada -> entregue (ou cancelado).
-- O estoque baixa quando o administrador CONFIRMA (pedidos 1, 2, 4 a 12 já baixaram).
--   Entregues (geram venda): 1, 2, 4, 6, 7 e 8 (o 8 foi entregue hoje)
--   Cancelados: 3 (antes de confirmar, sem mexer no estoque) e 5 (depois de confirmar: estoque devolvido)
--   Prontos para retirada: 9 (retirada HOJE) e 10 (amanhã)
--   Confirmados: 11 e 12
--   Pendentes: 13, 14 e 15 (cabem no estoque: servem para demonstrar o "Confirmar")
INSERT INTO pedido (id, cliente_id, status, previsao_busca, observacao, criado_em) VALUES
(1, 3, 'entregue', TIMESTAMP(CURDATE() - INTERVAL 78 DAY, '10:00:00'), NULL, NOW() - INTERVAL 80 DAY),
(2, 4, 'entregue', TIMESTAMP(CURDATE() - INTERVAL 63 DAY, '09:00:00'), 'Vamos buscar com caminhão próprio.', NOW() - INTERVAL 65 DAY),
(3, 6, 'cancelado', NULL, NULL, NOW() - INTERVAL 55 DAY),
(4, 5, 'entregue', TIMESTAMP(CURDATE() - INTERVAL 43 DAY, '14:00:00'), NULL, NOW() - INTERVAL 45 DAY),
(5, 7, 'cancelado', TIMESTAMP(CURDATE() - INTERVAL 32 DAY, '08:00:00'), NULL, NOW() - INTERVAL 35 DAY),
(6, 3, 'entregue', TIMESTAMP(LAST_DAY(CURDATE() - INTERVAL 1 MONTH), '10:00:00'), NULL, TIMESTAMP(LAST_DAY(CURDATE() - INTERVAL 1 MONTH) - INTERVAL 2 DAY, '09:00:00')),
(7, 1, 'entregue', TIMESTAMP(CURDATE() - INTERVAL 10 DAY, '16:00:00'), NULL, NOW() - INTERVAL 12 DAY),
(8, 6, 'entregue', TIMESTAMP(CURDATE(), '09:00:00'), NULL, NOW() - INTERVAL 2 DAY),
(9, 4, 'pronto_retirada', TIMESTAMP(CURDATE(), '10:00:00'), NULL, NOW() - INTERVAL 3 DAY),
(10, 5, 'pronto_retirada', TIMESTAMP(CURDATE() + INTERVAL 1 DAY, '15:00:00'), 'Separar os mais novos, por favor.', NOW() - INTERVAL 2 DAY),
(11, 7, 'confirmado', TIMESTAMP(CURDATE() + INTERVAL 2 DAY, '09:00:00'), NULL, NOW() - INTERVAL 2 DAY),
(12, 1, 'confirmado', TIMESTAMP(CURDATE() + INTERVAL 3 DAY, '16:00:00'), NULL, NOW() - INTERVAL 1 DAY),
(13, 3, 'pendente', TIMESTAMP(CURDATE() + INTERVAL 4 DAY, '08:00:00'), 'Precisamos de nota fiscal no CNPJ da empresa.', NOW() - INTERVAL 1 DAY),
(14, 6, 'pendente', NULL, 'Posso retirar no fim da tarde.', NOW() - INTERVAL 3 HOUR),
(15, 1, 'pendente', NULL, NULL, NOW() - INTERVAL 1 HOUR);

-- ====================== ITENS DOS PEDIDOS ======================
INSERT INTO pedido_item (pedido_id, produto_id, quantidade, preco_unitario, subtotal) VALUES
(1, 1, 40, 45.00, 1800.00),
(2, 2, 60, 25.00, 1500.00),
(2, 1, 10, 45.00, 450.00),
(3, 3, 2, 75.00, 150.00),
(4, 3, 15, 75.00, 1125.00),
(5, 4, 10, 120.00, 1200.00),
(6, 1, 30, 45.00, 1350.00),
(6, 4, 4, 120.00, 480.00),
(7, 2, 20, 25.00, 500.00),
(8, 1, 5, 45.00, 225.00),
(9, 2, 40, 25.00, 1000.00),
(10, 3, 6, 75.00, 450.00),
(11, 1, 20, 45.00, 900.00),
(11, 3, 4, 75.00, 300.00),
(12, 4, 3, 120.00, 360.00),
(13, 1, 50, 45.00, 2250.00),
(14, 2, 8, 25.00, 200.00),
(15, 3, 5, 75.00, 375.00),
(15, 2, 10, 25.00, 250.00);

-- ====================== VENDAS ======================
-- Uma venda para cada pedido entregue. A do pedido 8 é de hoje (o cartão "Vendas do mês" nunca fica zerado).
INSERT INTO venda (id, pedido_id, valor_total, data_venda) VALUES
(1, 1, 1800.00, NOW() - INTERVAL 78 DAY),
(2, 2, 1950.00, NOW() - INTERVAL 63 DAY),
(3, 4, 1125.00, NOW() - INTERVAL 43 DAY),
(4, 6, 1830.00, TIMESTAMP(LAST_DAY(CURDATE() - INTERVAL 1 MONTH), '14:00:00')),
(5, 7, 500.00, NOW() - INTERVAL 10 DAY),
(6, 8, 225.00, NOW());

-- ====================== NOTAS DEMONSTRATIVAS ======================
-- Todas as vendas possuem uma nota demonstrativa ativa.
-- Os números e documentos são fictícios e não possuem validade fiscal.
-- A nota antiga da venda 2 permanece cancelada para demonstrar o histórico.

INSERT INTO nota (
    id,
    venda_id,
    numero,
    natureza_operacao,
    valor_total,
    status,
    link_pdf,
    data_emissao
) VALUES
(1, 1, 'NF-DEMO-000001', 'Venda de mercadoria', 1800.00, 'emitida', '/notas/nota-demonstrativa.pdf', NOW() - INTERVAL 78 DAY),
(2, 2, 'NF-DEMO-000002-C2', 'Venda de mercadoria', 1950.00, 'cancelada', '/notas/nota-demonstrativa.pdf', NOW() - INTERVAL 63 DAY),
(3, 2, 'NF-DEMO-000002', 'Venda de mercadoria', 1950.00, 'emitida', '/notas/nota-demonstrativa.pdf', NOW() - INTERVAL 62 DAY),
(4, 3, 'NF-DEMO-000003', 'Venda de mercadoria', 1125.00, 'emitida', '/notas/nota-demonstrativa.pdf', NOW() - INTERVAL 43 DAY),
(5, 5, 'NF-DEMO-000005', 'Venda de mercadoria', 500.00, 'emitida', '/notas/nota-demonstrativa.pdf', NOW() - INTERVAL 10 DAY),
(6, 4, 'NF-DEMO-000004', 'Venda de mercadoria', 1830.00, 'emitida', '/notas/nota-demonstrativa.pdf', TIMESTAMP(LAST_DAY(CURDATE() - INTERVAL 1 MONTH), '14:00:00')),
(7, 6, 'NF-DEMO-000006', 'Venda de mercadoria', 225.00, 'emitida', '/notas/nota-demonstrativa.pdf', NOW());

-- ITENS DAS NOTAS (iguais aos itens dos pedidos das vendas)

INSERT INTO nota_item (
    nota_id,
    produto_id,
    quantidade,
    preco_unitario,
    subtotal
) VALUES
(1, 1, 40, 45.00, 1800.00),

(2, 2, 60, 25.00, 1500.00),
(2, 1, 10, 45.00, 450.00),

(3, 2, 60, 25.00, 1500.00),
(3, 1, 10, 45.00, 450.00),

(4, 3, 15, 75.00, 1125.00),

(5, 2, 20, 25.00, 500.00),

(6, 1, 30, 45.00, 1350.00),
(6, 4, 4, 120.00, 480.00),

(7, 1, 5, 45.00, 225.00);

-- ====================== MOVIMENTAÇÕES DE ESTOQUE ======================
-- Responsável: administrador 2. Em ordem de data.
-- Com pedido_id = feitas pelo sistema ao confirmar/cancelar; sem pedido_id = registradas à mão.
INSERT INTO movimentacao_estoque (produto_id, pedido_id, usuario_id, tipo, quantidade, motivo, data_mov) VALUES
(1, NULL, 2, 'entrada', 150, 'Estoque inicial (inventário de abertura)', NOW() - INTERVAL 90 DAY),
(2, NULL, 2, 'entrada', 150, 'Estoque inicial (inventário de abertura)', NOW() - INTERVAL 90 DAY),
(3, NULL, 2, 'entrada', 60, 'Estoque inicial (inventário de abertura)', NOW() - INTERVAL 90 DAY),
(4, NULL, 2, 'entrada', 16, 'Estoque inicial (inventário de abertura)', NOW() - INTERVAL 90 DAY),
(1, 1, 2, 'saida', 40, 'Confirmação do pedido nº 1', NOW() - INTERVAL 79 DAY),
(2, 2, 2, 'saida', 60, 'Confirmação do pedido nº 2', NOW() - INTERVAL 64 DAY),
(1, 2, 2, 'saida', 10, 'Confirmação do pedido nº 2', NOW() - INTERVAL 64 DAY),
(1, NULL, 2, 'entrada', 100, 'Chegada de lote do fornecedor', NOW() - INTERVAL 50 DAY),
(3, 4, 2, 'saida', 15, 'Confirmação do pedido nº 4', NOW() - INTERVAL 44 DAY),
(4, 5, 2, 'saida', 10, 'Confirmação do pedido nº 5', NOW() - INTERVAL 34 DAY),
(4, 5, 2, 'entrada', 10, 'Cancelamento do pedido nº 5 (estoque devolvido)', NOW() - INTERVAL 33 DAY),
(2, NULL, 2, 'entrada', 100, 'Chegada de lote do fornecedor', NOW() - INTERVAL 30 DAY),
(1, NULL, 2, 'saida', 3, 'Avaria no transporte (3 paletes quebrados)', NOW() - INTERVAL 28 DAY),
(1, 6, 2, 'saida', 30, 'Confirmação do pedido nº 6', TIMESTAMP(LAST_DAY(CURDATE() - INTERVAL 1 MONTH) - INTERVAL 1 DAY, '10:00:00')),
(4, 6, 2, 'saida', 4, 'Confirmação do pedido nº 6', TIMESTAMP(LAST_DAY(CURDATE() - INTERVAL 1 MONTH) - INTERVAL 1 DAY, '10:00:00')),
(3, NULL, 2, 'entrada', 30, 'Chegada de lote do fornecedor', NOW() - INTERVAL 15 DAY),
(2, 7, 2, 'saida', 20, 'Confirmação do pedido nº 7', NOW() - INTERVAL 11 DAY),
(2, NULL, 2, 'saida', 2, 'Ajuste de inventário (contagem menor que o sistema)', NOW() - INTERVAL 8 DAY),
(2, 9, 2, 'saida', 40, 'Confirmação do pedido nº 9', NOW() - INTERVAL 3 DAY),
(3, 10, 2, 'saida', 6, 'Confirmação do pedido nº 10', NOW() - INTERVAL 2 DAY),
(1, 11, 2, 'saida', 20, 'Confirmação do pedido nº 11', NOW() - INTERVAL 1 DAY),
(3, 11, 2, 'saida', 4, 'Confirmação do pedido nº 11', NOW() - INTERVAL 1 DAY),
(4, 12, 2, 'saida', 3, 'Confirmação do pedido nº 12', NOW() - INTERVAL 1 DAY),
(1, 8, 2, 'saida', 5, 'Confirmação do pedido nº 8', NOW() - INTERVAL 1 DAY);

UPDATE movimentacao_estoque
SET motivo = REPLACE(
    motivo,
    CONCAT('pedido nº ', pedido_id),
    CONCAT('pedido ', LPAD(pedido_id, 6, '0'))
)
WHERE pedido_id IS NOT NULL
  AND motivo LIKE '%pedido nº %';

-- ====================== DQL - CONSULTAS ======================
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

-- FIM DA ENTREGA E2 - BANCO DE DADOS I
