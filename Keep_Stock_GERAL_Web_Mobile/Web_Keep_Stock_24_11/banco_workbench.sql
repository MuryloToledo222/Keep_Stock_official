-- =============================================================
-- CONTROLE DE ESTOQUE - ESQUEMA PARA MARIADB
-- Conversao de PostgreSQL para MariaDB (InnoDB / utf8mb4)
-- Cria 27 tabelas e seus relacionamentos.
-- Execute em um banco novo. Nao remove tabelas ou dados existentes.
-- =============================================================

CREATE DATABASE IF NOT EXISTS `Keep_Stock`
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE `Keep_Stock`;

-- =============================================================
-- 1. TABELAS INDEPENDENTES
-- =============================================================

CREATE TABLE `areas_estoque` (
  `id_area` BIGINT NOT NULL AUTO_INCREMENT,
  `nome` VARCHAR(255),
  `descricao` VARCHAR(255),
  `area_rua` VARCHAR(255),
  `area_codigo` VARCHAR(255),
  `distancia_entre_prat` VARCHAR(255),
  `temperatura_max` INT,
  `temperatura_min` INT,
  `umidade_max` INT,
  `umidade_min` INT,
  `quantidade_prateleiras` INT DEFAULT 4,
  `andares_prateleira` INT DEFAULT 4,
  `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT `areas_estoque_pkey` PRIMARY KEY (`id_area`)
) ENGINE=InnoDB;

CREATE TABLE `produtos` (
  `id_produto` BIGINT NOT NULL AUTO_INCREMENT,
  `nome` VARCHAR(255) NOT NULL,
  `categoria` VARCHAR(255),
  `descricao` TEXT,
  `fornecedor` VARCHAR(255),
  `valor_unitario_venda` DECIMAL(15,2),
  `quantidade_minima` INT,
  `controlado` VARCHAR(255),
  `unidade_medida` VARCHAR(255),
  `valor_unitario_custo` DECIMAL(15,2),
  `quantidade_atual` INT,
  `imagem_url` LONGTEXT,
  `id_area` BIGINT,
  `prateleira` INT,
  `andar` INT,
  `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT `produtos_pkey` PRIMARY KEY (`id_produto`),
  CONSTRAINT `produtos_id_area_fkey`
    FOREIGN KEY (`id_area`) REFERENCES `areas_estoque` (`id_area`)
) ENGINE=InnoDB;

CREATE TABLE `fornecedores` (
  `id_fornecedor` BIGINT NOT NULL AUTO_INCREMENT,
  `nome` VARCHAR(255),
  `cnpj` VARCHAR(255),
  `telefone` VARCHAR(255),
  `email` VARCHAR(255),
  `cep` VARCHAR(255),
  `imagem_url` LONGTEXT,
  `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT `fornecedores_pkey` PRIMARY KEY (`id_fornecedor`)
) ENGINE=InnoDB;

CREATE TABLE `clientes` (
  `id_cliente` BIGINT NOT NULL AUTO_INCREMENT,
  `nome` VARCHAR(255),
  `cpf_cnpj` VARCHAR(255),
  `telefone` VARCHAR(255),
  `email` VARCHAR(255),
  `codigo_postal` VARCHAR(255),
  `imagem_url` LONGTEXT,
  `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT `clientes_pkey` PRIMARY KEY (`id_cliente`)
) ENGINE=InnoDB;

CREATE TABLE `descarte_motivos` (
  `id_motivo` BIGINT NOT NULL AUTO_INCREMENT,
  `descricao` VARCHAR(255),
  CONSTRAINT `descarte_motivos_pkey` PRIMARY KEY (`id_motivo`)
) ENGINE=InnoDB;

CREATE TABLE `usuarios` (
  `id_usuario` BIGINT NOT NULL AUTO_INCREMENT,
  `nome` VARCHAR(255),
  `email` VARCHAR(255) NOT NULL,
  `senha` VARCHAR(255),
  `cpf` VARCHAR(255),
  `criado_em` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  `imagem_url` LONGTEXT,
  CONSTRAINT `usuarios_pkey` PRIMARY KEY (`id_usuario`),
  CONSTRAINT `usuarios_email_key` UNIQUE (`email`),
  CONSTRAINT `usuarios_cpf_key` UNIQUE (`cpf`)
) ENGINE=InnoDB;

