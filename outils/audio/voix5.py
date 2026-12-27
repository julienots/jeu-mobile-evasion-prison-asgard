"""Voix de la 1.5.0 : la Lueur nomme les grands pouvoirs. python3 voix5.py [brut]"""
import voix,sys,json,os
voix.L={
'ult_million':('lueur',"Tu as retenu ce coup un million d'années. Lâche-le.",.70),
'ult_etoiles':('lueur',"Elles sont mortes de ta main. Elles t'obéissent encore.",.70),
'ult_arret':('lueur',"Le temps t'a tenu. À toi de le tenir.",.68),
'ult_montagne':('lueur',"Ils t'ont fait montagne. Montre-leur.",.68)}
s=open(voix.__file__).read(); exec(compile(s[s.index("if __name__=='__main__':"):].replace('dsp.seed(100+i)','dsp.seed(500+i)').replace('voix.json','voix5.json'),'v','exec'),{**vars(voix),'__name__':'__main__'})
