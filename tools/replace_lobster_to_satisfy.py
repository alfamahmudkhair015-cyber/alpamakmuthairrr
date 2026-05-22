import os
import io

root = os.path.join(os.path.dirname(__file__), '..', 'lib')
replacements = [
    ('GoogleFonts.lobster(', 'GoogleFonts.satisfy('),
    ('GoogleFonts.lobsterTextTheme', 'GoogleFonts.satisfyTextTheme'),
]

count = 0
for dirpath, dirnames, filenames in os.walk(root):
    for fn in filenames:
        if fn.endswith('.dart'):
            path = os.path.join(dirpath, fn)
            with io.open(path, 'r', encoding='utf-8') as f:
                s = f.read()
            new = s
            for old, newt in replacements:
                new = new.replace(old, newt)
            if new != s:
                with io.open(path, 'w', encoding='utf-8') as f:
                    f.write(new)
                print('Updated', path)
                count += 1

print('Done. Files updated:', count)
