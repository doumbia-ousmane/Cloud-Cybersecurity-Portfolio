-- Script de préparation de la base de données MariaDB pour GLPI
-- Exécution : sudo mariadb < scripts/prepare_mariadb_glpi.sql

CREATE DATABASE IF NOT EXISTS glpi CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

CREATE USER IF NOT EXISTS 'glpi_user'@'localhost' IDENTIFIED BY 'Base7006';
ALTER USER 'glpi_user'@'localhost' IDENTIFIED BY 'Base7006';

GRANT ALL PRIVILEGES ON glpi.* TO 'glpi_user'@'localhost';
GRANT SELECT ON mysql.time_zone_name TO 'glpi_user'@'localhost';

FLUSH PRIVILEGES;
