-- 1. Tabela de saldo dos clientes e tabela de faturas
CREATE TABLE clientes_saldo (
    cliente_id VARCHAR(20) PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    saldo NUMERIC(12, 2) NOT NULL CHECK (saldo >= 0)
);

CREATE TABLE faturas (
    fatura_id SERIAL PRIMARY KEY,
    cliente_id VARCHAR(20) NOT NULL REFERENCES clientes_saldo(cliente_id),
    valor NUMERIC(12, 2) NOT NULL CHECK (valor > 0),
    status VARCHAR(20) NOT NULL,
    emitida_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Insercao de dados iniciais e 2 faturas
INSERT INTO clientes_saldo (cliente_id, nome, saldo) VALUES
    ('CLI-01', 'Ana Costa', 600.00),
    ('CLI-02', 'Pedro Lima', 80.00);

INSERT INTO faturas (cliente_id, valor, status) VALUES
    ('CLI-01', 200.00, 'PAGA'),
    ('CLI-02', 80.00, 'PAGA');

-- 3. Soma do valor total faturado
SELECT SUM(valor) AS valor_total_faturado
FROM faturas
WHERE status = 'PAGA';

-- 4. BONUS: Transacao que falha se o saldo for insuficiente (ROLLBACK)
-- Tentativa de cobrar R$ 250,00 do CLI-02 (que tem apenas R$ 80,00)
BEGIN;

UPDATE clientes_saldo
SET saldo = saldo - 250.00
WHERE cliente_id = 'CLI-02' AND saldo >= 250.00;

-- Como o saldo nao e suficiente, nenhuma linha e atualizada e desfazemos tudo:
ROLLBACK;

-- Exemplo de transacao valida (saldo suficiente):
BEGIN;

UPDATE clientes_saldo
SET saldo = saldo - 100.00
WHERE cliente_id = 'CLI-01' AND saldo >= 100.00;

INSERT INTO faturas (cliente_id, valor, status)
VALUES ('CLI-01', 100.00, 'PAGA');

COMMIT;