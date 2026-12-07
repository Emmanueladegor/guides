#!/usr/bin/env python3
"""Check current work-log structure and new trailers; disclose immutable exceptions."""
import re
import subprocess
from pathlib import Path

REQUIRED = ('When', 'Area', 'Context', 'Options considered', 'Choice', 'Why', "Agent's role", 'Commits', 'Looking back')
LEGACY = {'bd2766c': 'starter import', 'ceba65a': 'blank-separated D1/D2 trailer blocks', '4ee5b87': 'blank-separated D1/D2 trailer blocks', '97e23b4': 'combined/prose D3 and D4', 'c09e8b9': 'combined D5 and D6', '005f527': 'prose D12', 'b9f65f8': 'missing D27 trailer'}

def document_errors(text):
    matches = list(re.finditer(r'^### D(\d+)\. .+$', text, re.M))
    errors = []
    if [int(m[1]) for m in matches] != list(range(1, len(matches) + 1)) or not matches:
        errors.append('Decision IDs must be unique, consecutive and ordered.')
    for i, match in enumerate(matches):
        block = text[match.end():matches[i + 1].start() if i + 1 < len(matches) else len(text)]
        for field in REQUIRED:
            if not re.search(r'^- \*\*' + re.escape(field) + r':\*\* \S', block, re.M):
                errors.append(f'D{match[1]} missing {field}')
    return errors

def trailer_errors(body, ids):
    lines = body.strip().splitlines()
    trailers = [line for line in lines if line.startswith('Decision:')]
    if not trailers:
        return ['Missing Decision trailer']
    if any(not re.fullmatch(r'Decision: D[1-9]\d*', line) for line in trailers):
        return ['Use one exact Decision: Dn per line']
    if any(line.split(': ')[1] not in ids for line in trailers):
        return ['Trailer references an unlogged decision']
    if lines[-len(trailers):] != trailers:
        return ['Decision trailers must be the final lines']
    return []

def main():
    root = Path(__file__).resolve().parents[1]
    text = (root / '.worklog/README.md').read_text()
    errors = document_errors(text)
    ids = set(re.findall(r'^### (D\d+)\.', text, re.M))
    history = subprocess.check_output(['git', 'log', '--format=%h%x1f%B%x1e'], cwd=root, text=True)
    for record in history.split('\x1e'):
        if '\x1f' not in record:
            continue
        commit, body = record.strip().split('\x1f', 1)
        if commit in LEGACY:
            print(f'Historical exception {commit}: {LEGACY[commit]}')
        else:
            errors.extend(f'{commit}: {error}' for error in trailer_errors(body, ids))
            original = subprocess.check_output(['git', 'show', commit + ':.worklog/README.md'], cwd=root, text=True)
            for decision in re.findall(r'^Decision: (D\d+)$', body, re.M):
                if not re.search(r'^#{2,3} ' + decision + r'(?!\d)', original, re.M):
                    errors.append(f'{commit}: {decision} was not logged by this implementing commit')
    for commit in set(re.findall(r'`([0-9a-f]{7})`', text)):
        if subprocess.run(['git', 'cat-file', '-e', commit + '^{commit}'], cwd=root, capture_output=True).returncode:
            errors.append(f'Unknown commit reference: {commit}')
    if errors:
        raise SystemExit('\n'.join(errors))
    print(f'PASS: {len(ids)} structured decisions and exact trailers outside disclosed historical exceptions.')
    print('This checks structure and links, not the truth or completeness of historical deliberation.')

if __name__ == '__main__':
    main()
