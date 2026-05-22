from pathlib import Path
p = Path('lib/models/screens/user/user_home_screen.dart')
text = p.read_text(encoding='utf-8', errors='replace')
lines = text.splitlines()
# compute suffix sums of '(' - ')'
n = len(lines)
suffix = [0]*(n+1)
for i in range(n-1, -1, -1):
    suffix[i] = suffix[i+1] + lines[i].count('(') - lines[i].count(')')
# find first i where suffix[i] > 0
for i in range(n):
    if suffix[i] > 0:
        print(f"first suffix positive at line {i+1}, suffix={suffix[i]}")
        print(lines[i])
        break
print('suffix at end', suffix[0])