CREATE TABLE `permissoes` (
  `id_permissao` BIGINT NOT NULL AUTO_INCREMENT,
  `recurso` VARCHAR(255),
  `acao` VARCHAR(255),
  CONSTRAINT `permissoes_pkey` PRIMARY KEY (`id_permissao`)
) ENGINE=InnoDB;

-- =============================================================
-- 2. TABELAS COM RELACIONAMENTOS (PAIS CRIADOS ACIMA)
-- =============================================================

CREATE TABLE `camaras_frias` (
  `id_camara_fria` BIGINT NOT NULL AUTO_INCREMENT,
  `nome` VARCHAR(255),
  `temperatura_atual` DECIMAL(10,2),
  `temperatura_min` DECIMAL(10,2),
  `temperatura_max` DECIMAL(10,2),
  `id_area` BIGINT,
  CONSTRAINT `camaras_frias_pkey` PRIMARY KEY (`id_camara_fria`),
  CONSTRAINT `camaras_frias_id_area_fkey`
    FOREIGN KEY (`id_area`) REFERENCES `areas_estoque` (`id_area`)
) ENGINE=InnoDB;

CREATE TABLE `funcionarios` (
  `id_funcionario` BIGINT NOT NULL AUTO_INCREMENT,
  `id_usuario` BIGINT,
  `cargo` VARCHAR(255),
  `setor` VARCHAR(255),
  `imagem_url` LONGTEXT,
  CONSTRAINT `funcionarios_pkey` PRIMARY KEY (`id_funcionario`),
  CONSTRAINT `funcionarios_id_usuario_fkey`
    FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id_usuario`)
) ENGINE=InnoDB;

CREATE TABLE `lotes` (
  `id_lote` BIGINT NOT NULL AUTO_INCREMENT,
  `id_fornecedor` BIGINT,
  `id_produto` BIGINT NOT NULL,
  `numero_lote` VARCHAR(255),
  `data_fabricacao` DATE,
  `data_validade` DATE,
  `quantidade_minima` INT NOT NULL,
  `quantidade` INT NOT NULL,
  `criado_em` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT `lotes_pkey` PRIMARY KEY (`id_lote`),
  CONSTRAINT `lotes_id_fornecedor_fkey`
    FOREIGN KEY (`id_fornecedor`) REFERENCES `fornecedores` (`id_fornecedor`),
  CONSTRAINT `lotes_id_produto_fkey`
    FOREIGN KEY (`id_produto`) REFERENCES `produtos` (`id_produto`)
) ENGINE=InnoDB;

CREATE TABLE `pedidos` (
  `id_pedido` BIGINT NOT NULL AUTO_INCREMENT,
  `id_cliente` BIGINT,
  `data_pedido` DATE DEFAULT (CURRENT_DATE),
  `status_pedido` VARCHAR(255),
  `data_prevista` DATE,
  `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT `pedidos_pkey` PRIMARY KEY (`id_pedido`),
  CONSTRAINT `pedidos_id_cliente_fkey`
    FOREIGN KEY (`id_cliente`) REFERENCES `clientes` (`id_cliente`)
) ENGINE=InnoDB;

