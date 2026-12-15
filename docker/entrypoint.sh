#!/bin/sh
set -e

# Prepara o diretório de dados do Moodle.
mkdir -p /var/moodledata
chown -R www-data:www-data /var/moodledata
chmod 770 /var/moodledata

# Gera a configuração caso ela ainda não exista.
if [ ! -f /var/www/html/config.php ]; then
    cat > /var/www/html/config.php <<'PHP'
<?php

unset($CFG);
global $CFG;
$CFG = new stdClass();

$CFG->dbtype = 'mariadb';
$CFG->dblibrary = 'native';
$CFG->dbhost = getenv('DB_HOST') ?: 'db';
$CFG->dbname = getenv('DB_NAME') ?: 'moodle';
$CFG->dbuser = getenv('DB_USER') ?: 'moodleuser';
$CFG->dbpass = getenv('DB_PASSWORD');
$CFG->prefix = 'mdl_';

$CFG->dboptions = array(
    'dbpersist' => 0,
    'dbport' => '',
    'dbsocket' => '',
    'dbcollation' => 'utf8mb4_unicode_ci',
);

$CFG->wwwroot = getenv('MOODLE_WWWROOT') ?: 'http://localhost:8080';
$CFG->routerconfigured = true;
$CFG->dataroot = '/var/moodledata';
$CFG->admin = 'admin';
$CFG->directorypermissions = 02777;

require_once(__DIR__ . '/lib/setup.php');
PHP

    chmod 644 /var/www/html/config.php
fi

# Inicia o Apache.
exec apache2-foreground

