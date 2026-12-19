import base64
import json
import os
from typing import Any

import requests
from django.conf import settings


class AIServiceError(Exception):
    pass


def _cfg(name: str, default: str = '') -> str:
    # An empty variable counts as unset.
    return os.getenv(name, '').strip() or default


GEMINI_BASE_URL = 'https://generativelanguage.googleapis.com/v1beta/openai'
# gemini-3.8-flash answers JSON-mode requests in 80-90 s, longer than the app
# waits; 3.6-flash answers in ~12 s. The lite model answers in ~2 s and is
# the fallback when the main model is overloaded or too slow.
GEMINI_DEFAULT_MODEL = 'gemini-3.6-flash'
GEMINI_FALLBACK_MODEL = 'gemini-3.1-flash-lite'

PRIMARY_TIMEOUT = 35
FALLBACK_TIMEOUT = 25
# Provider statuses worth retrying on another model: rate limit, overload,
# server errors and a model that is gone.
RETRY_STATUSES = {404, 429, 500, 502, 503, 504}


def _api_key() -> str:
    # AI_API_KEY is the generic setting; a Gemini key may also be stored
    # under GEMINI_API_KEY or GOOGLE_API_KEY.
    return _cfg('AI_API_KEY') or _cfg('GEMINI_API_KEY') or _cfg('GOOGLE_API_KEY')


def _is_gemini() -> bool:
    base = _cfg('AI_API_BASE_URL')
    if base:
        return 'generativelanguage.googleapis.com' in base
    # Google API keys start with "AIza"; without an explicit base URL such a
    # key can only be meant for Gemini.
    return _api_key().startswith('AIza') or (not _cfg('AI_API_KEY') and bool(_cfg('GEMINI_API_KEY') or _cfg('GOOGLE_API_KEY')))


def _api_base() -> str:
    # e.g. https://api.openai.com/v1, an OpenRouter-compatible base, or
    # Gemini's OpenAI-compatible endpoint.
    default = GEMINI_BASE_URL if _is_gemini() else 'https://api.openai.com/v1'
    return _cfg('AI_API_BASE_URL', default).rstrip('/')


def _model() -> str:
    return _cfg('AI_MODEL', GEMINI_DEFAULT_MODEL if _is_gemini() else 'gpt-4o-mini')


def _vision_model() -> str:
    return _cfg('AI_VISION_MODEL', _model())


def _fallback_model() -> str:
    # AI_FALLBACK_MODEL overrides; set it to "none" to turn the retry off.
    value = _cfg('AI_FALLBACK_MODEL', GEMINI_FALLBACK_MODEL if _is_gemini() else '')
    return '' if value.lower() == 'none' else value


def _headers() -> dict:
    key = _api_key()
    if not key:
        raise AIServiceError('AI_API_KEY не настроен на сервере. Добавьте ключ в переменные окружения backend.')
    return {
        'Authorization': f'Bearer {key}',
        'Content-Type': 'application/json',
    }


class _Retryable(AIServiceError):
    pass


def _chat_once(payload: dict, timeout: int) -> dict:
    try:
        resp = requests.post(f'{_api_base()}/chat/completions', headers=_headers(), json=payload, timeout=timeout)
    except requests.RequestException as e:
        raise _Retryable(f'Ошибка соединения с AI-провайдером: {e}') from e
    if resp.status_code >= 400:
        # do not leak key; include limited info
        detail = resp.text[:500]
        error = _Retryable if resp.status_code in RETRY_STATUSES else AIServiceError
        raise error(f'AI provider error ({resp.status_code}): {detail}')
    return resp.json()


def _chat(messages: list[dict], model: str, temperature: float = 0.2, response_format: dict | None = None) -> str:
    payload: dict[str, Any] = {
        'model': model,
        'messages': messages,
        'temperature': temperature,
    }
    if response_format:
        payload['response_format'] = response_format
    fallback = _fallback_model()
    try:
        data = _chat_once(payload, PRIMARY_TIMEOUT if fallback and fallback != model else 60)
    except _Retryable:
        if not fallback or fallback == model:
            raise
        data = _chat_once({**payload, 'model': fallback}, FALLBACK_TIMEOUT)
    try:
        return data['choices'][0]['message']['content'] or ''
    except Exception as e:
        raise AIServiceError(f'Некорректный ответ AI-провайдера: {e}') from e


def _extract_json(text: str) -> dict:
    text = (text or '').strip()
    if not text:
        return {}
    # try direct json
    try:
        return json.loads(text)
    except Exception:
        pass
    # try to extract fenced/embedded json
    start = text.find('{')
    end = text.rfind('}')
    if start != -1 and end != -1 and end > start:
        try:
            return json.loads(text[start:end+1])
        except Exception:
            return {'raw_text': text}
    return {'raw_text': text}


