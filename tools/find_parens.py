from pathlib import Path
p = Path('lib/models/screens/user/user_home_screen.dart')
text = p.read_text(encoding='utf-8', errors='replace')
lines = text.splitlines()
parens = 0
for i, line in enumerate(lines, start=1):
    parens += line.count('(') - line.count(')')
    if parens != 0:
        print(f"{i}: parens={parens} | {line}")
        break
print('final parens diff=', parens)