CREATE TABLE `sensores` (
  `id_sensor` BIGINT NOT NULL AUTO_INCREMENT,
  `tipo` VARCHAR(255),
  `localizacao` VARCHAR(255),
  `id_area` BIGINT,
  `modelo` VARCHAR(255),
  `descricao` VARCHAR(255),
  `nome` VARCHAR(255),
  `device_id` VARCHAR(255),
  `prateleira` INT,
  `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT `sensores_pkey` PRIMARY KEY (`id_sensor`),
  CONSTRAINT `sensores_id_area_fkey`
    FOREIGN KEY (`id_area`) REFERENCES `areas_estoque` (`id_area`)
) ENGINE=InnoDB;

CREATE TABLE `leituras` (
  `id_leitura` BIGINT NOT NULL AUTO_INCREMENT,
  `id_sensor` BIGINT,
  `device_id` VARCHAR(255) NOT NULL,
  `sensor` VARCHAR(255) NOT NULL,
  `temperatura` DOUBLE,
  `umidade` DOUBLE,
  `distancia` DOUBLE,
  `rfid_uid` VARCHAR(255),
  `timestamp` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT `leituras_pkey` PRIMARY KEY (`id_leitura`),
  INDEX `leituras_id_sensor_idx` (`id_sensor`, `timestamp`),
  INDEX `leituras_device_id_idx` (`device_id`, `timestamp`),
  CONSTRAINT `leituras_id_sensor_fkey`
    FOREIGN KEY (`id_sensor`) REFERENCES `sensores` (`id_sensor`)
) ENGINE=InnoDB;

CREATE TABLE `pedido_itens` (
  `id_item` BIGINT NOT NULL AUTO_INCREMENT,
  `id_pedido` BIGINT NOT NULL,
  `id_produto` BIGINT NOT NULL,
  `quantidade` INT NOT NULL,
  `preco_unitario` DECIMAL(15,2),
  CONSTRAINT `pedido_itens_pkey` PRIMARY KEY (`id_item`),
  CONSTRAINT `pedido_itens_id_pedido_fkey`
    FOREIGN KEY (`id_pedido`) REFERENCES `pedidos` (`id_pedido`),
  CONSTRAINT `pedido_itens_id_produto_fkey`
    FOREIGN KEY (`id_produto`) REFERENCES `produtos` (`id_produto`)
) ENGINE=InnoDB;

CREATE TABLE `entradas_produtos` (
  `id_entrada` BIGINT NOT NULL AUTO_INCREMENT,
  `id_produto` BIGINT NOT NULL,
  `quantidade` INT NOT NULL,
  `data_entrada` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  `id_usuario` BIGINT,
  CONSTRAINT `entradas_produtos_pkey` PRIMARY KEY (`id_entrada`),
  CONSTRAINT `entradas_produtos_id_usuario_fkey`
    FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id_usuario`),
  CONSTRAINT `entradas_produtos_id_produto_fkey`
    FOREIGN KEY (`id_produto`) REFERENCES `produtos` (`id_produto`)
) ENGINE=InnoDB;

CREATE TABLE `movimentacoes_estoque` (
  `id_movimentacoes_estoque` BIGINT NOT NULL AUTO_INCREMENT,
  `id_lote` BIGINT NOT NULL,
  `tipo_movimentacao` VARCHAR(255),
  `quantidade` INT,
  `data_hora` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  `id_usuario` BIGINT,
  CONSTRAINT `movimentacoes_estoque_pkey` PRIMARY KEY (`id_movimentacoes_estoque`),
  CONSTRAINT `movimentacoes_estoque_id_lote_fkey`
    FOREIGN KEY (`id_lote`) REFERENCES `lotes` (`id_lote`),
  CONSTRAINT `movimentacoes_estoque_id_usuario_fkey`
    FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id_usuario`)
) ENGINE=InnoDB;

CREATE TABLE `descartes` (
  `id_descarte` BIGINT NOT NULL AUTO_INCREMENT,
  `id_lote` BIGINT NOT NULL,
  `id_motivo` BIGINT NOT NULL,
  `quantidade` INT NOT NULL,
  `data_descarte` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  `id_usuario` BIGINT NOT NULL,
  `observacao` VARCHAR(255),
  CONSTRAINT `descartes_pkey` PRIMARY KEY (`id_descarte`),
  CONSTRAINT `descartes_id_lote_fkey`
    FOREIGN KEY (`id_lote`) REFERENCES `lotes` (`id_lote`),
  CONSTRAINT `descartes_id_motivo_fkey`
    FOREIGN KEY (`id_motivo`) REFERENCES `descarte_motivos` (`id_motivo`),
  CONSTRAINT `descartes_id_usuario_fkey`
    FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id_usuario`)
) ENGINE=InnoDB;

