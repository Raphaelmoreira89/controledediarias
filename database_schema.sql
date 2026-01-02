-- Esquema SQL para Sistema de Gestão de Equipes e Custos
-- Desenvolvido por CMdesenvolvimento

-- 1. Tabela de Obras (Locais de Trabalho)
CREATE TABLE obras (
    id VARCHAR(50) PRIMARY KEY,
    numero_obra VARCHAR(20) NOT NULL UNIQUE, -- Nome da obra registrado por número
    endereco TEXT,
    responsavel VARCHAR(100),
    data_cadastro TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Tabela de Colaboradores (Funcionários)
CREATE TABLE colaboradores (
    id VARCHAR(50) PRIMARY KEY,
    nome VARCHAR(150) NOT NULL,
    cpf VARCHAR(14) UNIQUE,
    telefone VARCHAR(20),
    chave_pix VARCHAR(100),
    regime VARCHAR(20) CHECK (regime IN ('clt', 'diarista', 'empreitada')),
    valor_base DECIMAL(10, 2) NOT NULL, -- Salário ou valor da diária
    data_cadastro TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 3. Tabela de Relacionamento (Múltiplas Obras por Colaborador)
CREATE TABLE colaborador_obras (
    colaborador_id VARCHAR(50),
    obra_id VARCHAR(50),
    PRIMARY KEY (colaborador_id, obra_id),
    FOREIGN KEY (colaborador_id) REFERENCES colaboradores(id) ON DELETE CASCADE,
    FOREIGN KEY (obra_id) REFERENCES obras(id) ON DELETE CASCADE
);

-- 4. Tabela de Lançamentos Diários (Trabalho e Custos)
CREATE TABLE lancamentos (
    id VARCHAR(50) PRIMARY KEY,
    colaborador_id VARCHAR(50) NOT NULL,
    lancador_id VARCHAR(50) NOT NULL, -- Identifica quem registrou (Auditoria)
    obra_id VARCHAR(50) NOT NULL,      -- Identifica onde o custo foi gerado
    data_registro TIMESTAMP NOT NULL,
    horas_normais DECIMAL(4, 2) DEFAULT 8.0,
    horas_extras DECIMAL(4, 2) DEFAULT 0.0,
    vales DECIMAL(10, 2) DEFAULT 0.0,
    is_feriado BOOLEAN DEFAULT FALSE,
    is_fechado BOOLEAN DEFAULT FALSE, -- Trava de segurança (Item 5 da proposta)
    FOREIGN KEY (colaborador_id) REFERENCES colaboradores(id),
    FOREIGN KEY (obra_id) REFERENCES obras(id)
);

-- 5. Índices para Otimização e Busca (Dashboard)
CREATE INDEX idx_lancamentos_data ON lancamentos(data_registro);
CREATE INDEX idx_lancamentos_fechado ON lancamentos(is_fechado);
CREATE INDEX idx_colaborador_nome ON colaboradores(nome);

-- Sugestão de Visão para o Administrador (Gasto por Obra)
CREATE VIEW v_resumo_custos_obra AS
SELECT 
    o.numero_obra,
    o.responsavel,
    SUM(l.horas_extras) as total_extras,
    SUM(l.vales) as total_vales,
    COUNT(l.id) as total_presencas
FROM obras o
LEFT JOIN lancamentos l ON o.id = l.obra_id
GROUP BY o.id;
