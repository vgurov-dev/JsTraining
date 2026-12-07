# Короткие команды для учебного окружения. Всё выполняется внутри контейнера node.
COMPOSE := docker compose
SERVICE := node

# Номер темы можно писать и как 1, и как 01 — приводим к двум цифрам
ifdef t
TOPIC := $(if $(filter $(t),0 1 2 3 4 5 6 7 8 9),0$(t),$(t))
TEST_GLOB := topics/$(TOPIC)-*/tests/**/*.test.js
else
TEST_GLOB := topics/*/tests/**/*.test.js
endif

.DEFAULT_GOAL := help
.PHONY: help up down run test shell

help:
	@echo "Команды:"
	@echo "  make up                                  — поднять контейнер node"
	@echo "  make down                                — остановить и удалить контейнер"
	@echo "  make run f=playground/hello.js           — запустить файл"
	@echo "  make test t=01                           — тесты темы 01 (без t — все тесты)"
	@echo "  make shell                               — Node.js REPL внутри контейнера"
	@echo "  make shell cmd=sh                        — обычный sh внутри контейнера"

up:
	$(COMPOSE) up -d

down:
	$(COMPOSE) down

# Если контейнер ещё не запущен — поднимаем его сами
define ensure_up
	@$(COMPOSE) ps --status running --services 2>/dev/null | grep -qx $(SERVICE) || $(COMPOSE) up -d
endef

run:
	@if [ -z "$(f)" ]; then echo "Укажи файл: make run f=playground/hello.js"; exit 1; fi
	$(ensure_up)
	$(COMPOSE) exec -T $(SERVICE) node $(f)

test:
	$(ensure_up)
	$(COMPOSE) exec -T $(SERVICE) node --test "$(TEST_GLOB)"

shell:
	$(ensure_up)
	$(COMPOSE) exec $(SERVICE) $(or $(cmd),node)