CREATE TABLE `alertas` (
  `id_alerta` BIGINT NOT NULL AUTO_INCREMENT,
  `tipo_alerta` VARCHAR(255),
  `mensagem` TEXT,
  `nivel` VARCHAR(255),
  `id_lote` BIGINT,
  `id_camara` BIGINT,
  `data_criacao` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT `alertas_pkey` PRIMARY KEY (`id_alerta`),
  CONSTRAINT `alertas_id_lote_fkey`
    FOREIGN KEY (`id_lote`) REFERENCES `lotes` (`id_lote`),
  CONSTRAINT `alertas_id_camara_fkey`
    FOREIGN KEY (`id_camara`) REFERENCES `camaras_frias` (`id_camara_fria`)
) ENGINE=InnoDB;

CREATE TABLE `temperaturas_controladas` (
  `id_registro` BIGINT NOT NULL AUTO_INCREMENT,
  `id_sensor` BIGINT NOT NULL,
  `valor` DECIMAL(10,2) NOT NULL,
  `data_hora` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  `status_sensor` VARCHAR(255),
  CONSTRAINT `temperaturas_controladas_pkey` PRIMARY KEY (`id_registro`),
  CONSTRAINT `temperaturas_controladas_id_sensor_fkey`
    FOREIGN KEY (`id_sensor`) REFERENCES `sensores` (`id_sensor`)
) ENGINE=InnoDB;

CREATE TABLE `devolucao` (
  `id_devolucao` BIGINT NOT NULL AUTO_INCREMENT,
  `id_lote` BIGINT NOT NULL,
  `motivo` TEXT NOT NULL,
  `data_inicio` DATE DEFAULT (CURRENT_DATE),
  `data_fim` DATE,
  `criado_em` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT `devolucao_pkey` PRIMARY KEY (`id_devolucao`),
  CONSTRAINT `devolucao_id_lote_fkey`
    FOREIGN KEY (`id_lote`) REFERENCES `lotes` (`id_lote`)
) ENGINE=InnoDB;

CREATE TABLE `inspecoes_estoque` (
  `id_inspecao_estoque` BIGINT NOT NULL AUTO_INCREMENT,
  `id_lote` BIGINT NOT NULL,
  `quantidade_contada` INT NOT NULL,
  `status_inspecoes_estoque` VARCHAR(255),
  `observacao` VARCHAR(255),
  `id_usuario` BIGINT NOT NULL,
  `data_inspecao` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT `inspecoes_estoque_pkey` PRIMARY KEY (`id_inspecao_estoque`),
  CONSTRAINT `inspecoes_estoque_id_lote_fkey`
    FOREIGN KEY (`id_lote`) REFERENCES `lotes` (`id_lote`),
  CONSTRAINT `inspecoes_estoque_id_usuario_fkey`
    FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id_usuario`)
) ENGINE=InnoDB;

CREATE TABLE `inspecoes_recebimento` (
  `id_inspecao` BIGINT NOT NULL AUTO_INCREMENT,
  `id_entrada` BIGINT NOT NULL,
  `id_usuario` BIGINT NOT NULL,
  `status_inspecoes_recebimento` VARCHAR(255),
  `observacao` VARCHAR(255),
  `data_inspecao` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT `inspecoes_recebimento_pkey` PRIMARY KEY (`id_inspecao`),
  CONSTRAINT `inspecoes_recebimento_id_entrada_fkey`
    FOREIGN KEY (`id_entrada`) REFERENCES `entradas_produtos` (`id_entrada`),
  CONSTRAINT `inspecoes_recebimento_id_usuario_fkey`
    FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id_usuario`)
) ENGINE=InnoDB;

