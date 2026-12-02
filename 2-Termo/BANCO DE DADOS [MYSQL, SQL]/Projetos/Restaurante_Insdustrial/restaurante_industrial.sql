-- Active: 1794917651416@@127.0.0.1@3308@restaurante_industrial
DROP DATABASE IF EXISTS restaurante_industrial;
CREATE DATABASE restaurante_industrial;
USE restaurante_industrial;

-- DDL
-- Armazena os clientes que fazem pedidos.
CREATE TABLE cliente (
    id_cliente INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    cpf CHAR(11) UNIQUE,
    telefone VARCHAR(20),
    criado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
)

-- Armazena os fornecedores dos produtos.
CREATE TABLE fornecedor (
    id_fornecedor INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    razao_social VARCHAR(120) NOT NULL,
    cnpj CHAR(14) NOT NULL UNIQUE,
    telefone VARCHAR(20),
    criado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
)

-- Armazena os produtos e seus preços atuais.
CREATE TABLE produto (
    id_produto INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    descricao VARCHAR(255),
    preco_atual DECIMAL(10,2) NOT NULL,
    ativo BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT ck_produto_preco CHECK (preco_atual >= 0)
)

-- Relaciona produtos e fornecedores em uma relação muitos-para-muitos.
CREATE TABLE produto_fornecedor (
    id_produto INT UNSIGNED NOT NULL,
    id_fornecedor INT UNSIGNED NOT NULL,
    codigo_fornecedor VARCHAR(50),
    preco_fornecedor DECIMAL(10,2) NOT NULL,
    prazo_entrega_dias SMALLINT UNSIGNED,
    fornecedor_principal BOOLEAN NOT NULL DEFAULT FALSE,
    PRIMARY KEY (id_produto, id_fornecedor),
    CONSTRAINT fk_pf_produto FOREIGN KEY (id_produto) REFERENCES produto(id_produto),
    CONSTRAINT fk_pf_fornecedor FOREIGN KEY (id_fornecedor) REFERENCES fornecedor(id_fornecedor),
    CONSTRAINT ck_pf_preco CHECK (preco_fornecedor >= 0)
)

-- Registra o pedido, seu cliente, total e status.
CREATE TABLE pedido (
    id_pedido INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT UNSIGNED NOT NULL,
    data_pedido DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    valor_total DECIMAL(10,2) NOT NULL DEFAULT 0,
    status ENUM('ABERTO', 'FECHADO', 'CANCELADO') NOT NULL DEFAULT 'ABERTO',
    CONSTRAINT fk_pedido_cliente FOREIGN KEY (id_cliente) REFERENCES cliente(id_cliente),
    CONSTRAINT ck_pedido_total CHECK (valor_total >= 0)
)

-- Registra os produtos, quantidades e preços de cada pedido.
CREATE TABLE item_pedido (
    id_pedido INT UNSIGNED NOT NULL,
    id_produto INT UNSIGNED NOT NULL,
    quantidade INT UNSIGNED NOT NULL,
    preco_unitario DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (id_pedido, id_produto),
    CONSTRAINT fk_item_pedido FOREIGN KEY (id_pedido) REFERENCES pedido(id_pedido),
    CONSTRAINT fk_item_produto FOREIGN KEY (id_produto) REFERENCES produto(id_produto),
    CONSTRAINT ck_item_quantidade CHECK (quantidade > 0),
    CONSTRAINT ck_item_preco CHECK (preco_unitario >= 0)
)

-- Mantém o saldo atual e o estoque mínimo de cada produto.
CREATE TABLE estoque (
    id_produto INT UNSIGNED PRIMARY KEY,
    quantidade_atual INT UNSIGNED NOT NULL DEFAULT 0,
    estoque_minimo INT UNSIGNED NOT NULL DEFAULT 0,
    atualizado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_estoque_produto FOREIGN KEY (id_produto) REFERENCES produto(id_produto),
    CONSTRAINT ck_estoque_minimo CHECK (estoque_minimo >= 0)
)

-- Guarda o histórico de entradas e saídas do estoque.
CREATE TABLE movimentacao_estoque (
    id_movimentacao BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_produto INT UNSIGNED NOT NULL,
    tipo ENUM('ENTRADA', 'SAIDA') NOT NULL,
    quantidade INT UNSIGNED NOT NULL,
    motivo VARCHAR(150) NOT NULL,
    id_pedido INT UNSIGNED,
    movimentado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_mov_produto FOREIGN KEY (id_produto) REFERENCES produto(id_produto),
    CONSTRAINT fk_mov_pedido FOREIGN KEY (id_pedido) REFERENCES pedido(id_pedido),
    CONSTRAINT ck_mov_quantidade CHECK (quantidade > 0)
)

-- DML
-- Insere clientes de teste; o terceiro será usado no DELETE seguro.
INSERT INTO cliente (id_cliente, nome, cpf, telefone) VALUES
(1, 'Empresa Alfa', '11111111111', '11999999999'),
(2, 'Empresa Beta', '22222222222', '11888888888'),
(3, 'Empresa Temporaria', '33333333333', '11777777777');

