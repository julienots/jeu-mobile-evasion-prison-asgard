from v2 import *
S=((-.7,-.6,.7),4)
if k=='1':
    at('cloche_grande');at('cloche_fendue',(12,0,0));at('cloche_enterree',(25,0,0));at('cloche_petite',(7,-6,0));at('arche',(-12,0,0));shot('s1',(8,-27,5),(8,0,4),62,[],sun=S,amb=.5)
    reset();at('tour_ruine');at('lampadaire_or',(-8,-6,0));at('mur_ruine',(11,-3,0),20);at('escalier',(-13,0,0));shot('s2',(2,-27,6),(0,0,9),62,[],sun=S,amb=.5)
if k=='2':
    at('tombe');
    for o in bpy.data.objects:
        if o.name.startswith('Tombe'):o.location.x=(int(o.name[6])-2)*2.6
    at('pilier',(6,3,0));at('pilier_brise',(10,3,0));at('herbe',(-5,0,0));at('herbe',(-5.8,.6,0),40);at('herbe',(-4.5,.8,0),80);shot('s3',(2,-9,3),(2,1,2.2),70,[],sun=S,amb=.5)
    reset();at('pont_chaine');shot('s4',(7,-6,3),(0,9,-.6),60,[],sun=S,amb=.5)
if k=='3':
    x=0
    for n,p,s in(('ph_rocher_a',(-6,0,0),1),('ph_rocher_b',(-2.5,0,0),1),('ph_rocher_c',(1,0,0),1),('ph_falaise_a',(0,12,0),1),('ph_falaise_b',(4,0,0),1),('ph_falaise_c',(9,2,0),1),('ph_statue',(-9.5,0,0),1),('ph_arbre_couche',(2,-4,0),1),('ph_arbre_mort',(-3.5,-4,0),1.5),('ph_souche',(-1.5,-4,0),1),('ph_buste',(-7,-3.5,0),4),('ph_rochers_set',(16,6,0),1)):
        for o in load(n):o.matrix_world=Matrix.Translation(p)@Matrix.Scale(s,4)@o.matrix_world
    shot('s5',(1,-15,6),(1.5,2,1),65,[],sun=S,amb=.6);
if k=='4':
    at('geole_ext');shot('r5',(-240,430,160),(0,0,0),50,[],sun=((-.8,.7,.5),5),amb=.3,bg=(.1,.18,.2))
    reset();at('corniche');shot('r6',(-20,26,7),(0,8,1),55,[],sun=((-1,.6,.8),5),amb=.5,bg=(.3,.45,.5))
