# Version 1.4.0 : les douze effets, sans ramer sur un Galaxy A26 5G

Référence : la vidéo envoyée par le développeur (une ville jouet qui devient réelle en douze techniques). On reprend les techniques, pas la scène.
Téléphone visé : Exynos 1380, Mali-G68 MP5, 6 ou 8 Go, écran 2340 x 1080.

## Règle
Un effet n'entre que s'il est payé. Chaque effet a un interrupteur que le jeu coupe tout seul, du moins visible au plus visible.

## Les douze
| Technique | État en 1.3.0 | Travail |
|---|---|---|
| Matières réalistes | fait | rien |
| Relief des surfaces | fait | rien |
| Feuilles découpées | fait (sapins, herbe) | rien |
| Ombres portées | fait | ombre des lampes en qualité Belle |
| Lumière tirée du ciel | couleur unie | le ciel éclaire vraiment, soleil bas plus chaud |
| Matières lumineuses | vitres, gravures | lampes qui éclairent, impacts incandescents |
| Reflets plans | absent | flaques et rues mouillées là où la chaleur revient, lac gelé, sol de la prison |
| Particules | fumée, étincelles | neige soulevée, éclaboussures, braises, étincelles étirées |
| Vernis | absent | pierre polie du héros, armures |
| Rayons de lumière | cellule seulement | à contre-jour, entre les tours |
| Halo de forte lumière | discret | soleil et lampes, sans voile |
| Flou de mouvement | absent | élan, vol, chute ; le héros reste net |

## Fluidité
1. Supprimer les calculs refaits à chaque image pour rien.
2. Réglage automatique d'après la puce au premier lancement.
3. Paliers : flou, ombres de contact, finesse du reflet, reflet, rayons, résolution, puis 30 images fixes.
4. Préparer les effets pendant le chargement, pour éviter les à-coups à leur première apparition.

## Contrôles
Coût mesuré avant et après chaque effet ; histoire, duels, sauvegardes rejoués ; vues jour, soir, nuit, ville froide et réchauffée ; paliers essayés un par un ; rien n'est déclaré fluide sur téléphone sans essai du développeur.
