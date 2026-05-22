from pathlib import Path
p = Path('lib/models/screens/user/user_home_screen.dart')
text = p.read_text(encoding='utf-8', errors='replace')
lines = text.splitlines()
balance = 0
for i in range(len(lines)-1, -1, -1):
    line = lines[i]
    balance += line.count(')') - line.count('(')
    if balance > 0:
        print(f"first unmatched '(' likely before or at line {i+1}: balance={balance}")
        print(lines[i])
        break
print('final balance from end=', balance)
