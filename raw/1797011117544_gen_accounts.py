#!/usr/bin/env python3
"""Launcher and proxy for compiled gen_accounts module."""
import os
import sys
os.environ.setdefault('PROTOCOL_BUFFERS_PYTHON_IMPLEMENTATION', 'python')
import midx_gen_accounts as _mod
from midx_gen_accounts import *

def __getattr__(name):
    return getattr(_mod, name)

if __name__ == '__main__':
    try:
        from midx_guard import verify, ensure_requirements
        verify()
        ensure_requirements()
        if hasattr(_mod, 'main'):
            raise SystemExit(_mod.main())
    except KeyboardInterrupt:
        print('\n  Stopped.')
        raise SystemExit(130)
    except Exception as exc:
        print('  Generator error: ' + str(exc), file=sys.stderr)
        raise SystemExit(1)
