# goliat

This project is licensed under the [MIT License](LICENSE).

## boot the app
```
RAILS_ENV=production bin/rails assets:precompile

RAILS_ENV=production bin/rails server
```

## requirements

* Ruby version `ruby 4.0.10`

* System dependencies `bundle install`


## to do

- [x] when importing presentes por pabellón: mark as inactive the ones who are not present
- [] associate person#pabellon
- [x] associate LegacyPersonActivity to parseable to track what file is it imported from
- [x] LegacyPersonActivity.where(start_date is invalid)
- [x] some LegacyPersonActivity used to be Cultural but they need to be updated to be Educativo

## ERD

```
bundle exec erd --generator=graphviz --filetype=pdf
bundle exec erd --generator=graphviz --filetype=png
```

## specs

```
RAILS_ENV=test bundle exec rspec spec
RAILS_ENV=test bundle exec rspec --format json --out spec_results.json spec
RAILS_ENV=test bundle exec rspec --format h --out spec_results.html spec
```

## rubocop
```
./bin/rubocop -a
```

## yard
```
bundle exec yard doc

bundle exec yard server -p 3000 --reload > log/yard.log

bundle exec yard graph --protected --full --dependencies | dot -T pdf -o diagram.pdf
```

## backup db

```
pg_dump postgres://postgres:password@db/goliat_production -Fc -f backup.dump

pg_restore --dbname="postgres://postgres:password@db/goliat_production" backup.dump
```

## build docker container for prod

```
docker compose -f docker-compose.yml up -d --build
```

## run background jobs

Production jobs use Rails Active Job with Solid Queue, backed by the `goliat_prod_queue` PostgreSQL database. Docker Compose runs the worker separately from the web server using the same production image. The worker starts after the web service is healthy; the web entrypoint prepares the databases before it becomes healthy.

Mission Control Jobs is available at `/jobs` for viewing queues, workers, and failed jobs, and retrying or discarding failures. Access requires a signed-in user.

Start or update the app and worker together:

```
docker compose up -d
```

By default, each worker container runs one Solid Queue process. Set `JOB_CONCURRENCY` in the environment to increase the process count, or run more worker containers:

```
JOB_CONCURRENCY=2 docker compose up -d
docker compose up -d --scale worker=2
```

Concurrency applies per worker container. Scale gradually and keep database capacity in mind. Check worker output with `docker compose logs -f worker`. Jobs should tolerate retries and avoid duplicating side effects when retried.

## build docker images

### base

```
docker build -t xoom7533/goliat-base:0.0.1 . -f goliat-base.Dockerfile
docker tag xoom7533/goliat-base:0.0.1 xoom7533/goliat-base:latest
docker image push xoom7533/goliat-base:0.0.1
docker image push xoom7533/goliat-base:latest
```

### prod

```
docker compose -f docker-compose.yml up --build
docker tag xoom7533/goliat-prod:0.0.19 xoom7533/goliat-prod:latest
docker image push xoom7533/goliat-prod:0.0.19
docker image push xoom7533/goliat-prod:latest

# for local:
docker compose --env-file local.env -f docker-compose.yml up -d --build
```

## docker containers for dev env

1. list all containers:

```
~ % docker ps -a
CONTAINER ID   IMAGE         COMMAND                  CREATED        STATUS                        PORTS                    NAMES
3479cb09c955   ruby          "bash"                   22 hours ago   Exited (255) 16 minutes ago   0.0.0.0:3000->3000/tcp   betstabe-web-run-bb12aea16e44
178a9c024913   postgres:14   "docker-entrypoint.s…"   23 hours ago   Exited (255) 16 minutes ago   0.0.0.0:5432->5432/tcp   betstabe-db-1
```

2. boot db container:
```
~ % docker start 178a9c024913
```

3. boot app container:
```
~ % docker start 3479cb09c955
```

4. log into app container:
```
~ % docker exec -ti 3479cb09c955 bash
```

5. boot app:
```
root@3479cb09c955:/app# RAILS_ENV=production ./goliat/bin/rails s

```

6. head to:

```
http://localhost:3000/
```

## dev deps
```
postgresql-client
tmux
build-essential
graphviz
git
nano
```

### how to update pabellones

tasks:

    people:import_listado_pabellones
    people:mark_all_presentes_as_indefinido
    people:update_pabellones
