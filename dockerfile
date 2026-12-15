# Imagem oficial do PHP com Apache; o Moodle será adicionado por nós.
FROM php:8.3-apache
# Configura parâmetros recomendados pelo Moodle.
COPY docker/php.ini /usr/local/etc/php/conf.d/moodle.ini
# Dependências necessárias para compilar as extensões do PHP.
RUN apt-get update && apt-get install -y \
    libfreetype6-dev \
    libjpeg62-turbo-dev \
    libpng-dev \
    libicu-dev \
    libzip-dev \
    libxml2-dev \
    libonig-dev \
    libcurl4-openssl-dev \
    && docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install -j"$(nproc)" \
       mysqli pdo_mysql intl soap zip gd opcache exif mbstring curl \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Configura o Apache para utilizar a pasta public do Moodle.
COPY docker/apache-moodle.conf /etc/apache2/sites-available/000-default.conf

RUN a2enmod rewrite headers expires

# Copia o código-fonte do Moodle para a imagem.
WORKDIR /var/www/html
COPY . /var/www/html/

# Cria a pasta que armazenará os dados enviados ao Moodle.
RUN mkdir -p /var/moodledata \
    && chown -R www-data:www-data /var/moodledata \
    && chmod 770 /var/moodledata

EXPOSE 80

CMD ["apache2-foreground"]

# Adiciona o script responsável por gerar a configuração do Moodle.
COPY docker/entrypoint.sh /usr/local/bin/entrypoint-moodle.sh

RUN chmod +x /usr/local/bin/entrypoint-moodle.sh

# Executa a configuração automática e inicia o Apache.
ENTRYPOINT ["/usr/local/bin/entrypoint-moodle.sh"]
