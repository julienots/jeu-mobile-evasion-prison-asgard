import sys
from render import *
k=sys.argv[1];reset();sp=(.05,.1,.11)
def at(n,p=(0,0,0),r=0):
    for o in load(n):o.matrix_world=Matrix.Translation(p)@Matrix.Rotation(math.radians(r),4,'Z')@o.matrix_world
if k=='a':
    at('couloir');at('couloir_casse',(0,12,0));at('couloir_virage',(0,24,0));shot('q1',(-1,.8,2.4),(.4,12,3.6),75,[(0,7,6,500),(0,22,5,400),(1,30,5,300)],sun=((-1,.5,.7),6),amb=.6,bg=(.3,.45,.5))
    shot('q2',(1.5,13,2.),(-.5,20,5),80,[(0,14,5,200)],sun=((-.5,.6,1),6),amb=.6,bg=(.3,.45,.5))
if k=='b':
    at('porte');shot('q3',(-2,-11,2.5),(0,0,4.2),55,[(-3,-6,6,900),(4,-6,3,300)],amb=.3)
if k=='c':
    at('salle');shot('q4',(0,-19,2.2),(0,6,7),85,[(0,0,7,2500)],sun=((-.6,.4,1),5),amb=.5,bg=(.3,.45,.5))
if k=='d':
    at('corniche');shot('q5',(-1,.6,2.5),(0,16,3.4),75,[(0,3,5,200)],sun=((-1,.3,.8),5),amb=.5,bg=(.3,.45,.5));shot('q6',(-24,24,4),(0,8,-1),50,[],sun=((-1,.6,.8),5),amb=.5,bg=(.3,.45,.5))