-- Insere fornecedores para abastecer os produtos.
INSERT INTO fornecedor (id_fornecedor, razao_social, cnpj, telefone) VALUES
(1, 'Fornecedor Alimentar Ltda', '11111111000111', '1133333333'),
(2, 'Distribuidora Industrial Ltda', '22222222000122', '1144444444'),
(3, 'Fornecedor Alternativo Ltda', '33333333000133', '1155555555');

-- Insere os produtos disponíveis no restaurante.
INSERT INTO produto (id_produto, nome, descricao, preco_atual) VALUES
(1, 'Arroz', 'Arroz branco para refeições', 25.00),
(2, 'Feijão', 'Feijão carioca', 12.00),
(3, 'Frango', 'Filé de frango', 30.00),
(4, 'Salada', 'Salada de folhas variadas', 8.00),
(5, 'Macarrão', 'Macarrão para acompanhamento', 9.50),
(6, 'Batata', 'Batata inglesa', 7.00),
(7, 'Carne bovina', 'Carne bovina para refeições', 38.00),
(8, 'Peixe', 'Filé de peixe congelado', 35.00),
(9, 'Tomate', 'Tomate fresco para salada', 6.50),
(10, 'Cebola', 'Cebola branca', 5.00),
(11, 'Óleo', 'Óleo de soja', 8.90),
(12, 'Farinha', 'Farinha de trigo', 6.80),
(13, 'Leite', 'Leite integral', 5.90),
(14, 'Suco', 'Suco concentrado de frutas', 11.00);

-- Define fornecedores, preços de compra e prazos de entrega dos produtos.
INSERT INTO produto_fornecedor
(id_produto, id_fornecedor, codigo_fornecedor, preco_fornecedor, prazo_entrega_dias, fornecedor_principal)
VALUES
(1, 1, 'ARR-001', 22.00, 3, TRUE),
(1, 3, 'ARR-ALT', 21.50, 5, FALSE),
(2, 1, 'FEI-001', 10.00, 3, TRUE),
(3, 2, 'FRA-001', 27.00, 2, TRUE),
(4, 2, 'SAL-001', 6.00, 1, TRUE),
(5, 1, 'MAC-001', 7.50, 4, TRUE),
(6, 1, 'BAT-001', 5.50, 3, TRUE),
(7, 2, 'CAR-001', 34.00, 2, TRUE),
(8, 2, 'PEI-001', 31.00, 2, TRUE),
(9, 3, 'TOM-001', 4.50, 2, TRUE),
(10, 3, 'CEB-001', 3.50, 2, TRUE),
(11, 1, 'OLE-001', 7.00, 5, TRUE),
(12, 1, 'FAR-001', 5.50, 4, TRUE),
(13, 2, 'LEI-001', 4.80, 2, TRUE),
(14, 3, 'SUC-001', 8.50, 3, TRUE);

-- Cria dois pedidos inicialmente abertos.
INSERT INTO pedido (id_pedido, id_cliente, valor_total, status) VALUES
(1, 1, 0.00, 'ABERTO'),
(2, 2, 0.00, 'ABERTO');

-- Adiciona os itens e registra o preço praticado em cada pedido.
INSERT INTO item_pedido (id_pedido, id_produto, quantidade, preco_unitario) VALUES
(1, 1, 10, 25.00),
(1, 2, 5, 12.00),
(1, 3, 8, 30.00),
(2, 1, 4, 25.00),
(2, 4, 10, 8.00);

-- Cria o saldo inicial e o limite mínimo de cada produto.
INSERT INTO estoque (id_produto, quantidade_atual, estoque_minimo) VALUES
(1, 100, 20),
(2, 80, 20),
(3, 50, 10),
(4, 15, 20),
(5, 60, 15),
(6, 45, 10),
(7, 35, 10),
(8, 25, 8),
(9, 18, 20),
(10, 30, 10),
(11, 40, 12),
(12, 22, 8),
(13, 50, 15),
(14, 28, 10);

-- Atualiza o total de cada pedido com base nos seus itens.
UPDATE pedido p
SET valor_total = (
    SELECT COALESCE(SUM(i.quantidade * i.preco_unitario), 0)
    FROM item_pedido i
    WHERE i.id_pedido = p.id_pedido
);

-- Exclui somente o cliente temporário que não possui pedidos.
DELETE c
FROM cliente c
WHERE c.id_cliente = 3
  AND NOT EXISTS (SELECT 1 FROM pedido p WHERE p.id_cliente = c.id_cliente);

-- DQL 1: lista os produtos, quantidades e subtotais de cada pedido.
SELECT p.id_pedido, c.nome AS cliente, pr.nome AS produto,
       i.quantidade, i.preco_unitario,
       i.quantidade * i.preco_unitario AS subtotal
