"""remet en bloc les en-têtes écrits sur une ligne quand la suite est indentée"""
import re,sys
def prof(l): return len(l)-len(l.lstrip('\t'))
def coupe(s):
    d=0;q=None
    for i,c in enumerate(s):
        if q:
            if c==q and s[i-1]!='\\': q=None
            continue
        if c in '"\'': q=c
        elif c in '([{': d+=1
        elif c in ')]}': d-=1
        elif c==':' and d==0 and i+1<len(s) and s[i+1]==' ' and not re.match(r'^var\b',s): return i
        elif c=='#': return -1
    return -1
for f in sys.argv[1:]:
    L=open(f).read().split('\n');o=[]
    for i,l in enumerate(L):
        n=next((m for m in L[i+1:] if m.strip()),'');s=l.strip()
        if s and not s.startswith('#') and prof(n)>prof(l) and not re.search(r'[:\[\(\{,]\s*(#.*)?$',s) and not s.endswith('\\'):
            t=l.lstrip('\t');k=coupe(t)
            if k>0: print(f'{f}:{i+1} {t[:70]}'); o.append('\t'*prof(l)+t[:k+1]); o.append('\t'*(prof(l)+1)+t[k+2:]); continue
        o.append(l)
    open(f,'w').write('\n'.join(o))
