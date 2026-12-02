#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Headless-загрузка ZIP парсера в Qdrant, без Streamlit UI."""

import sys
import types


class _State:
    def __init__(self):
        self._data = {}

    def __getattr__(self, name):
        try:
            return self._data[name]
        except KeyError as exc:
            raise AttributeError(name) from exc

    def __setattr__(self, name, value):
        if name == "_data":
            object.__setattr__(self, name, value)
        else:
            self._data[name] = value

    def __contains__(self, name):
        return name in self._data

    def get(self, name, default=None):
        return self._data.get(name, default)


class _Widget:
    def __init__(self, name="widget"):
        self._name = name

    def __enter__(self):
        return self

    def __exit__(self, exc_type, exc, tb):
        return False

    def __iter__(self):
        return iter(())

    def __getattr__(self, name):
        return _Widget(name)

    def __call__(self, *args, **kwargs):
        if self._name == "columns":
            spec = args[0] if args else 1
            count = len(spec) if isinstance(spec, (list, tuple)) else int(spec)
            return tuple(_Widget("col") for _ in range(count))
        if self._name in ("button", "checkbox", "toggle"):
            return False
        if self._name == "stop":
            raise SystemExit(0)
        if self._name in ("info", "success", "warning", "error", "write"):
            if args and isinstance(args[0], str):
                print(args[0], flush=True)
        return _Widget("noop")


class _Streamlit(types.ModuleType):
    def __init__(self):
        super().__init__("streamlit")
        self.session_state = _State()

    def __getattr__(self, name):
        return _Widget(name)


sys.modules["streamlit"] = _Streamlit()

from loader import process_uploaded_data  # noqa: E402


def main() -> int:
    if len(sys.argv) != 2:
        print("usage: python load_cli.py <parsed.zip>", file=sys.stderr)
        return 2
    zip_path = sys.argv[1]
    print(f"load {zip_path}", flush=True)
    process_uploaded_data(
        zip_path,
        force_restart=True,
        incremental_mode=False,
        embedding_batch_size=64,
        max_retries=3,
        base_timeout=180,
        upload_batch_size=100,
        scroll_batch_size=1000,
        max_workers=8,
        max_chunk_lines=500,
        overlap_lines=50,
        max_context_lines=50,
    )
    print("load finished", flush=True)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
