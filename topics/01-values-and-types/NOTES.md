# 01. Значения и типы

> Первые заметки родились из разбора тестового задания (валидация `text` в `handleTriage`). Тема ещё будет дополняться.

## Что это

### `undefined` и `null` — два вида «ничего»

| | `undefined` | `null` |
|---|---|---|
| Смысл | «значения ещё нет / его не задавали» | «значения нет, и это сказано явно» |
| Откуда берётся | несуществующее свойство, необъявленный аргумент, функция без `return` | только если кто-то написал `null` (в т. ч. в JSON) |
| `typeof` | `"undefined"` | `"object"` ← историческая ошибка языка |
| Аналог в Python | `dict.get("key")` → `None` | явный `None` |

Главное отличие от Python: обращение к несуществующему свойству **не бросает** ошибку (`KeyError`), а молча возвращает `undefined`.

```js
const body = { msg: "привет" };
body.text;            // undefined, никакой ошибки
```

### Destructuring (деструктуризация)

```js
const { text } = body;
// то же самое, что:
const text = body.text;
```

Буквально: «достань из объекта свойство `text` и положи в переменную с таким же именем».

Аналогии:
- Python: распаковка `a, b = pair`, но по **именам ключей**, а не по позициям.
- SQL: как `JOIN ... USING (text)` — связь по совпадающему имени.

Полезные приёмы:

```js
const { text: message } = body;   // переименование (как AS в SQL): свойство text → переменная message
const { text = "" } = body;       // значение по умолчанию, если text === undefined
const [first, second] = list;     // для массивов — по позициям, как в Python
```

## Как устроено внутри

`const { text } = body` — это чтение свойства `body.text`. Перед чтением движок приводит `body` к объекту. С примитивами это работает (`"abc"` временно оборачивается в `String`), а вот `null` и `undefined` к объекту не приводятся — свойств у них нет вообще.

Поэтому:

```js
const { text } = null;
// TypeError: Cannot destructure property 'text' of 'null'
```

Важно: значение по умолчанию (`{ text = "" }`) срабатывает только на `undefined`, **не** на `null`:

```js
const { text = "" } = { text: null };   // text === null, дефолт не сработал
```

### Дефолт в деструктуризации vs `??` vs `||`

```js
const { text = "x" } = body;               // только undefined
const t = body.text === undefined ? "x" : body.text;   // точный эквивалент строки выше
const t2 = body.text ?? "x";               // nullish coalescing: undefined и null
const t3 = body.text || "x";               // любое falsy: undefined, null, "", 0, false, NaN
```

| `body.text` | `{ text = "x" }` | `?? "x"` | `\|\| "x"` |
|---|---|---|---|
| `undefined` | `"x"` | `"x"` | `"x"` |
| `null` | `null` | `"x"` | `"x"` |
| `""` | `""` | `""` | `"x"` |
| `0` | `0` | `0` | `"x"` |

SQL-аналогия: `??` ≈ `COALESCE(text, 'x')`. `||` опаснее — «съедает» честные `0` и `""`.

### `undefined` и `null` в JSON

- В JSON **нет** `undefined`. Если ключа `text` в JSON просто нет — при чтении `body.text` получится `undefined`.
- `null` появляется только если его написали явно: `{"text": null}` — кто-то «проставил руками».
- Обратная сторона: `JSON.stringify({ a: undefined })` → `"{}"` (свойство пропадает), а `JSON.stringify([undefined])` → `"[null]"`.

### Spread и rest: три точки `...`

**Spread** (разворачивание) — «высыпать содержимое сюда»:

```js
const result = { topic: "delivery", draft: "Спасибо..." };
const answer = { status: "ready", ...result };
// { status: "ready", topic: "delivery", draft: "Спасибо..." }
```

| JS | Python | Что делает |
|---|---|---|
| `{ ...obj }` | `{**d}` | высыпать ключи объекта |
| `[...arr]` | `[*lst]` | высыпать элементы массива |
| `f(...arr)` | `f(*lst)` | передать элементы как отдельные аргументы |
| `function f(...args)` | `def f(*args)` | **собрать** аргументы в массив (rest) |

**Rest** (сбор) — те же точки, обратное направление:

```js
function log(level, ...messages) {}     // messages — массив всех остальных аргументов
const { status, ...rest } = answer;     // status отдельно, остальное — в объект rest
const [first, ...others] = [1, 2, 3];   // first = 1, others = [2, 3]
```

Правило: в вызове и справа от `=` точки **разворачивают** (spread); в объявлении функции и слева при деструктуризации — **собирают** (rest).

⚠️ Порядок решает: при spread поздний ключ перезаписывает ранний.

```js
const fromModel = { status: "hacked", topic: "other" };
({ status: "ready", ...fromModel }).status;   // "hacked"
({ ...fromModel, status: "ready" }).status;   // "ready"
```

Поэтому высыпать в ответ API непроверенный объект (например, ответ модели) опасно — он может подменить твои поля.

## Пример

Разбор тела запроса из тестового задания. Возможные варианты и что получится в `text`:

| Тело запроса | `JSON.parse(...)` | `const { text } = ...` |
|---|---|---|
| `{"text": "привет"` | бросает `SyntaxError` | — |
| `{"msg": "привет"}` | объект | `undefined` |
| `{"text": 42}` | объект | `42` (не строка) |
| `{"text": {}}` | объект | `{}` (не строка) |
| `{"text": "   "}` | объект | `"   "` (пусто после `trim()`) |
| `null` | `null` | бросает `TypeError` |

Вывод: проверять нужно и исключения при разборе, и тип/содержимое значения. Инструменты — `typeof` и `String.prototype.trim()`.

## Типичные ошибки

- Делать `{ status: "ready", ...untrusted }` — чужой объект может перезаписать `status`.

- Ждать `KeyError`, как в Python, — JS молча вернёт `undefined`.
- Деструктурировать то, что может быть `null` / `undefined`, без проверки → `TypeError`.
- Думать, что дефолт в деструктуризации защищает от `null`.
- Проверять `typeof x === "object"`, забыв, что `typeof null === "object"`, а массив тоже `"object"`.
- Считать строку из пробелов непустой — для пользовательского ввода почти всегда нужен `trim()`.
