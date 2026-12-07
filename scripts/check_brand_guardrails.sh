#!/usr/bin/env bash
set -euo pipefail

# Enforce Unreleased Audio design-system guardrails across lib/ (excluding lib/core/theme/).
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

python3 - <<'PY'
import pathlib, re, sys

patterns = {
    'hardcoded Color(0x...)': re.compile(r'Color\s*\(\s*0x'),
    'Colors.* (other than Colors.transparent)': re.compile(r'\bColors\.(?!transparent\b)\w+'),
    'raw TextStyle(...)': re.compile(r'\bTextStyle\s*\('),
    'fontFamily override': re.compile(r'\bfontFamily\b'),
    'BoxShadow usage': re.compile(r'\bBoxShadow\s*\('),
    'legacy theme/widget symbol': re.compile(r'\b(?:AppColors|StatusColors|AppButton|AppOutlinedButton|app_theme\.dart)\b'),
}

gradient_pat = re.compile(r'\b(?:LinearGradient|RadialGradient|SweepGradient)\s*\(')
gradient_allowlist = {
    'lib/features/auth/splash_screen.dart',
    'lib/main.dart',
}

violations = []
for path in sorted(pathlib.Path('lib').rglob('*.dart')):
    rel = path.as_posix()
    if rel.startswith('lib/core/theme/'):
        continue
    for line_no, line in enumerate(path.read_text().splitlines(), 1):
        stripped = line.strip()
        if stripped.startswith('//') or stripped.startswith('///'):
            continue
        for label, pat in patterns.items():
            if pat.search(line):
                violations.append(f'{rel}:{line_no}: {label} -> {stripped}')
        if rel not in gradient_allowlist and gradient_pat.search(line):
            violations.append(f'{rel}:{line_no}: UI gradient outside splash/boot allowlist -> {stripped}')

if violations:
    print('Brand guardrail check FAILED:')
    for v in violations:
        print(f'  {v}')
    sys.exit(1)

print('Brand guardrail check passed (0 violations outside lib/core/theme/).')
PY
