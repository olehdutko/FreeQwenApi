# FreeQwenApi

> **Локальний OpenAI-compatible проксі до Qwen Chat** від ГРАЦ ЕМУ — [t.me/forgetmeai](https://t.me/forgetmeai).
> Текст, моделі Qwen 3.7, файли, Open WebUI, Hermes/LiteLLM, а тепер ще генерація зображень та відео через Qwen Chat.

![API](https://img.shields.io/badge/API-OpenAI--compatible-green)
![Qwen](https://img.shields.io/badge/Qwen-Chat-purple)

---

## Що це таке

FreeQwenApi перетворює веб-аккаунт Qwen Chat на локальний API endpoint:

```text
http://localhost:3264/api
```

Це **не локальна модель на вашій відеокарті** і **не офіційний API Alibaba/Qwen**. Це практичний browser-based проксі: ви авторизуєтесь в Qwen Chat, проєкт зберігає сесію і дає локальний OpenAI-compatible API для ваших інструментів.

---

## Можливості форку

- **Chat Completions API**: `POST /api/chat/completions`, сумісний з OpenAI SDK, Open WebUI, LiteLLM та агентами.
- **Актуальні моделі Qwen Chat**: `qwen3.7-max`, `qwen3.7-plus`, `qwen3.6-plus` та інші моделі з файлу `src/AvailableModels.txt`.
- **Генерація зображень через Qwen Chat**: `POST /api/images/generations` без `DASHSCOPE_API_KEY`.
- **Генерація відео через Qwen Chat**: `POST /api/videos/generations` + опитування задач через `GET /api/tasks/status/:taskId`.
- **Мультиаккаунти**: додавання, перелогін, видалення, статуси `OK` / `WAIT` / `INVALID`, автоматична round-robin ротація при лімітах.
- **Завантаження файлів**: upload endpoint для файлів і вкладень Qwen.
- **Open WebUI**: можна підключити як OpenAI-compatible backend.
- **Hermes Agent / LiteLLM / Claude Code**: готові приклади конфігів для локальних AI-агентів.
- **Health/smoke tooling**: `/api/health`, `/api/status`, `/api/models`, `npm run smoke`, `npm run models:sync`.
- **ForgetMeAI branding**: водяний знак `t.me/forgetmeai` у README, CLI та health/media metadata.
- **Headless-режим**: робота без браузера через готові токени з `session/tokens.json`.

---

## Швидкий старт

```bash
git clone https://github.com/olehdutko/FreeQwenApi
cd FreeQwenApi
npm install
npm run auth
npm run models:sync
SKIP_ACCOUNT_MENU=true npm start
```

В іншому терміналі:

```bash
npm run smoke
```

Якщо все добре, API доступний:

```text
http://localhost:3264/api
```

---

## Авторизація Qwen Chat

Додати акаунт:

```bash
npm run auth
```

Або конкретну дію:

```bash
npm run auth -- --add
npm run auth -- --list
npm run auth -- --relogin
npm run auth -- --remove
```

При додаванні відкриється Chromium. Увійдіть в Qwen Chat, потім поверніться в термінал — токен збережеться в `session/`.

**Не коммітьте і не публікуйте секрети:**

- `session/`
- `session/tokens.json`
- `session/accounts/**/token.txt`
- `.env`
- `Authorization.txt`
- cookies / browser profile / реальні токени

---

## Основні endpoints

### Health

```bash
curl http://localhost:3264/api/health
```

Відповідь містить кількість моделей, акаунтів та водяний знак:

```json
{
  "ok": true,
  "service": "FreeQwenApi",
  "watermark": "t.me/forgetmeai",
  "baseUrl": "/api",
  "models": 28
}
```

### Chat Completions

```bash
curl -X POST http://localhost:3264/api/chat/completions \
  -H "Content-Type: application/json" \
  -d '{
    "model": "qwen3.5-plus",
    "messages": [{"role": "user", "content": "Привіт!"}]
  }'
```

### Створення чату

```bash
curl -X POST http://localhost:3264/api/chats \
  -H "Content-Type: application/json" \
  -d '{"model": "qwen3.5-plus"}'
```

Відповідь:
```json
{"chatId": "uuid-qwen-chat", "success": true}
```

### Завантаження файлів

```bash
curl -X POST http://localhost:3264/api/files/upload \
  -F "file=@/path/to/file.txt"
```

### Генерація зображень

```bash
curl -X POST http://localhost:3264/api/images/generations \
  -H "Content-Type: application/json" \
  -d '{
    "model": "qwen3.7-max",
    "prompt": "Котик у космосі",
    "size": "1024x1024"
  }'
```

### Генерація відео

```bash
curl -X POST http://localhost:3264/api/videos/generations \
  -H "Content-Type: application/json" \
  -d '{
    "model": "qwen3.7-max",
    "prompt": "Повільний політ через хмари"
  }'
```

Опитування статусу:

```bash
curl http://localhost:3264/api/tasks/status/<taskId>
```

### Мультиаккаунти

```bash
npm run auth -- --list
npm run auth -- --status
npm run auth -- --remove
```

---

## Headless-режим (робота без браузера)

Якщо не потрібен GUI — запускайте з готовими токенами:

```bash
export CHROME_HEADLESS=true
export SKIP_ACCOUNT_MENU=true
node index.js
```

**Критичні фікси headless-режиму:**

1. **Mock Browser Context** (`src/browser/browser.js`): `createMockContext()` замінює Puppeteer на мінімальну заглушку. Функція `evaluate()` аналізує `fn.toString()` і для `fetch` виконує запит напряму в Node.js. Перевірка `"token"` була вилучена, бо fetch-функції Qwen містять `data.token`, що хибно спрацьовувало і повертало рядок замість виконання запиту.

2. **Auto-створення chatId** (`src/api/routes.js`): `resolveQwenChatId()` тепер створює новий Qwen-чат для будь-якого зовнішнього `chatId`, якщо його немає в маппингу. Раніше це працювало тільки для `chat_*` IDs, що призводило до `Bad_Request: chat is not exist`.

Детальна документація — у файлі `README-HEADLESS.md`:
- налаштування токенів через `session/tokens.json`
- опис усіх API endpoints з прикладами
- керування сервером через tmux
- відомі помилки та рішення

---

## Обробка помилок

- **401 / Token expired**: `npm run auth -- --relogin`
- **429 / RateLimited**: round-robin автоматично перемикається на наступний акаунт. Якщо всі wait — дочекайтесь (зазвичай 24 години).
- **Помилка збереження браузерної сесії**: `rm -rf session/ && npm run auth`
- **Токен не зчитався**: видаліть `session/tokens.json`, зробіть `npm run auth` заново.
- **Мультиаккаунт не працює**: спочатку `npm run auth -- --add` для кожного акаунта, потім `--status`.

---

## Конфігурація для інструментів

### Open WebUI

- API Key: будь-який ключ з `Authorization.txt` (пустий файл — без auth)
- URL: `http://localhost:3264/api`

### LiteLLM (config.yaml)

```yaml
model_list:
  - model_name: qwen3.7-max
    litellm_params:
      model: openai/qwen3.7-max
      api_base: http://localhost:3264/api
      api_key: <ключ>
```

### Claude Code

```bash
cd /your/codebase
claude
# Потім /config та вкажіть API endpoint
```

---

## Структура проєкту

```
FreeQwenApi/
├── index.js                    # Точка входу
├── src/
│   ├── api/
│   │   ├── routes.js            # REST API endpoints
│   │   ├── chat.js              # Логіка повідомлень
│   │   └── tokenManager.js      # Round-robin акаунтів
│   ├── browser/
│   │   ├── browser.js           # Browser / Mock контекст
│   │   ├── auth.js              # Авторизація
│   │   └── session.js           # Збереження сесій
│   ├── config.js                # Конфігурація
│   ├── logger/                  # Winston logger
│   └── AvailableModels.txt      # Список моделей
├── session/                     # Токени та історія сесій
├── logs/                        # Логи
├── uploads/                     # Завантажені файли
├── README.md                    # Цей файл (українською)
└── README-HEADLESS.md           # Документація для headless-режиму
```

---

## Ліцензія та автори

- **Оригінальний проєкт**: [ForgetMeAI/FreeQwenApi](https://github.com/ForgetMeAI/FreeQwenApi) / [y13sint/FreeQwenApi](https://github.com/y13sint/FreeQwenApi)
- **Форк (headless mode, документація ua)**: [olehdutko/FreeQwenApi](https://github.com/olehdutko/FreeQwenApi)
- **Брендінг**: ForgetMeAI — [t.me/forgetmeai](https://t.me/forgetmeai)
- **Ліцензія**: MIT

Всі права на торгові марки Qwen та сервіси належать Alibaba Cloud. Цей проєкт є незалежним проксі і не належить до Alibaba або Qwen.
