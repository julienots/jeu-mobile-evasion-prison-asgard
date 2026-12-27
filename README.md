# Le Millionième Hiver

Jeu d'action en monde ouvert pour Android. Tu es la Fin : enchaîné depuis un million d'hivers dans une prison d'Asgard, changé en rocher, réveillé par une lueur noire.

- **Chapitre I** : la geôle, le Cimetière des Cloches, le Sonneur.
- **Chapitre II** : la chute entre les mondes, quatre univers, deux fins.
- **Chapitre III** : Le Dernier Foyer, une ville ouverte qui vit de ta chaleur.

Version jouable actuelle : 1.5.0, les trois chapitres. Combat refait (envol, poursuite en l'air, mises à mort, esquive parfaite, rage) et cinq grands pouvoirs au choix sur une roue : Éruption, le Millionième Coup, Pluie d'étoiles, l'Arrêt, la Montagne. Détail : `cahier-pouvoirs.md`, image `apercu-pouvoirs.jpg`. Fluidité automatique (60, 40 puis 30 images/s) : `cahier-image-a26.md`.

![Chapitre III](apercu-chapitre-3.jpg)

## Dossiers
| Dossier | Contenu |
|---|---|
| `jeu/` | projet Godot 4.6.3 : scripts, shaders, décors, personnages, sons |
| `jeu/tools/` | robots de test et scripts de fabrication |
| `outils/` | scripts Blender et audio qui fabriquent les modèles, textures, musiques et voix |
| `cahier-*.md` | cahiers des charges des trois chapitres |

## Lancer
Ouvre `jeu/project.godot` avec Godot 4.6.3. Le premier import prend plusieurs minutes. Au clavier : ZQSD ou WASD selon la position des touches, J frapper, K esquiver, L parer, Espace sauter, E agir, R éruption.

L'APK et la clé de signature ne sont pas dans ce dépôt. Pour signer sa propre version, il faut sa propre clé : voir `jeu/tools/apk.sh`.

## Ressources tierces
Voir `outils/decor/LICENCES.md` et `outils/audio/LICENCES.md`.

Un jeu Super Essence Studio.
