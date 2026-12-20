#!/bin/bash
# Cria a página "Curriculum Vitae" no WordPress e põe-na como página inicial.
# Usar com o docker compose já a correr:  ./cv.sh
set -e
cd "$(dirname "$0")"
NET=$(docker inspect wp-wordpress -f '{{range $k, $v := .NetworkSettings.Networks}}{{$k}}{{end}}')
set -a; . ./.env; set +a
wp() {
  docker run --rm -i --user 33:33 --volumes-from wp-wordpress --network "$NET" \
    -e WORDPRESS_DB_HOST=db:3306 -e WORDPRESS_DB_NAME="$MYSQL_DATABASE" \
    -e WORDPRESS_DB_USER="$MYSQL_USER" -e WORDPRESS_DB_PASSWORD="$MYSQL_PASSWORD" \
    wordpress:cli wp "$@"
}

CONTENT=$(cat <<'HTML'
<!-- wp:paragraph {"fontSize":"large"} -->
<p class="has-large-font-size"><strong>Afonso Ribeiro</strong><br>Estudante de Engenharia Informática no Iscte – Instituto Universitário de Lisboa (n.º 129839)</p>
<!-- /wp:paragraph -->

<!-- wp:heading -->
<h2 class="wp-block-heading">Sobre mim</h2>
<!-- /wp:heading -->

<!-- wp:paragraph -->
<p>Estudante da Licenciatura em Engenharia Informática, com interesse em desenvolvimento de software, qualidade de código e automação (testes, integração e entrega contínuas). Gosto de trabalhar em equipa e de transformar requisitos em software que funciona e é fácil de manter.</p>
<!-- /wp:paragraph -->

<!-- wp:heading -->
<h2 class="wp-block-heading">Formação</h2>
<!-- /wp:heading -->

<!-- wp:list -->
<ul class="wp-block-list"><!-- wp:list-item -->
<li><strong>Licenciatura em Engenharia Informática</strong> – Iscte – Instituto Universitário de Lisboa (em curso)</li>
<!-- /wp:list-item --></ul>
<!-- /wp:list -->

<!-- wp:heading -->
<h2 class="wp-block-heading">Competências técnicas</h2>
<!-- /wp:heading -->

<!-- wp:list -->
<ul class="wp-block-list"><!-- wp:list-item -->
<li><strong>Programação:</strong> Java (POO), Python, SQL, HTML/CSS</li>
<!-- /wp:list-item -->

<!-- wp:list-item -->
<li><strong>Testes:</strong> JUnit 5, Selenium, Selenide, relatórios Allure</li>
<!-- /wp:list-item -->

<!-- wp:list-item -->
<li><strong>Qualidade de software:</strong> SonarQube Cloud, Qodana, Checkstyle, métricas de código e refabricação</li>
<!-- /wp:list-item -->

<!-- wp:list-item -->
<li><strong>DevOps:</strong> Git e GitHub, GitHub Actions (CI/CD), Maven, Docker e Docker Compose, GitHub Pages</li>
<!-- /wp:list-item --></ul>
<!-- /wp:list -->

<!-- wp:heading -->
<h2 class="wp-block-heading">Projetos</h2>
<!-- /wp:heading -->

<!-- wp:list -->
<ul class="wp-block-list"><!-- wp:list-item -->
<li><strong>Battleship 2.0</strong> (Engenharia de Software, em grupo) – jogo da batalha naval em Java com servidor REST. Testes unitários, refabricações, quality gates com Qodana e Checkstyle, imagem Docker publicada no Docker Hub e pipeline completa de CI/CD com GitHub Actions, SonarQube Cloud e documentação no GitHub Pages.</li>
<!-- /wp:list-item -->

<!-- wp:list-item -->
<li><strong>Testes de aceitação web</strong> (Engenharia de Software, em grupo) – testes automáticos de interface com Selenium e Selenide sobre um jogo online, organizados por user stories e com relatórios Allure.</li>
<!-- /wp:list-item -->

<!-- wp:list-item -->
<li><strong>CV em WordPress</strong> – este site, executado com Docker Compose (WordPress, MySQL e phpMyAdmin).</li>
<!-- /wp:list-item --></ul>
<!-- /wp:list -->

<!-- wp:heading -->
<h2 class="wp-block-heading">Línguas</h2>
<!-- /wp:heading -->

<!-- wp:list -->
<ul class="wp-block-list"><!-- wp:list-item -->
<li>Português – língua materna</li>
<!-- /wp:list-item -->

<!-- wp:list-item -->
<li>Inglês – bom nível (leitura técnica, escrita e conversação)</li>
<!-- /wp:list-item --></ul>
<!-- /wp:list -->

<!-- wp:heading -->
<h2 class="wp-block-heading">Contactos</h2>
<!-- /wp:heading -->

<!-- wp:list -->
<ul class="wp-block-list"><!-- wp:list-item -->
<li>GitHub: <a href="https://github.com/LEI-129839">github.com/LEI-129839</a></li>
<!-- /wp:list-item -->

<!-- wp:list-item -->
<li>Lisboa, Portugal</li>
<!-- /wp:list-item --></ul>
<!-- /wp:list -->
HTML
)

ID=$(wp post list --post_type=page --title="Curriculum Vitae" --field=ID --format=ids)
if [ -n "$ID" ]; then
  wp post update "$ID" --post_content="$CONTENT" --post_status=publish
else
  ID=$(wp post create --post_type=page --post_title="Curriculum Vitae" --post_status=publish --post_content="$CONTENT" --porcelain)
fi
wp option update show_on_front page
wp option update page_on_front "$ID"
wp option update blogdescription "Curriculum Vitae – Engenharia Informática, Iscte"
echo "Página Curriculum Vitae (id $ID) publicada como página inicial: http://localhost"
