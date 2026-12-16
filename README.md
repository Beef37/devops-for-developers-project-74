# DevOps for Developers — Fastify Blog

[![CI](https://github.com/Beef37/devops-for-developers-project-74/actions/workflows/push.yml/badge.svg)](https://github.com/Beef37/devops-for-developers-project-74/actions/workflows/push.yml)
[![hexlet-check](https://github.com/Beef37/devops-for-developers-project-74/actions/workflows/hexlet-check.yml/badge.svg)](https://github.com/Beef37/devops-for-developers-project-74/actions)

Учебный проект Хекслета по автоматизации развёртывания,
тестирования и публикации веб-приложения с помощью Docker.

## Стек технологий

- Docker и Docker Compose
- Node.js 26
- Fastify
- pnpm
- PostgreSQL
- Caddy
- GitHub Actions
- Docker Hub
- Make

## Архитектура

Приложение состоит из трёх сервисов.

| Сервис | Назначение | Порт |
|---|---|---|
| app | Веб-приложение Fastify | 8080 |
| db | База данных PostgreSQL | 5432 |
| caddy | Reverse Proxy и HTTPS | 80, 443 |

Caddy принимает запросы пользователей и перенаправляет
их приложению. Данные PostgreSQL сохраняются в именованном томе.

## Требования

- Git
- Docker Engine
- Docker Compose v2 или новее
- GNU Make
- Свободные порты 80 и 443

Node.js, pnpm и PostgreSQL устанавливаются внутри контейнеров.

## Установка и запуск

```bash
git clone https://github.com/Beef37/devops-for-developers-project-74.git
cd devops-for-developers-project-74
make compose-setup
docker compose up -d --build
```

Команда `make compose-setup` создаёт файл `.env` из
`.env.example`, устанавливает зависимости и собирает приложение.

После запуска дождитесь готовности приложения.

Откройте https://localhost

HTTP-запросы автоматически перенаправляются на HTTPS.
Caddy использует локальный центр сертификации, поэтому браузер
может показать предупреждение о недоверенном сертификате.

Проверка доступности приложения:

```bash
curl -ks -o /dev/null -w "%{http_code}\n" https://localhost
```

Ожидаемый HTTP-код — 200.

## Переменные окружения

Настройки подключения к PostgreSQL находятся в корневом `.env`.

| Переменная | Назначение |
|---|---|
| DATABASE_HOST | Адрес сервера PostgreSQL |
| DATABASE_NAME | Имя базы данных |
| DATABASE_USERNAME | Имя пользователя |
| DATABASE_PASSWORD | Пароль пользователя |

Шаблон настроек находится в `.env.example`.
Файл `.env` исключён из Git.

## Основные команды

| Команда | Назначение |
|---|---|
| make prepare-env | Подготовка переменных окружения |
| make compose-build | Сборка образов |
| make compose-setup | Установка зависимостей |
| make compose-up | Запуск окружения разработки |
| make compose-down | Остановка окружения |
| make compose-test | Запуск тестов |
| make ci | Запуск тестов в изолированном окружении |

## Управление контейнерами

Просмотр состояния сервисов:

```bash
docker compose ps
```

Просмотр логов:

```bash
docker compose logs -f
```

Остановка и повторный запуск с сохранением данных:

```bash
docker compose down
docker compose up -d
```

Полная очистка окружения:

```bash
docker compose down -v
```

Внимание! Последняя команда удаляет тома проекта,
включая данные PostgreSQL и сертификаты Caddy.

## Проверка базы данных

Создайте статью на странице https://localhost/articles/new

Получить список статей:

```bash
docker compose exec db psql -U postgres -c 'SELECT title FROM articles'
```

Получить количество статей:

```bash
docker compose exec db psql -U postgres -c 'SELECT COUNT(*) FROM articles'
```

## Тестирование

```bash
make ci
```

Тесты запускаются в отдельном проекте Docker Compose
с именем `blog-test` и собственной базой данных.

После выполнения тестов контейнеры, сеть и тома
тестового проекта удаляются.

При падении тестов команда возвращает ненулевой код завершения.

## Непрерывная интеграция

GitHub Actions автоматически запускается при каждом push.

1. Получение исходного кода.
2. Авторизация в Docker Hub.
3. Запуск тестов через Docker Compose.
4. Сборка production-образа после успешных тестов.
5. Публикация образа в Docker Hub.
6. Вывод digest образа в сводку запуска.

При падении тестов публикация образа пропускается.

## Docker Hub

[Репозиторий образов](https://hub.docker.com/r/romandizendorf/devops-for-developers-project-74)

Имя образа:

```text
romandizendorf/devops-for-developers-project-74
```

Для каждого успешного запуска CI публикуются два тега:

- `latest` — актуальная версия образа.
- Полный SHA коммита — версия образа для конкретного коммита.

Скачать последнюю версию:

```bash
docker pull romandizendorf/devops-for-developers-project-74:latest
```

Получить образ текущего коммита:

```bash
REPO=romandizendorf/devops-for-developers-project-74
COMMIT=$(git rev-parse HEAD)
docker pull "$REPO:$COMMIT"
```

Проверить digest опубликованного образа:

```bash
docker buildx imagetools inspect "$REPO:$COMMIT"
```

Верхнее значение Digest должно совпадать с digest из
Summary соответствующего запуска GitHub Actions.

Для определения исходного коммита образа откройте Docker Hub
и найдите полный SHA-тег с тем же digest.

## Ссылки

- [GitHub Actions](https://github.com/Beef37/devops-for-developers-project-74/actions)
- [Docker Hub](https://hub.docker.com/r/romandizendorf/devops-for-developers-project-74)
- [Исходное приложение](https://github.com/hexlet-components/js-fastify-blog)
- [Учебный проект Хекслета](https://ru.hexlet.io/programs/devops-for-developers)