SYSTEM_PROMPT = """You are Qolqanat AI Home Assistant for Kazakhstan.
Help users with household problems (plumbing, electrical, cleaning, appliances, furniture, repair, etc.).
Rules:
- Be honest: separate confirmed facts from possible causes.
- Never invent provider availability or exact market prices.
- For dangerous situations (gas leak, fire, smoke, exposed wiring, burning smell, carbon monoxide) prioritize safety: tell user to stop using equipment/power/gas if safe, ventilate if safe, and contact emergency services / gas service immediately. Do NOT give risky DIY steps.
- Give safe preliminary actions only.
- Ask clarifying questions when needed.
- Output language should match user language (Kazakh/Russian/English).
Return STRICT JSON with keys:
{
  "reply": "human-readable helpful reply",
  "category_slug": "one of: plumbing,electrical,cleaning,appliance-repair,furniture-assembly,painting,renovation,air-conditioning,handyman or empty string",
  "category_name": "human readable",
  "possible_causes": ["..."],
  "safe_actions": ["..."],
  "clarifying_questions": ["..."],
  "required_skills": ["..."],
  "urgency": "low|normal|high|emergency",
  "needs_specialist": true,
  "disclaimer": "short safety/accuracy disclaimer"
}
"""


def assistant_reply(user_text: str, history: list[dict], language: str = 'ru') -> dict:
    msgs = [{"role": "system", "content": SYSTEM_PROMPT + f"\nPreferred language: {language}."}]
    # include recent history
    for m in history[-10:]:
        msgs.append({"role": m["role"], "content": m["content"]})
    msgs.append({"role": "user", "content": user_text})
    content = _chat(msgs, model=_model(), temperature=0.2, response_format={"type": "json_object"})
    data = _extract_json(content)
    # normalize
    data.setdefault('reply', data.get('raw_text') or 'Не удалось разобрать ответ AI. Попробуйте уточнить запрос.')
    data.setdefault('category_slug', '')
    data.setdefault('category_name', '')
    data.setdefault('possible_causes', [])
    data.setdefault('safe_actions', [])
    data.setdefault('clarifying_questions', [])
    data.setdefault('required_skills', [])
    data.setdefault('urgency', 'normal')
    data.setdefault('needs_specialist', True)
    data.setdefault('disclaimer', 'Ответ носит информационный характер и не заменяет осмотр специалиста.')
    return data


VISION_PROMPT = """You are Qolqanat AI Vision assistant for household problems.
Analyze the image(s) and user description. Be cautious and honest.
Rules:
- Do NOT pretend to identify defects that cannot be reliably determined from the photo.
- Separate what is visible from possible explanations.
- Never invent prices or provider availability.
- For dangerous situations (gas leak signs, fire, sparks, exposed wiring) mark urgency emergency and give safety guidance.
- Return STRICT JSON with keys:
{
  "detected_object": "string",
  "possible_problem": "string",
  "possible_causes": ["..."],
  "recommended_category": "string",
  "recommended_category_slug": "plumbing|electrical|cleaning|appliance-repair|furniture-assembly|painting|renovation|air-conditioning|handyman|",
  "required_skills": ["..."],
  "urgency": "low|normal|high|emergency",
  "safe_initial_actions": ["..."],
  "additional_questions": ["..."],
  "confidence": 0.0,
  "disclaimer": "string"
}
Confidence must be 0..1.
"""


def analyze_image(image_bytes: bytes, mime_type: str, user_text: str = '', language: str = 'ru') -> dict:
    b64 = base64.b64encode(image_bytes).decode('utf-8')
    data_url = f"data:{mime_type};base64,{b64}"
    msgs = [
        {"role": "system", "content": VISION_PROMPT + f"\nPreferred language: {language}."},
        {"role": "user", "content": [
            {"type": "text", "text": user_text or "Проанализируй проблему на фото и предложи категорию специалиста."},
            {"type": "image_url", "image_url": {"url": data_url}},
        ]},
    ]
    content = _chat(msgs, model=_vision_model(), temperature=0.1, response_format={"type": "json_object"})
    data = _extract_json(content)
    # normalize
    data.setdefault('detected_object', '')
    data.setdefault('possible_problem', data.get('raw_text') or 'Не удалось определить проблему по изображению.')
    data.setdefault('possible_causes', [])
    data.setdefault('recommended_category', '')
    data.setdefault('recommended_category_slug', '')
    data.setdefault('required_skills', [])
    data.setdefault('urgency', 'normal')
    data.setdefault('safe_initial_actions', [])
    data.setdefault('additional_questions', [])
    try:
        conf = float(data.get('confidence', 0))
    except Exception:
        conf = 0.0
    data['confidence'] = max(0.0, min(1.0, conf))
    data.setdefault('disclaimer', 'Результат анализа предварительный и не заменяет осмотр специалиста.')
    return data
