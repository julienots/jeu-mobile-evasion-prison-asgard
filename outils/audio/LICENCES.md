# Audio : origine et licences

| Élément | Origine | Licence |
|---|---|---|
| Effets, ambiances, musiques | Synthèse originale (`sfx.py`, `ambiances.py`, `orch.py`, `musiques.py`, `film.py`). Aucun échantillon externe | Propriété du projet |
| Voix `voix_*.wav` | Texte original, moteur Supertonic 3 (Supertone, voix fournies M2, M4, M5, F2, F5), puis traitement `voix.py` | Modèle : BigScience Open RAIL-M. Usage commercial permis, le concédant ne revendique aucun droit sur les sons produits (art. 6) |

**Obligation au générique :** « Voix de synthèse (Supertonic 3) ». La licence interdit de diffuser un contenu généré sans dire qu'il l'est. Aucune voix n'imite une personne réelle.

**Piper écarté :** siwis (CC BY 4.0) n'offre qu'une voix de femme ; gilles dérive d'un modèle non commercial (RyanSpeech CC BY-NC-SA) ; tom est en AGPLv3 ; upmc en CC BY-SA ; mls (CC BY 4.0) est inintelligible.

Outils non distribués dans le jeu : Supertonic, faster-whisper (contrôle), ffmpeg, numpy, scipy.

Refaire tout : `python3 sfx.py ; python3 film.py ; python3 ambiances.py ; python3 musiques.py titre,prison,combat,ile,boss,nuit,victoire,mort,souvenir ; python3 prises.py 0 1 ; python3 voix.py ; python3 verif.py`
