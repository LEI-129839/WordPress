# WordPress – CV de Afonso Ribeiro (129839)

Instância do WordPress com o meu CV, executada com Docker Compose
(Engenharia de Software, Ficha 6, parte C).

## Estrutura

```
WordPress/
|-- docker-compose.yml   <- WordPress, MySQL 8 e phpMyAdmin
|-- .env                 <- passwords usadas pelo docker-compose.yml
|-- db/
|   `-- backup.sql       <- mysqldump da base de dados "wordpress"
|-- wp-content/          <- temas, plugins e uploads
|-- backup.sh            <- gera db/backup.sql e copia o wp-content do contentor
|-- cv.sh                <- cria a página "Curriculum Vitae" e põe-na como página inicial
`-- README.md
```

## Como executar

```bash
docker compose up -d
```

Na primeira execução o MySQL importa automaticamente `db/backup.sql`,
por isso o site aparece já com o CV.

| Serviço | Endereço | Utilizador | Password |
|---|---|---|---|
| WordPress (site) | http://localhost (porta 80) | – | – |
| WordPress (wp-admin) | http://localhost/wp-admin/ (porta 80) | `afonso129839` | `cv129839wp` |
| phpMyAdmin | http://localhost:8081 (porta 8081) | `root` | valor de `MYSQL_ROOT_PASSWORD` no `.env` |

## Atualizar o backup

Com os contentores em execução:

```bash
./backup.sh
```

O script executa:

```bash
docker exec <ID_contentor_MySQL> mysqldump -uroot -p<MYSQL_ROOT_PASSWORD> --single-transaction --set-gtid-purged=OFF wordpress > db/backup.sql
docker cp <ID_contentor_wordpress>:/var/www/html/wp-content ./wp-content
```
