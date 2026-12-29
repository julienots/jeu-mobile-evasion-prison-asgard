"""Voix du chapitre II. python3 voix2.py [brut]"""
import voix,sys,json,os
L={
'f1_a':('greffiere',"Un soleil s'est éteint. En un million d'hivers, cela n'était jamais arrivé.",.72),'f1_b':('jardiniere',"Le rocher marche.",.68),
'f1_c':('orfevre',"Alors partons. Un univers chacun. Il ne pourra pas nous suivre.",.74),'f1_d':('aube',"J'étais de garde à la Geôle. J'ai vu ce qui l'a réveillé.",.78),
'f1_e':('aube',"Une lueur noire. Et elle avait sa voix.",.72),'f1_f':('greffiere',"Tu n'as rien vu.",.68),
'f2_a':('lueur',"Ils ont fui là où il n'y a plus de sol.",.70),'f2_b':('lueur',"Tu n'as jamais eu besoin de sol. Tombe.",.68),
'f3_a':('aube',"Au début, nous avons cru à une éclipse.",.74),'f3_b':('aube',"Puis le ciel s'est cassé, sans un bruit.",.72),'f3_c':('aube',"À toutes les ailes. Il arrive.",.80),
'f4_a':('aube',"Tu pouvais me tuer. Pourquoi tu ne le fais pas ?",.78),'f4_b':('aube',"Cette lueur, derrière toi. Elle te ressemble.",.74),'f4_c':('lueur',"Ne l'écoute pas. Pas encore.",.70),
'f5_a':('orfevre',"Tu crois être le premier ? Compte-les.",.70),'f5_b':('lueur',"Un rocher par univers. Un seul s'est levé.",.70),'f5_c':('aube',"Ils sont tous le même. Ils sont tous lui.",.74),
'f6_a':('greffiere',"Ton nom, c'est la Fin.",.66),'f6_b':('greffiere',"On ne t'a pas enchaîné pour te punir. On t'a enchaîné pour durer.",.72),
'f6_c':('lueur',"Je suis ce qui reste du ciel d'avant. Et du ciel d'avant lui.",.70),'f6_d':('lueur',"C'est toi qui te réveilles. À chaque fois.",.68),
'f7_a':('aube',"Il n'en reste qu'une. Elle tient dans ta main.",.72),'f7_b':('aube',"Tu n'es pas obligé de fermer.",.70),'f7_c':('lueur',"Réveille-toi.",.63),'f7_d':('aube',"Je monte la garde. Dors.",.70),
'jard_1':('jardiniere',"Tu as brisé mes mondes. Ils fleurissaient.",.72),'jard_2':('jardiniere',"Mes racines vont plus loin que ta nuit.",.74),'jard_mort':('jardiniere',"Qui arrosera les étoiles ?",.66),
'orf_1':('orfevre',"J'ai forgé tes chaînes. J'en ai d'autres.",.74),'orf_2':('orfevre',"Frappe. C'est ainsi qu'on forge.",.74),
'gref_1':('greffiere',"Ici, tout est écrit. Même ta défaite.",.72),'gref_2':('greffiere',"Je raye ton nom.",.68),
'aube_1':('aube',"À toutes les ailes : il vole !",.86),'aube_2':('aube',"Protégez les ancres !",.86),'aube_3':('aube',"On ne gagne pas contre la fin. On la retarde.",.78),
'aube_4':('aube',"Je suis l'Aube. Il faut bien quelqu'un après toi.",.76),'aube_5':('aube',"Encore. Debout. Encore.",.74),
'l_main':('lueur',"Prends. Jette.",.66),'l_rayon':('lueur',"Regarde-les. Cela suffit.",.68),'l_pas':('lueur',"Ton pas. Traverse.",.66),'l_ombre':('lueur',"Ton ombre a faim.",.66),'l_nom':('lueur',"Dis ton nom.",.64),
'l_ancres':('lueur',"Trois ancres tiennent ce monde. Casse-les.",.72),'l_traverse':('lueur',"Il est fendu. Traverse-le.",.70),'l_faille':('lueur',"La faille est ouverte. Un ciel de moins.",.70),
'mem_1':('lueur',"Je viens d'un ciel que tu as fermé avant celui-ci.",.70),'mem_2':('lueur',"J'avais des océans. Tu les as trouvés beaux.",.70),'mem_3':('lueur',"Nous ne t'en voulons pas. Nous t'attendions.",.70)}
voix.VOIX['aube']='F3'; _t=voix.traite
def traite(role,x,sec=1.):
    if role!='aube': return _t(role,x,sec)
    from dsp import reverb; x=x/abs(x).max(); y=voix.shift(x,-.8,False); return reverb(voix.eq(voix.pad(y,.1),2600,2.5),'cath',.10*sec)
voix.traite=traite; voix.L=L
s=open(voix.__file__).read(); exec(compile(s[s.index("if __name__=='__main__':"):].replace('dsp.seed(100+i)','dsp.seed(300+i)').replace('voix.json','voix2.json'),'v','exec'),{**vars(voix),'__name__':'__main__'})