FROM pedido p
JOIN cliente c ON c.id_cliente = p.id_cliente
JOIN item_pedido i ON i.id_pedido = p.id_pedido
JOIN produto pr ON pr.id_produto = i.id_produto
ORDER BY p.id_pedido, pr.nome;

-- DQL 2: compara o total armazenado com o total calculado.
SELECT p.id_pedido, c.nome AS cliente, p.valor_total AS total_armazenado,
       COALESCE(SUM(i.quantidade * i.preco_unitario), 0) AS total_calculado
FROM pedido p
JOIN cliente c ON c.id_cliente = p.id_cliente
LEFT JOIN item_pedido i ON i.id_pedido = p.id_pedido
GROUP BY p.id_pedido, c.nome, p.valor_total;

-- DQL 3: identifica produtos abaixo do estoque mínimo.
SELECT pr.id_produto, pr.nome, e.quantidade_atual, e.estoque_minimo
FROM produto pr
JOIN estoque e ON e.id_produto = pr.id_produto
WHERE e.quantidade_atual < e.estoque_minimo
ORDER BY e.quantidade_atual;

-- DQL 4: encontra o produto mais solicitado nos pedidos.
SELECT pr.id_produto, pr.nome, SUM(i.quantidade) AS quantidade_solicitada
FROM produto pr
JOIN item_pedido i ON i.id_produto = pr.id_produto
GROUP BY pr.id_produto, pr.nome
ORDER BY quantidade_solicitada DESC
LIMIT 1;

-- DQL 5: mostra os fornecedores relacionados a cada produto.
SELECT pr.nome AS produto, f.razao_social AS fornecedor,
       pf.preco_fornecedor, pf.prazo_entrega_dias, pf.fornecedor_principal
FROM produto pr
JOIN produto_fornecedor pf ON pf.id_produto = pr.id_produto
JOIN fornecedor f ON f.id_fornecedor = pf.id_fornecedor
ORDER BY pr.nome, pf.fornecedor_principal DESC, f.razao_social;

-- DQL 6: soma as movimentações de estoque por produto e tipo.
SELECT pr.nome AS produto, m.tipo, SUM(m.quantidade) AS quantidade_total
FROM movimentacao_estoque m
JOIN produto pr ON pr.id_produto = m.id_produto
GROUP BY pr.id_produto, pr.nome, m.tipo
ORDER BY pr.nome, m.tipo;

-- TCL: baixa o estoque e fecha o pedido dentro de uma única transação.
START TRANSACTION;

-- Bloqueia os saldos durante a operação para evitar conflito entre usuários.
SELECT id_produto, quantidade_atual
FROM estoque
WHERE id_produto IN (1, 2, 3)
FOR UPDATE;

-- Baixa do estoque conforme as quantidades do pedido 1.
UPDATE estoque e
JOIN item_pedido i ON i.id_produto = e.id_produto
SET e.quantidade_atual = e.quantidade_atual - i.quantidade
WHERE i.id_pedido = 1
  AND e.quantidade_atual >= i.quantidade;

-- Registra o histórico das saídas realizadas.
INSERT INTO movimentacao_estoque
(id_produto, tipo, quantidade, motivo, id_pedido)
SELECT id_produto, 'SAIDA', quantidade, 'Atendimento do pedido 1', id_pedido
FROM item_pedido
WHERE id_pedido = 1;

-- Fecha o pedido somente depois de processar seus itens.
UPDATE pedido SET status = 'FECHADO' WHERE id_pedido = 1;
COMMIT;

-- Demonstra uma operação inválida que não pode gerar saldo negativo.
START TRANSACTION;
UPDATE estoque
SET quantidade_atual = quantidade_atual - 1000
WHERE id_produto = 4 AND quantidade_atual >= 1000;
ROLLBACK;

-- Índices aceleram filtros, relacionamentos e consultas por data.
CREATE INDEX idx_pedido_cliente_data ON pedido (id_cliente, data_pedido);
CREATE INDEX idx_estoque_saldo_minimo ON estoque (quantidade_atual, estoque_minimo);
CREATE INDEX idx_movimentacao_produto_data ON movimentacao_estoque (id_produto, movimentado_em);

-- EXPLAIN 1: analisa o plano de busca de pedidos por cliente.
EXPLAIN
SELECT id_pedido, data_pedido, status, valor_total
FROM pedido
WHERE id_cliente = 1
ORDER BY data_pedido DESC;

-- EXPLAIN 2: analisa o plano de busca do histórico de um produto.
EXPLAIN
SELECT id_movimentacao, tipo, quantidade, movimentado_em
FROM movimentacao_estoque
WHERE id_produto = 1
ORDER BY movimentado_em DESC;

-- Normalização: 1FN remove grupos repetitivos; 2FN separa os
-- atributos dependentes da chave composta; 3FN elimina dependências transitivas.
-- O DER deve conter CLIENTE, PEDIDO, ITEM_PEDIDO, PRODUTO, FORNECEDOR,
-- PRODUTO_FORNECEDOR, ESTOQUE e MOVIMENTACAO_ESTOQUE.
