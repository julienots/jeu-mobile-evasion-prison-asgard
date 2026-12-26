"""repère les else/elif qui s'accrochent au mauvais if : ligne avec deux if en ligne, suivie d'un else au même retrait"""
import re,sys,glob
for f in sys.argv[1:] or glob.glob('scripts/*.gd'):
    L=open(f).read().split('\n')
    for i,l in enumerate(L):
        ind=len(l)-len(l.lstrip('\t'));s=re.sub(r'"[^"]*"','""',l.strip());s=re.sub(r'#.*','',s)
        n=len(re.findall(r'(?:^|; |: )(?:if|for|elif) ',s))
        if i+1<len(L):
            m=L[i+1];im=len(m)-len(m.lstrip('\t'))
            if re.match(r'(else|elif)\b',m.strip()) and im==ind and n>=2: print(f'{f}:{i+1}: {s[:150]}')
