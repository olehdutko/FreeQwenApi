# FreeQwenApi — Headless Mode

## Що зроблено

Цей форк оригінального [FreeQwenApi](https://github.com/y13sint/FreeQwenApi) додає підтримку **headless-режиму** — роботу без браузера Puppeteer. Замість цього API-запити виконуються напряму через Node.js `fetch`.

---

## 🔧 Основні зміни

### 1. `src/browser/browser.js` — Mock Browser Context

Функція `createMockContext()` замінює реальний браузер на мінімальну заглушку:

- **`evaluate(fn, ...args)`** — аналізує текст функції через `fn.toString()`:
  - Якщо `localStorage` — повертає токен авторизації
  - Якщо `fetch` — виконує `fetch` напряму в Node.js контексті
  - Інакше — `null`

**Критичний фікс:** перевірка `"token"` у `fn.toString()` була вилучена, бо fetch-функції містять `data.token`, що хибно спрацьовувало і повертало рядок замість виконання запиту.

### 2. `src/api/routes.js` — Auto-створення chatId

Функція `resolveQwenChatId()` тепер створює новий Qwen-чат для **будь-якого** зовнішнього `chatId` (не тільки для `chat_*`), якщо його немає в маппингу.

---

## 🚀 Швидкий старт

### 1. Клонування та встановлення

```bash
git clone https://github.com/y13sint/FreeQwenApi.git
cd FreeQwenApi
npm install
```

### 2. Конфігурація токенів

Створи файл `session/tokens.json` з твоїми токенами авторизації Qwen:

```json
[
  {
    "id": "acc_1",
    "token": "YOUR_JWT_TOKEN_HERE", 
    "resetAt": null
  }
]
```

**Як отримати токен:**
1. Залогінься на [chat.qwen.ai](https://chat.qwen.ai)
2. Відкри DevTools → Application → Local Storage → `token`
3. Скопіюй значення

### 3. Запуск у headless-режимі

```bash
export CHROME_HEADLESS=true
export SKIP_ACCOUNT_MENU=true
export PORT=3264
export HOST=0.0.0.0
node index.js
```

Або через tmux:

```bash
tmux new-session -d -s freeqwen   'env CHROME_HEADLESS=true SKIP_ACCOUNT_MENU=true PORT=3264 HOST=0.0.0.0 node index.js'
```

---

## 📡 API Endpoints

### `POST /api/chat/completions` — Основний

OpenAI-совместимий endpoint.

**Приклад:**
```bash
curl -X POST http://localhost:3264/api/chat/completions   -H "Content-Type: application/json"   -d '{"model": "qwen3.5-plus", "messages": [{"role": "user", "content": "Привіт!"}]}'
```

**Відповідь:**
```json
{
  "id": "chatcmpl-...",
  "object": "chat.completion",
  "model": "qwen3.5-plus",
  "choices": [{
    "index": 0,
    "message": {
      "role": "assistant",
      "content": "Привіт! Чим можу допомогти?"
    },
    "finish_reason": "stop"
  }],
  "usage": {
    "input_tokens": 951,
    "output_tokens": 13,
    "total_tokens": 964
  },
  "chatId": "uuid-qwen-chat",
  "parentId": "uuid-response"
}
```

**З власним `chatId`:**
```bash
curl -X POST http://localhost:3264/api/chat/completions   -H "Content-Type: application/json"   -d '{"model": "qwen3.5-plus", "messages": [{"role": "user", "content": "Як справи?"}], "chatId": "my-session-123"}'
```

### `POST /api/chats` — Створення чату

```bash
curl -X POST http://localhost:3264/api/chats   -H "Content-Type: application/json"   -d '{"model": "qwen3.5-plus"}'
```

**Відповідь:**
```json
{"chatId": "uuid-qwen-chat", "success": true}
```

### `GET /api/health` — Статус

```bash
curl http://localhost:3264/api/health
```

### `GET /api/models` — Список моделей

---

## 📋 Environment Variables

| Змінна | Опис | За замовчуванням |
|--------|------|-----------------|
| `CHROME_HEADLESS` | Headless-режим (mock) | `false` |
| `SKIP_ACCOUNT_MENU` | Пропустити меню акаунта | `false` |
| `PORT` | Порт сервера | `3264` |
| `HOST` | Хост | `0.0.0.0` |
| `DEFAULT_MODEL` | Модель за замовчуванням | `qwen3.7-max` |
| `LOG_LEVEL` | Рівень логування | `info` |

---

## 🔁 Керування сервером

```bash
# Логи
tmux attach -t freeqwen        # Ctrl+B, D — вийти

# Перезапуск
tmux kill-session -t freeqwen
cd ~/FreeQwenApi && tmux new-session -d -s freeqwen   'env CHROME_HEADLESS=true SKIP_ACCOUNT_MENU=true PORT=3264 HOST=0.0.0.0 node index.js'

# Статус
curl http://localhost:3264/api/health
```

---

## 🐛 Відомі проблеми та рішення

### `TypeError: Cannot read properties of undefined (reading 'success')`

**Причина:** Помилкова перевірка `"token"` у `fn.toString()` перехоплювала fetch.

**Рішення:** Пофікшено у `browser.js` — перевірка звужена до `"localStorage"`.

### `Bad_Request: Internal error...`

**Причина:** Зовнішні `chatId` не мапились на Qwen-чати.

**Рішення:** Пофікшено у `routes.js` — автостворення чату для будь-якого ID.

### `401 Unauthorized`

**Рішення:** Онови токени у `session/tokens.json`. Round-robin працює автоматично.

---

## ⚖️ Ліцензія

MIT / Оригінальний проєкт: [y13sint/FreeQwenApi](https://github.com/y13sint/FreeQwenApi)
