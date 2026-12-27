"""MODEL_QOS=local routes every feature to the local OpenAI-compatible server."""

import os
import subprocess
import sys

import pytest


def _run(code: str, env: dict) -> str:
    full_env = {**os.environ, **env, 'PYTHONPATH': 'backend'}
    result = subprocess.run(
        [sys.executable, '-c', code], capture_output=True, text=True, env=full_env, check=True
    )
    return result.stdout.strip()


def test_local_profile_routes_summary_and_chat_to_local_model():
    out = _run(
        "from utils.llm.model_config import get_model_config, get_active_profile_name; "
        "print(get_active_profile_name(), get_model_config('daily_summary'), get_model_config('chat_responses'))",
        {'MODEL_QOS': 'local', 'LOCAL_LLM_MODEL': 'test-local:1b'},
    )
    assert out == "local ('test-local:1b', 'local') ('test-local:1b', 'local')"


def test_local_profile_keeps_web_search_on_perplexity():
    out = _run(
        "from utils.llm.model_config import get_model_config; print(get_model_config('web_search'))",
        {'MODEL_QOS': 'local'},
    )
    assert out == "('sonar-pro', 'perplexity')"


def test_local_provider_uses_env_base_url_and_default_key():
    out = _run(
        "from utils.llm.providers import get_or_create_openai_compatible_llm; "
        "llm = get_or_create_openai_compatible_llm('local', 'test-local:1b'); "
        "print(llm.openai_api_base, llm.openai_api_key.get_secret_value())",
        {'LOCAL_LLM_BASE_URL': 'http://100.64.0.9:11434/v1', 'LOCAL_LLM_API_KEY': ''},
    )
    assert out == 'http://100.64.0.9:11434/v1 local'