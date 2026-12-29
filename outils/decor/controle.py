"""Rendus de controle avec matieres : controle.py nom ..."""
import sys
from render import *
from vues import V
EXT={'tribunal','champ','geole_ext','corniche','ile'}
for g in sys.argv[1:]:
    reset();load(g)
    if g=='cellule':load('mur_intact')
    L={'cellule':[(0,0,9,2500),(8,-6,3,500),(-8,-6,3,500)],'salle':[(0,0,9,3500),(9,9,4,600),(-9,-9,4,600)]}.get(g,[(0,3,4,260),(0,9,4,260)] if 'couloir' in g else [])
    for i,(c,t,f) in enumerate(V[g]):shot('k_'+g+str(i),c,t,f,L,sun=((-.6,-.35,.6),4) if g in EXT else (None,3),amb=.5 if g in EXT else .15,res=(480,270),spp=16)