CREATE TABLE `notificacoes` (
  `id_notificacao` BIGINT NOT NULL AUTO_INCREMENT,
  `id_usuario` BIGINT NOT NULL,
  `titulo` VARCHAR(255),
  `mensagem` TEXT,
  `lida` BOOLEAN DEFAULT FALSE,
  `tipo` VARCHAR(50),
  `link` VARCHAR(255),
  `data_envio` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT `notificacoes_pkey` PRIMARY KEY (`id_notificacao`),
  CONSTRAINT `notificacoes_id_usuario_fkey`
    FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id_usuario`)
) ENGINE=InnoDB;

CREATE TABLE `saidas_produtos` (
  `id_saida` BIGINT NOT NULL AUTO_INCREMENT,
  `id_produto` BIGINT NOT NULL,
  `id_usuario` BIGINT,
  `id_cliente` BIGINT,
  `quantidade` INT NOT NULL,
  `tipo_saida` VARCHAR(255),
  `id_pedido` BIGINT,
  `data_saida` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT `saidas_produtos_pkey` PRIMARY KEY (`id_saida`),
  CONSTRAINT `saidas_produtos_id_pedido_fkey`
    FOREIGN KEY (`id_pedido`) REFERENCES `pedidos` (`id_pedido`),
  CONSTRAINT `saidas_produtos_id_usuario_fkey`
    FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id_usuario`),
  CONSTRAINT `saidas_produtos_id_cliente_fkey`
    FOREIGN KEY (`id_cliente`) REFERENCES `clientes` (`id_cliente`),
  CONSTRAINT `saidas_produtos_id_produto_fkey`
    FOREIGN KEY (`id_produto`) REFERENCES `produtos` (`id_produto`)
) ENGINE=InnoDB;

CREATE TABLE `auditoria` (
  `id_log` BIGINT NOT NULL AUTO_INCREMENT,
  `id_usuario` BIGINT,
  `acao` TEXT,
  `tabela_afetada` VARCHAR(255),
  `data_hora` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT `auditoria_pkey` PRIMARY KEY (`id_log`),
  CONSTRAINT `logs_sistema_id_usuario_fkey`
    FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id_usuario`)
) ENGINE=InnoDB;

CREATE TABLE `ocorrencias` (
  `id_ocorrencia` BIGINT NOT NULL AUTO_INCREMENT,
  `id_area` BIGINT,
  `id_sensor` BIGINT,
  `tipo` VARCHAR(50) NOT NULL,
  `titulo` VARCHAR(255) NOT NULL,
  `descricao` TEXT,
  `status` VARCHAR(50) DEFAULT 'Aberta',
  `origem` VARCHAR(50) DEFAULT 'Manual',
  `id_usuario` BIGINT,
  `data_ocorrencia` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT `ocorrencias_pkey` PRIMARY KEY (`id_ocorrencia`),
  CONSTRAINT `ocorrencias_id_area_fkey`
    FOREIGN KEY (`id_area`) REFERENCES `areas_estoque` (`id_area`),
  CONSTRAINT `ocorrencias_id_sensor_fkey`
    FOREIGN KEY (`id_sensor`) REFERENCES `sensores` (`id_sensor`),
  CONSTRAINT `ocorrencias_id_usuario_fkey`
    FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id_usuario`)
) ENGINE=InnoDB;

CREATE TABLE `preferencias_usuario` (
  `id_preferencia` BIGINT NOT NULL AUTO_INCREMENT,
  `id_usuario` BIGINT NOT NULL,
  `notificar_estoque_baixo` BOOLEAN DEFAULT TRUE,
  `notificar_pedidos` BOOLEAN DEFAULT TRUE,
  `notificar_sensores` BOOLEAN DEFAULT TRUE,
  `updated_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT `preferencias_usuario_pkey` PRIMARY KEY (`id_preferencia`),
  CONSTRAINT `preferencias_usuario_id_usuario_key` UNIQUE (`id_usuario`),
  CONSTRAINT `preferencias_usuario_id_usuario_fkey`
    FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id_usuario`)
) ENGINE=InnoDB;

-- =============================================================
-- VALIDACAO MANUAL APOS A EXECUCAO
-- =============================================================
-- SHOW TABLES;
-- SELECT COUNT(*) AS total_tabelas FROM information_schema.tables
-- WHERE table_schema = 'Keep_Stock' AND table_type = 'BASE TABLE';
-- Esperado: 27.
