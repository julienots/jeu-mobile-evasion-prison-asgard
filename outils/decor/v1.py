import sys
from render import *
k=sys.argv[1];reset()
if k=='a':
    load('cellule');load('mur_intact');L=[(0,0,9,2500),(8,-6,3,500),(-8,-6,3,500)]
    shot('c1',(0,-11,2.2),(0,13,6.5),75,L,amb=.12,bg=(.35,.5,.55));shot('c2',(0,-3,1.5),(1,-9,18),85,L,amb=.12)
    shot('c3',(-10,-3,8),(4,4,0),80,L,amb=.12)
if k=='b':
    load('cellule');load('mur_blocs')
    for o in bpy.data.objects:
        if o.name.startswith('Bloc'):
            c=o.location.copy();d=(c-Vector((0,14.5,3.5)));o.location=c+Vector((d.x*.5,-2.2-abs(d.z)*.3,d.z*.35));o.rotation_euler=(d.z*.1,d.x*.15,d.x*.1)
    L=[(0,0,9,1200)];shot('c4',(3,1,3),(0,14,4.2),75,L,sun=((0,3,1),7),amb=.12)
    reset();load('mur_intact');shot('c5',(3,24,4),(0,14,4),50,[],sun=((.6,1,.8),4),amb=.5)
if k=='p':
    x=0
    for n,p in(('maillon',(0,0,0)),('maillon_brise',(0,-.8,0)),('menotte',(.9,0,0))):
        for o in load(n):o.location=Vector(p)+(Vector((0,.0,0)) if not o.name.startswith('Moitie_B') else Vector((-.15,0,0)))
    shot('p1',(.6,-1.6,1.5),(.3,-.3,0),50,sun=((1,-1,2),4),amb=.6)
    reset();load('ancrage');shot('p2',(1.6,-4.5,1),(0,0,-.3),50,sun=((1,-1.6,1.5),4),amb=.5)
