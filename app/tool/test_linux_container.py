#!/usr/bin/env python3
"""Build/test Linux x86_64 from a small source-only Docker context.

Run from any directory: python3 app/tool/test_linux_container.py
Requires Docker Desktop/Engine. Results and the GUI bundle go into bin/linux-container-test.
"""
from pathlib import Path
import shutil
import subprocess
import tempfile

repo = Path(__file__).resolve().parents[2]
output = repo / 'bin/linux-container-test'
output.mkdir(parents=True, exist_ok=True)
with tempfile.TemporaryDirectory(prefix='linkpad-linux-context-') as temporary:
    context = Path(temporary)
    for directory in ('server/internal', 'docs/protocol/testdata', 'app/lib', 'app/test', 'app/assets', 'app/linux', 'app/third_party'):
        shutil.copytree(repo / directory, context / directory,
                        ignore=shutil.ignore_patterns('ephemeral', 'build', '.dart_tool', '.git'))
    for filename in ('server/go.mod', 'server/go.sum', 'server/main.go', 'server/desktop.go',
                     'server/pairing_test.go', 'server/desktop_test.go', 'app/.metadata', 'app/pubspec.yaml',
                     'app/pubspec.lock', 'app/analysis_options.yaml'):
        shutil.copy2(repo / filename, context / filename)
    (context / 'app/tool').mkdir()
    for filename in ('linux-container.Dockerfile', 'linux-container-test.sh', 'linux-container-smoke.py'):
        shutil.copy2(repo / 'app/tool' / filename, context / 'app/tool' / filename)
    subprocess.run(['docker', 'build', '--platform', 'linux/amd64', '-f',
                    'app/tool/linux-container.Dockerfile', '-t', 'linkpad-linux-test', '.'],
                   cwd=context, check=True)
subprocess.run(['docker', 'run', '--rm', '--platform', 'linux/amd64',
                '--mount', f'type=bind,source={output},target=/results',
                'linkpad-linux-test'], check=True)
print(f'Linux x86_64 bundle and test logs: {output}')
