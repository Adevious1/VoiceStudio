"""Fork safeguards: MOSS engines (trust_remote_code) stay blocked unless the
user sets OMNIVOICE_ALLOW_REMOTE_CODE=1."""
import io

import pytest

from services import sidecar_install


@pytest.mark.parametrize("engine_id", sorted(sidecar_install.REMOTE_CODE_ENGINES))
def test_remote_code_engines_cannot_be_installed_by_default(monkeypatch, engine_id):
    monkeypatch.delenv("OMNIVOICE_ALLOW_REMOTE_CODE", raising=False)
    spec = sidecar_install.get_spec(engine_id)
    assert spec is not None
    ok, why = sidecar_install.host_support(spec)
    assert not ok
    assert "OMNIVOICE_ALLOW_REMOTE_CODE" in why
    assert engine_id not in sidecar_install.installable_engine_ids()


@pytest.mark.parametrize("value", ["", "0", "false", "no"])
def test_remote_code_not_allowed_for_falsy_values(monkeypatch, value):
    monkeypatch.setenv("OMNIVOICE_ALLOW_REMOTE_CODE", value)
    assert not sidecar_install.remote_code_allowed()


def test_opt_in_restores_normal_host_check(monkeypatch):
    monkeypatch.setenv("OMNIVOICE_ALLOW_REMOTE_CODE", "1")
    spec = sidecar_install.get_spec("moss-tts-v15")
    ok, why = sidecar_install.host_support(spec)
    assert "OMNIVOICE_ALLOW_REMOTE_CODE" not in why


def test_moss_v15_subprocess_loader_refuses_by_default(monkeypatch):
    monkeypatch.delenv("OMNIVOICE_ALLOW_REMOTE_CODE", raising=False)
    from engines.moss_tts_v15 import main as v15

    monkeypatch.setattr(v15, "_state", None)
    with pytest.raises(RuntimeError, match="OMNIVOICE_ALLOW_REMOTE_CODE"):
        v15._load_model(io.StringIO())


def test_moss_nano_subprocess_loader_refuses_by_default(monkeypatch):
    monkeypatch.delenv("OMNIVOICE_ALLOW_REMOTE_CODE", raising=False)
    from engines.moss_tts_nano_subprocess import main as nano

    monkeypatch.setattr(nano, "_SERVICE", None)
    with pytest.raises(RuntimeError, match="OMNIVOICE_ALLOW_REMOTE_CODE"):
        nano._load_service(io.StringIO())


def test_moss_nano_in_process_loader_refuses_by_default(monkeypatch):
    monkeypatch.delenv("OMNIVOICE_ALLOW_REMOTE_CODE", raising=False)
    from services.tts_backend import MossTTSNanoBackend

    backend = MossTTSNanoBackend.__new__(MossTTSNanoBackend)
    backend._model = None
    with pytest.raises(RuntimeError, match="OMNIVOICE_ALLOW_REMOTE_CODE"):
        backend._ensure_loaded()
