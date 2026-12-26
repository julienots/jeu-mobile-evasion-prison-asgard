# Chapitre III : Le Dernier Foyer. Cahier des charges

## 0. Le prompt que je me donne
Construis une vraie ville ouverte, d'un seul tenant, sans chargement, où l'on se déplace pour le plaisir de se déplacer. Le joueur est la Fin : il a éteint les mondes, et les survivants vivent sans le savoir de la chaleur de son corps de pierre. Chaque bonne action lui coûte. La ville change sous ses yeux : le givre recule, les fenêtres s'allument, les gens sortent, puis cessent de fuir. L'histoire est tragique et sans méchant simple. Les films sont courts, joués en temps réel, coupés au montage comme du cinéma. Rien de carré : la ville entière est un anneau brisé, ses rues sont des arcs, ses toits des coques. Aucune marque, aucun personnage existant. Budget téléphone : 60 images/s sur un milieu de gamme, 30 sur une entrée de gamme. Chaque quête doit pouvoir être finie par un robot de test.

## 1. Repères étudiés (on prend la mécanique, jamais l'univers)
| Référence | On garde | On évite |
|---|---|---|
| Mondes ouverts de super-héros en ville | plaisir du trajet, urgences dans la rue, passants qui réagissent, films nerveux | combinaisons, gratte-ciel, humour de héros |
| Jeux d'aventure nordiques | poids des coups, silence, deuil | couloirs |
| Jeux de survie dans le froid | la chaleur comme enjeu, la ville qui dépend de toi | gestion, tableaux |

## 2. La ville (1 536 m x 1 536 m, un seul niveau)
Origine au socle. x = est, z = sud, y = haut. La ville est un anneau brisé ; le manque, à l'est, donne sur le vide : c'est le Port.
| Quartier | Centre (x,z) | Altitude | Caractère |
|---|---|---|---|
| Le Coeur | 0, 0 | 0 | place ronde, socle de la Fin, marché, grand anneau |
| Le Port des Chaînes | 330, 40 | -10 | quais, drakkars amarrés par des chaînes, bord du monde |
| Les Toits de Verre | 40, 310 | 8 | serres, réfugiés des Vergers, dernier arbre |
| La Forge | -320, 60 | 14 | cheminées, coulées, réfugiés forgerons |
| Les Hauts | -30, -330 | 52 | palais, grande cloche, garde d'Halvar |
| Dehors | rayon 430 à 760 | variable | lac gelé, forêt de pins, crêtes, champ des drakkars tombés, col |
Rues en arcs (rayons 60, 120, 185, 250, 330, 400) et 11 rayons. 6 beffrois.

## 3. Déplacement
Marche, course, saut, esquive du chapitre I. En l'air, **maintenir Saut = la Chute** : le bas devient la direction du regard. L'élan se garde. Toucher une façade pendant la Chute = **courir dessus** ; relâcher Saut = s'en arracher. Tomber vite au sol = **cratère** qui frappe tout autour. Esquiver en l'air = le Pas (bond noir). Pouvoirs à pied et en l'air : Main Noire, Rayon, Ombre (petite), Éruption.

## 4. Ce que ça coûte
Rallumer un foyer = donner sa chaleur. Après chaque foyer la pierre revient sur le corps (visible), la vie maximale monte, la vitesse de marche baisse d'un rien. Au dernier soir il est presque redevenu rocher.

## 5. Histoire
Personnages : **la Fin** (toi, muet jusqu'à la dernière minute), **l'Aube** (née d'un soleil, elle t'a ramené), **Halvar** (fils du Sonneur que tu as tué, il porte son marteau, il a raison de te haïr), **Liv** (enfant ; dort contre la pierre ; t'appelle Pierre), **Maud** (jardinière des Vergers), **Orm** (forgeron).
1. **Film g1, Le socle.** La ville se chauffe à un rocher. Liv s'endort contre lui. Il s'éveille. On fuit.
2. **M1 Le froid derrière toi.** Tu t'éloignes : les feux meurent. Premier beffroi, tu vois la ville s'éteindre. Tu reviens, tu rallumes le Coeur. La pierre reprend ta main.
3. **M2 Un seul bras.** Le Port : deux drakkars pleins glissent dans le vide, tu ne peux en tenir qu'un. Choix définitif (jardiniers ou forgerons). **Film g2.** Foyer du Port.
4. **M3 Le dernier arbre.** Les Toits de Verre : protéger la serre du Froid, puis le Colosse de givre. Foyer.
5. **M4 Le marteau.** La Forge : tenir la tour qui tombe pendant que les gens sortent, premier duel contre Halvar. Liv se met entre vous. **Film g3.** Foyer.
6. **Film g4, La dernière étoile.** Elle s'éteint. L'Aube monte et brûle à sa place pour une nuit. Elle en meurt.
7. **M5 Les Hauts.** Traverser la garde, Halvar en trois phases. Tu le bats, tu lui rends le marteau. **Film g5.**
8. **M6 Le dernier pas.** Marcher jusqu'au socle, sans pouvoir, dans la foule qui porte des lanternes. S'asseoir. Refermer ses chaînes soi-même. **Film g6**, générique, puis scène cachée : le millionième hiver.
Après la fin : on revient au dernier soir, tout reste jouable.

## 6. Vie de la ville
- **Le Regard** (0 à 100) : les habitants fuient, puis observent, puis s'inclinent, puis saluent. Il monte avec les urgences, les adieux, les foyers.
- **Urgences** (une toutes les 60 à 110 s, près de toi) : gens pris par le givre à réchauffer ; ombres du Froid qui attaquent ; mur qui penche à tenir ; caisse de vivres ou enfant qui tombe d'un toit à rattraper ; braise fuyarde à poursuivre.
- **Adieux** : 8 petites histoires, une voix, un geste, pas de retour en arrière.
- **40 lanternes** perdues, **6 beffrois** (carte + voyage), **5 courses de chute**, patrouilles d'Halvar, meutes du Froid.
- **Braises** gagnées partout, dépensées dans 6 pouvoirs à 3 rangs.
- Étoile qui tourne (jour, soir, nuit, 9 min), neige qui tombe, aurore la nuit.
- **Ennemis** : ombres du Froid (les morts gelés cherchent la chaleur), garde d'or d'Halvar, Colosse de givre, Halvar.

## 7. Technique
- Terrain : hauteurs 385 x 385 au pas de 4 m, 12 x 12 morceaux, 3 niveaux de détail, HeightMapShape3D.
- Bâtiments : modules à **une seule matière** (tableau de textures, couche dans UV2.x), MultiMesh par case de 128 m, version lointaine `_l`, collision `_col`.
- Chaleur : 5 foyers en uniformes globaux `foyer_0..4` = (x, z, rayon chaud, force). Neige, fenêtres et brume lisent la même valeur : tout change avec un seul nombre.
- Foule : animation cuite dans les sommets, un appel de dessin par modèle.
- Cible : 250 appels de dessin, 400 000 triangles, +45 Mo dans l'APK. Sauvegarde compatible 1.1.

## 8. Contrôle
Robots : tous les lieux atteignables, chaque mission finie sans invulnérabilité, chaque adieu, chaque urgence, chaque film regardé image par image, duel d'Halvar équilibré comme le Sonneur (1 à 3 essais), sauvegarde et reprise à chaque étape. Jamais « sans bug » : on dit ce qui est testé.
