# JsTraining

Учебный репозиторий: разбираем **чистый JavaScript** и смотрим, как он работает под капотом. Никаких фреймворков, пока сам не попросишь.

Бэкграунд уже есть: Python, SQL и C#. Поэтому мы не учим «что такое переменная», а копаем туда, где JS ведёт себя иначе: приведение типов, `scope` и `closures`, капризный `this`, прототипы вместо привычных классов, однопоточный `event loop`.

Как мы учимся — в [RULES.md](RULES.md).

## Как устроен репозиторий

```
JsTraining/
├── README.md            ← ты здесь: карта курса и как запускать
├── RULES.md             ← правила менторства
├── docker-compose.yml   ← контейнер node (node:22-alpine), репо смонтировано в /app
├── Makefile             ← короткие команды: make run / test / shell / up / down
├── package.json         ← "type": "module" (ESM), без зависимостей
├── topics/              ← по папке на тему
│   └── 01-values-and-types/
│       ├── NOTES.md     ← конспект: что это / как устроено внутри / пример / типичные ошибки
│       ├── tasks/       ← условия задач
│       ├── solutions/   ← решения Влада
│       ├── tests/       ← проверки к задачам (node:test)
│       └── REVIEW.md    ← замечания ментора по решениям
├── playground/          ← черновики и эксперименты, без правил
└── insights/            ← выжимки «хорошего JS» для субагентов по разработке
```

## Как запускать

Всё крутится в Docker, ставить Node.js на компьютер не нужно. Нужен только Docker с плагином Compose.

```bash
make up                                  # поднять контейнер node в фоне
make run f=playground/hello.js           # запустить файл
make test t=01                           # прогнать тесты темы 01
make test                                # прогнать тесты всех тем
make shell                               # Node.js REPL внутри контейнера
make shell cmd=sh                        # обычный shell внутри контейнера
make down                                # остановить и удалить контейнер
```

Тесты пишем на встроенных `node:test` и `node:assert`, без внешних библиотек. Модули — `ESM` (`"type": "module"` в `package.json`).

Проверить, что всё работает:

```bash
make run f=playground/hello.js   # должен поздороваться
make test t=01                   # smoke-тест темы 01 должен пройти
```

## Карта курса

Статусы: ⬜ не начата · 🟨 в процессе · ✅ пройдена

| # | Тема | О чём | Статус |
|---|------|-------|--------|
| 01 | [Значения и типы](topics/01-values-and-types/) | примитивы и объекты, приведение типов, `==` против `===`, `typeof` | 🟨 |
| 02 | [Scope и closures](topics/02-scope-and-closures/) | лексическое окружение, `var` / `let` / `const`, замыкания | ⬜ |
| 03 | [this, call, apply, bind](topics/03-this-and-call-apply-bind/) | откуда берётся `this`, стрелочные функции | 🟨 |
| 04 | [Прототипы и классы](topics/04-prototypes-and-classes/) | цепочка прототипов, что `class` делает под капотом | ⬜ |
| 05 | [Event loop](topics/05-event-loop/) | call stack, очереди microtasks и macrotasks, почему JS однопоточный | 🟨 |
| 06 | [Promises и async/await](topics/06-promises-and-async-await/) | состояния промиса, цепочки, обработка ошибок | 🟨 |
| 07 | [Модули](topics/07-modules/) | `ESM` против `CommonJS`, `import` / `export`, живые биндинги | 🟨 |
| 08 | [Память и garbage collection](topics/08-memory-and-garbage-collection/) | stack и heap, достижимость, утечки памяти | ⬜ |
| 09 | [DOM и события браузера](topics/09-dom-and-browser-events/) | дерево DOM, всплытие и перехват, делегирование | ⬜ |
