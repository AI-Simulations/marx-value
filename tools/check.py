"""Check the whole project: no unproved statement, a clean build, and the axioms of every theorem.
Run from the project folder: python tools/check.py. Needs lake (elan) on PATH."""
import pathlib, re, shutil, subprocess, sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
ALLOWED_AXIOMS = {'propext', 'Quot.sound', 'Classical.choice'}
EXPECTED_COUNT = 19


def strip_comments(text):
    text = re.sub(r'(?s)/-.*?-/', '', text)
    return re.sub(r'--.*', '', text)


def forbidden(text):
    pattern = r'\b(?:sorry|native_decide|axiom|unsafe|implemented_by|opaque|skipKernelTC|ofReduceBool)\b|\+native'
    return sorted(set(re.findall(pattern, strip_comments(text))))


def theorem_names(text):
    spaces, names = [], []
    for line in strip_comments(text).splitlines():
        m = re.match(r'\s*namespace\s+(\S+)', line)
        if m:
            spaces.append(m.group(1))
            continue
        m = re.match(r'\s*end\s+(\S+)', line)
        if m and spaces and spaces[-1] == m.group(1):
            spaces.pop()
            continue
        m = re.match(r'\s*(?:theorem|lemma)\s+(\S+)', line)
        if m:
            names.append('.'.join(spaces + [m.group(1)]))
    return names


def lean_files():
    return sorted((ROOT / 'MarxValue').rglob('*.lean')) + [ROOT / 'MarxValue.lean']


def axioms_used(output):
    names = set()
    for block in re.findall(r'depends on axioms: \[([^\]]*)\]', output):
        names.update(n.strip() for n in block.split(',') if n.strip())
    return names


def run(cmd, **kw):
    return subprocess.run(cmd, cwd=ROOT, capture_output=True, text=True, encoding='utf-8', errors='replace', **kw)


def main():
    bad = {str(p.relative_to(ROOT)): forbidden(p.read_text(encoding='utf-8')) for p in lean_files()}
    bad = {k: v for k, v in bad.items() if v}
    if bad:
        print('unproved or unchecked statements:', bad)
        return 1
    if not shutil.which('lake'):
        print('lake not found: install elan to build the proofs')
        return 1
    build = run(['lake', 'build'], timeout=900)
    if build.returncode:
        print(build.stdout[-4000:], build.stderr[-2000:])
        return 1
    names = [n for p in lean_files() for n in theorem_names(p.read_text(encoding='utf-8'))]
    if len(names) != EXPECTED_COUNT:
        print(f'theorem count: {len(names)} found, {EXPECTED_COUNT} expected: {names}')
        return 1
    listing = ROOT / 'tools' / 'out' / 'AllAxioms.lean'
    listing.parent.mkdir(exist_ok=True)
    listing.write_text('import MarxValue\n' + ''.join(f'#print axioms {n}\n' for n in names), encoding='utf-8')
    out = run(['lake', 'env', 'lean', 'tools/out/AllAxioms.lean'], timeout=600)
    text = out.stdout + out.stderr
    extra = axioms_used(text) - ALLOWED_AXIOMS
    answered = len(re.findall(r'depends on axioms|does not depend on any axioms', text))
    if out.returncode or extra or answered != len(names):
        print(f'axioms: {answered} of {len(names)} theorems answered, outside the standard three: {sorted(extra)}', text[-3000:])
        return 1
    print(f"{len(lean_files())} Lean files, build clean, {len(names)} theorems on standard axioms")
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
