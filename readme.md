Задача реалізована як MVP без використання k3s та Ranche.

Загальна схема:
===============
```mermaid
flowchart TD
    U[Користувач] --> N[Nginx<br/>HTTPS / Reverse Proxy]
    N --> W[Open WebUI<br/>Інтерфейс]
    N --> L[LiteLLM<br/>API Gateway]
    W --> L[LiteLLM<br/>API Gateway]
    L --> O[Ollama<br/>LLM Inference]
    O --> M[LLM Models]
    P[(PostgreSQL)] <--> L
```

Ollama забезпечує інференс. (*В схемі присутній vLLM як рекомендований для локальних моделей. VM з підтримкою GPU дорога, тому vLLM не налаштований.*)

Централізований доступ до локальних моделей забезпечується використанням Open WebUI як веб інтерфейсу та LiteLLM як API шлюзу.
Змінюючи конфігурацію LiteLLM можна прозоро для користувачів змінювати моделі. LiteLLM забезпечує контроль досту та споживання ресурсів.

В демо стенді для користувачів WebUI доступна модель llama3.2:1b. Через API до LiteLLM доступна модель qwen2.5:1.5b

Open WebUI:
https://webui.saippuakivikauppias.com/
![alt text](img/image.png)


API LiteLLM
https://api.saippuakivikauppias.com

Перевірка:
curl -s https://api.saippuakivikauppias.com/v1/chat/completions \
  -H "Authorization: Bearer ******" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "api-model",
    "messages": [
      {"role": "user", "content": "What is 2 + 2? Answer with one number only."}
    ]
  }' | jq

![alt text](img/image1.png)

