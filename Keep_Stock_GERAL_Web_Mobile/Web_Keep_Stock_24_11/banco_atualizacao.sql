-- =============================================================
-- ATUALIZACAO DO BANCO KEEP STOCK (MARIADB)
-- Executar em um banco criado pelo banco_workbench.sql antigo.
-- Nao remove tabelas nem dados.
-- =============================================================

USE `Keep_Stock`;

-- =============================================================
-- 1. DATA DE ATUALIZACAO DOS REGISTROS
-- =============================================================

ALTER TABLE `areas_estoque`
  MODIFY `updated_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP;

ALTER TABLE `produtos`
  MODIFY `updated_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP;

ALTER TABLE `fornecedores`
  MODIFY `updated_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP;

ALTER TABLE `clientes`
  MODIFY `updated_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP;

ALTER TABLE `pedidos`
  MODIFY `updated_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP;

-- =============================================================
-- 2. SENSORES E LEITURAS
-- =============================================================

ALTER TABLE `sensores`
  ADD COLUMN IF NOT EXISTS `device_id` VARCHAR(255) NULL,
  ADD COLUMN IF NOT EXISTS `prateleira` INT NULL,
  ADD COLUMN IF NOT EXISTS `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  ADD COLUMN IF NOT EXISTS `updated_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP;

ALTER TABLE `leituras`
  ADD COLUMN IF NOT EXISTS `id_sensor` BIGINT NULL,
  ADD INDEX IF NOT EXISTS `leituras_id_sensor_idx` (`id_sensor`, `timestamp`),
  ADD INDEX IF NOT EXISTS `leituras_device_id_idx` (`device_id`, `timestamp`);

-- As chaves estrangeiras ficam em comandos separados para o script poder ser executado de novo
ALTER TABLE `leituras`
  ADD CONSTRAINT `leituras_id_sensor_fkey` FOREIGN KEY IF NOT EXISTS (`id_sensor`) REFERENCES `sensores` (`id_sensor`);

-- =============================================================
-- 3. AREAS
-- =============================================================

ALTER TABLE `areas_estoque`
  ADD COLUMN IF NOT EXISTS `umidade_min` INT NULL,
  ADD COLUMN IF NOT EXISTS `umidade_max` INT NULL,
  ADD COLUMN IF NOT EXISTS `quantidade_prateleiras` INT NULL DEFAULT 4,
  ADD COLUMN IF NOT EXISTS `andares_prateleira` INT NULL DEFAULT 4;

-- =============================================================
-- 4. PRODUTOS
-- =============================================================

ALTER TABLE `produtos`
  ADD COLUMN IF NOT EXISTS `id_area` BIGINT NULL,
  ADD COLUMN IF NOT EXISTS `prateleira` INT NULL,
  ADD COLUMN IF NOT EXISTS `andar` INT NULL;

ALTER TABLE `produtos`
  ADD CONSTRAINT `produtos_id_area_fkey` FOREIGN KEY IF NOT EXISTS (`id_area`) REFERENCES `areas_estoque` (`id_area`);

-- =============================================================
-- 5. SAIDAS GERADAS POR PEDIDOS
-- =============================================================

ALTER TABLE `saidas_produtos`
  ADD COLUMN IF NOT EXISTS `id_pedido` BIGINT NULL;

ALTER TABLE `saidas_produtos`
  ADD CONSTRAINT `saidas_produtos_id_pedido_fkey` FOREIGN KEY IF NOT EXISTS (`id_pedido`) REFERENCES `pedidos` (`id_pedido`);

-- =============================================================
-- 6. NOTIFICACOES
-- =============================================================

ALTER TABLE `notificacoes`
  ADD COLUMN IF NOT EXISTS `tipo` VARCHAR(50) NULL,
  ADD COLUMN IF NOT EXISTS `link` VARCHAR(255) NULL;

-- =============================================================
-- 7. OCORRENCIAS (ADEQUACOES E PROBLEMAS)
-- =============================================================

CREATE TABLE IF NOT EXISTS `ocorrencias` (
  `id_ocorrencia` BIGINT NOT NULL AUTO_INCREMENT,
  `id_area` BIGINT NULL,
  `id_sensor` BIGINT NULL,
  `tipo` VARCHAR(50) NOT NULL,
  `titulo` VARCHAR(255) NOT NULL,
  `descricao` TEXT,
  `status` VARCHAR(50) DEFAULT 'Aberta',
  `origem` VARCHAR(50) DEFAULT 'Manual',
  `id_usuario` BIGINT NULL,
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

-- =============================================================
-- 8. PREFERENCIAS DO USUARIO
-- =============================================================

CREATE TABLE IF NOT EXISTS `preferencias_usuario` (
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
-- 9. IMAGENS SALVAS NO BANCO
-- =============================================================

ALTER TABLE `produtos` MODIFY `imagem_url` LONGTEXT NULL;
ALTER TABLE `clientes` MODIFY `imagem_url` LONGTEXT NULL;
ALTER TABLE `fornecedores` MODIFY `imagem_url` LONGTEXT NULL;
ALTER TABLE `usuarios` MODIFY `imagem_url` LONGTEXT NULL;
ALTER TABLE `funcionarios` MODIFY `imagem_url` LONGTEXT NULL;
