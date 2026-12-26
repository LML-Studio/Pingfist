# WoW Forever · Carnet de conception des cartes PvP

> Extrait historique de conception · maquette hors jeu. Les choix plus récents figurent dans le [journal des décisions](../../docs/decisions.md). Les références locales et les pièces de travail privées sont omises.

## Principes pour les prochaines versions

À chaque nouvelle génération, repartir d’une feuille blanche. Transmettre les contraintes écrites, les relations entre lieux et les références du joueur. Ne jamais prendre une ancienne peinture comme image de départ. Préserver les archives. Juger les repères en coin d’écran, autour de 350 px, d’abord sans texte, ensuite avec les commandes. Privilégier les grandes silhouettes dessinées, les aplats colorés et les bords transparents. Éviter les grandes étiquettes, les formes rectangulaires opaques, les détails réalistes et les animations qui gênent le clic. L’interface vient se superposer au terrain après sa création.

Les plans du joueur établissent les voisinages et les côtés. Les autres sources précisent les objectifs et les niveaux. Les témoignages et documents de versions différentes sont identifiés séparément. Les liens vidéo et les vues 3D servent à poursuivre la revue. Les tracés indiquent des connexions. Aucune mesure sur le client actuel ni vérification vidéo image par image n’a été effectuée. Les repères chiffrés, les durées et les états du match sont des exemples.

Le carnet couvre les observations du joueur et les choix de conception de l’atelier. Les notes personnelles restent dans le navigateur et son export. Une prochaine révision peut ajouter une ligne dans la liste des versions de chaque carte. Vérifier de nouveau les axes, les coordonnées et les tracés après chaque génération. Conserver les interactions existantes et toute annotation du joueur.

## Warsong Gulch · Les niveaux du goulet

Depuis la terrasse de l’Alliance, l’entrée basse est cachée derrière le talus. Le dessus du tunnel reste à l’air libre, au niveau de la clôture. La galerie remonte vers la salle du drapeau. La Horde est en haut. Le plan fourni montre l’Alliance en haut. Le dessin a donc pivoté de 180°, sans effet miroir.

### Évolution du dessin

- **V01** — La première version donnait le ton artistique. Elle oubliait deux huttes et confondait les côtés de la rampe et du cimetière.
- **V02** — Les quatre huttes et les deux cimetières sont rétablis. La route doit encore passer devant la base, au-dessus du tunnel.
- **V03** — Le relief revient, mais la bouche basse de l’Alliance apparaît à tort face au joueur. Les lacets et les troncs surchargent le milieu.
- **V04** — Une courbe en C, une seule souche et quatre grandes huttes. Deux séries de huit lieux et le milieu. Salle, étage et toit sont distincts. Deux commandes séparent la galerie de son dessus.
- **V05** — Préserver la lisibilité de la V4. À la prochaine reconstruction, mieux intégrer la courbe de la rampe à la terrasse de l’Alliance. La V5 conserve le terrain existant.
- **V06** — Les 40 études d’interface remplacent les essais de peinture. Le joueur retient Contre-attaque, panneau 26.
- **V07** — Deux terrasses et deux triplets de boutons. Le tunnel sud est caché. Le chemin en C se prolonge sur le parvis jusqu’au cimetière.
- **V08** — Deux panoramas séparés, terrasses et touches de hauteur. La rampe et le dessus du tunnel sont des cibles distinctes.

### Repères pour le prochain dessin

Horde en haut, Alliance en bas. Rampe Alliance à gauche, cimetière à droite. Lecture inverse au nord. Les deux rampes reviennent vers le milieu par une seule courbe. Hutte Berserker du côté de la rampe, régénération du côté du cimetière. Bâtiment elfe violet vu de dos. Aucune porte noire au sud ni galerie sous le milieu. En haut, une seule ouverture au pied du mur. Le crâne et la feuille représentent les bonus au sol. Le clic gauche sur un lieu signale l’EFC, le droit demande du soutien pour notre FC. ToT désigne le dessus du tunnel. Préserver la lisibilité de la V4. À la prochaine reconstruction, mieux intégrer la courbe de la rampe à la terrasse de l’Alliance. La V5 conserve le terrain existant.

1. **Rampe et parvis** — Chaque rampe forme une seule courbe. Au sud, elle passe entre la hutte Berserker et la base, longe la clôture et rejoint le cimetière.
2. **Tunnel en montée** — Le trajet souterrain est en pointillé. Au sud, l’entrée basse est masquée par le relief. Seul le tracé de lecture révèle la montée depuis le pied de la base. Il s’arrête avant le milieu.
3. **Dessus du tunnel** — La clôture traverse le parvis à l’air libre. Un joueur sur le dessus du tunnel peut y être signalé sans conduire ses alliés à l’intérieur.

**Limites** — Les positions de l’étage et de la salle sont projetées sur le pavillon. Le pointillé du tunnel indique un trajet couvert. La sortie haute de l’Alliance est suggérée derrière le toit. Les ouvertures intérieures et la pente exacte restent à confirmer.

**Essai en miniature** — À la prochaine génération, vérifier que le début de la rampe en C se raccorde visuellement à la terrasse Alliance.

### Références pour Warsong Gulch

- [Forever · emplacements des bonus et lexique](<https://www.wowhead.com/forever/guide/pvp/warsong-gulch-overview-guide>)
- [Classic · vues des deux rampes, de la clôture et des entrées](<https://www.wowhead.com/classic/guide/classic-wow-warsong-gulch-advanced-map-strategies-wsg>)
- [John Staats · création des deux bases](<https://www.wowhead.com/classic/news/making-warsong-gulch-learn-more-on-classic-development-in-the-wow-diary-286918>)
- [ArchiveCraft · niveaux et sens de la pente](<https://archivecraft.com/townhall/world/interactive-maps/warsong-gulch/>)
- [Vidéo à consulter · entrée à Silverwing](<https://www.youtube.com/watch?v=bHAnJiRcTwg&t=225s>)
- [Repères au sol · feuille et crâne](<https://warcraft.wiki.gg/wiki/Battleground>)
- [Effet Berserking · Forever](<https://www.wowhead.com/forever/spell=23505/berserking>)
- [Effet Restoration · Forever](<https://www.wowhead.com/forever/spell=23493/restoration>)
- [Atlas de terrain · vue 3D à consulter](<https://foreverchanges.pro/map/warsong-gulch>)

## Arathi Basin · La crête et la carrière

La scierie domine le bassin et la mine s’enfonce dans une cuvette. La route de la crête passe nettement au-dessus du fond de la carrière. Deux ponts desservent la forge. Le nord du plan est conservé. La route Stables–Farm est à l’est de la forge, à l’ouest de la carrière.

### Évolution du dessin

- **V01** — Garder les détails qui identifient une base, comme le cheval à l’étable et la vache à la ferme. Les ponts et les routes étaient mal distribués.
- **V02** — La boucle extérieure rejoint les quatre bases, avec des accès vers la forge.
- **V03** — La forge sur son île et la scierie haute fonctionnent. La mine doit être beaucoup plus basse que la route. Alléger le réalisme.
- **V04** — Cinq sites lisibles sur un contour découpé, deux ponts et une grande carrière encaissée. Une seule rangée de symboles suit l’état de chaque base.
- **V05** — Le décompte précis ralentit la décision. Quatre tranches manuelles remplacent les quinze nombres. Garder le nombre exact en option et les renforts indépendants.
- **V06** — Les 40 études d’interface remplacent les essais de peinture. Le joueur retient Contre-attaque, panneau 26.
- **V07** — La route longe la carrière en crête. Deux ponts rejoignent l’île. Le nombre exact reste disponible en plus des quatre tranches.
- **V08** — Les cinq lieux deviennent des emblèmes. Le chemin côté carrière reste sur la crête et deux ponts courts mènent à la forge.

### Repères pour le prochain dessin

Étable au nord-ouest, mine au nord-est, ferme au sud-est et scierie au sud-ouest. Conserver l’îlot central avec le four et deux ponts courts au nord et au sud. Route de Stables à Farm en crête juste à l’est de la forge et à l’ouest de la mine. Faire lire la rupture de pente sans texte. Aucun pont ajouté. Le décompte précis ralentit la décision. Quatre tranches manuelles remplacent les quinze nombres. Garder le nombre exact en option et les renforts indépendants.

1. **Boucle des quatre bases** — Depuis Stables, le trajet nord bifurque vers la carrière. On longe la rive est vers Farm, puis on remonte vers Lumber Mill par le carrefour sud et on revient par la rive ouest.
2. **Deux ponts à Blacksmith** — Une arrivée se fait par le nord de l’îlot, l’autre par le sud. Les sentiers latéraux longent l’eau. Les traversées à la nage ne sont pas tracées.
3. **Route haute et fond de mine** — Le premier trait suit la crête entre la forge et la carrière. Le second descend dans la carrière par les lacets extérieurs. La scierie surplombe la rive opposée.

**Limites** — Le chemin en lacets rejoint le fond par l’est. Son raccord supérieur est peu visible sur le dessin. Les distances, le dénivelé et les dégâts de chute ne sont pas mesurés.

**Essai en miniature** — À Farm, comparer l’appel 10+ et deux renforts avec l’appel exact 12 et deux renforts. Aux seuils 5 et 10, choisir librement l’une des deux tranches qui se recouvrent.

### Références pour Arathi Basin

- [Forever · cinq objectifs et carte](<https://www.wowhead.com/forever/guide/pvp/arathi-basin-overview-guide>)
- [Classic · plateau de la scierie et mine en retrait](<https://us.millenium.gg/guide/13926.html>)
- [Classic · positions, hauteurs et départs](<https://www.icy-veins.com/wow-classic/arathi-basin-pvp-battleground-guide>)
- [Vue du plateau · figure 2, étude de Cambridge](<https://www.cst.cam.ac.uk/techreports/UCAM-CL-TR-809.pdf#page=28>)
- [Blacksmith · ponts nord et sud](<https://warcraft.wiki.gg/wiki/Blacksmith_%28Arathi_Basin%29>)
- [Étude visuelle · remaster de 2019 par Sara Wons](<https://saralwons.artstation.com/projects/baDJrE>)
- [Atlas de terrain · vue 3D à consulter](<https://foreverchanges.pro/map/arathi-basin>)

## Darkspear Islands · Trois passages entre les deux rives

Le milieu est une langue de sable entre deux ponts de bois. L’épave au nord et le camp au sud partagent l’axe ouest. La tour et les ruines encadrent le pont à l’est. La carte fournie comprend une grande étendue de mer. L’étude agrandit l’île en conservant le nord en haut et le drapeau sur le sable.

### Évolution du dessin

- **V01** — Le drapeau flottait sur une île. Les quatre bases et les deux départs devaient retrouver leur place.
- **V02** — Rétablir la bande de sable traversante et les deux ponts de bois. Les rives doivent rester continues.
- **V03** — Les trois passages sont présents mais les commandes flottent, surtout à l’ouest. Deux minuteries manquent.
- **V04** — Les commandes suivent deux axes et deux rangées. Les quatre minuteries se règlent séparément. Les trois appels centraux se lisent de gauche à droite.
- **V05** — Les deux bonus du nord sont à gauche de la route et ceux du sud à droite. Les crânes sont près des accès. Les feuilles se rapprochent du rivage sur la terre ferme.
- **V06** — Les 40 études d’interface remplacent les essais de peinture. Le joueur retient Contre-attaque, panneau 26.
- **V07** — Les bonus se lisent directement sur les rives. Les quatre icônes se règlent séparément. Les trois consignes se retrouvent sur le sable.
- **V08** — Trois touches sur le sable central. Îles reliées par des ponts extérieurs. Les quatre observations de bonus sont indépendantes.

### Repères pour le prochain dessin

Épave nord-ouest et ruines sud-est au ras de l’eau. Tour nord-est et camp sud-ouest surélevés. Chemins entre les bases de chaque rive. Drapeau sur du sable continu, encadré de deux ponts aux extrémités raccordées. Départs nord et sud en retrait. Aucune île satellite. Une régénération et un Berserker par rive, sans déduire de durée d’une autre carte. Les deux bonus du nord sont à gauche de la route et ceux du sud à droite. Les crânes sont près des accès. Les feuilles se rapprochent du rivage sur la terre ferme.

1. **Le milieu à pied** — Le sable relie les deux rives au niveau de l’eau. Le drapeau se trouve sur ce passage étroit. Deux sentiers rejoignent les pentes des départs.
2. **Deux ponts latéraux** — Côté ouest, on passe de l’épave à la hutte troll. Côté est, le pont descend du tertre de la tour vers la plage des ruines.
3. **Quatre sites, deux départs** — Les routes transversales relient les deux objectifs de chaque rive sans passer par le drapeau. L’enceinte haute et le village palissadé ne sont pas des points à capturer.

**Limites** — Les quatre emplacements suivent les indications du joueur, avec la base de l’Alliance en haut. Le crâne est au sud de son départ et l’autre au nord de celui de la Horde. Les coordonnées précises et les durées de retour restent à vérifier en jeu.

**Essai en miniature** — Activer un bonus au nord et garder le même type inconnu au sud. Tester la croix, le drapeau puis la coche pour temporiser, reprendre le milieu et capturer.

### Références pour Darkspear Islands

- [Blizzard · objectifs et vues du champ de bataille](<https://news.blizzard.com/en-gb/article/24307308/battle-for-the-darkspear-islands-in-world-of-warcraft-forever>)
- [Galerie · vue aérienne, ponts et littoral](<https://wowforeverinfo.com/guides/darkspear-islands/>)
- [Hearthproof · relevé du relief, section 02](<https://hearthproof.com/battlegrounds/darkspear-islands/>)
- [1MW · points et coordonnées de bêta](<https://1mw.io/en/pvp/battlegrounds/darkspear-islands>)
- [Atlas de terrain · vue 3D à consulter](<https://foreverchanges.pro/map/darkspear-islands>)

## Alterac Valley · Du ravin au village fortifié

Le pont du nord franchit le ravin de Dun Baldar. Deux haches croisées repèrent le champ central. Au sud, le fort de Drek est sous les tours jumelles et la hutte de secours termine le trajet. Comme sur le plan de référence, Dun Baldar occupe le nord-ouest. Les 21 points interactifs restent sélectionnables sur le terrain et depuis leurs légendes.

### Évolution du dessin

- **V01** — Des tours répétitives et trop d’entrées de mine brouillaient le relief.
- **V02** — La vallée en portrait et les légendes latérales séparent les 21 sites. Irondeep et Coldtooth sont les deux seules mines.
- **V03** — Garder le pont nord et les deux colonnes. Le centre est trop vide et la hutte est décalée vers la droite.
- **V04** — Les haches marquent le champ central. Drek apparaît sous les tours et la Relief Hut au bout sud. Les noms restent sur les côtés en grand format et au survol en miniature.
- **V05** — La V4 est la référence de lisibilité retenue par le joueur. Préserver ses repères, son contour, le pont et la séparation des points. La comparaison des styles reste ouverte.
- **V06** — Les 40 études d’interface remplacent les essais de peinture. Le joueur retient Contre-attaque, panneau 26.
- **V07** — Le nouveau dessin présente 21 sites. La hutte termine la route, au sud de Drek. Les mêmes actions suivent la sélection par nom ou sur le dessin.
- **V08** — Vallée d’encre, vingt et un repères typés et sélection par nom. Les chefs sont distincts des bâtiments.

### Repères pour le prochain dessin

Portrait étroit, contour déchiqueté, gros bâtiments typés. Dun Baldar et ses deux bunkers à l’ouest d’un pont de bois sur ravin. Irondeep au nord-est, Coldtooth au sud-ouest. Petit étang et passe d’Icewing, Snowfall à l’ouest du champ de lutte. Une seule composition centrale. Drek sous les tours, plus à gauche que la hutte de secours tout au sud. La V4 est la référence de lisibilité retenue par le joueur. Préserver ses repères, son contour, le pont et la séparation des points. La comparaison des styles reste ouverte.

1. **Dun Baldar et Icewing** — Entre le cimetière de Stormpike et les deux bunkers, le pont franchit un ravin. Plus au sud, la route contourne le petit lac puis le bunker surélevé.
2. **Snowfall et le champ ouvert** — Snowfall surplombe le bord ouest. Le milieu doit laisser voir le vide entre les deux fronts. En bas du champ, Galvangar est à gauche de la tour et le cimetière à droite.
3. **Iceblood vers Frostwolf** — La voie passe à l’ouest du cimetière d’Iceblood, longe Tower Point et descend vers le village. Les mines restent à l’écart, Irondeep au nord-est et Coldtooth au sud-ouest.

**Limites** — Les bâtiments sont agrandis pour rester lisibles. Les haches du milieu servent de repère graphique, sans objectif associé. Le fort est très légèrement à gauche de la hutte. Le tracé comprime les distances et ne couvre pas les raccourcis.

**Essai en miniature** — Comparer les futurs essais à cette planche sur le décor autour de 350 px, en conservant la lisibilité des clics.

### Références pour Alterac Valley

- [Forever · objectifs, forts, capitaines et mines](<https://www.wowhead.com/forever/guide/pvp/alterac-valley-overview-guide>)
- [Approches des deux forts · captures historiques](<https://postmasterinterest.blogspot.com/2014/06/wow-analysis-problems-with-alterac.html>)
- [Passage d’Icewing · relief](<https://warcraft.wiki.gg/wiki/Icewing_Pass>)
- [Frostwolf · village et pente du fort](<https://warcraft.wiki.gg/wiki/Frostwolf_Village>)
- [Visite Classic · Dun Baldar](<https://www.youtube.com/watch?v=LLys1Vi3aF4&t=493s>)
- [Visite Classic · Field of Strife](<https://www.youtube.com/watch?v=LLys1Vi3aF4&t=3069s>)
- [Atlas de terrain · vue 3D à consulter](<https://foreverchanges.pro/map/alterac-valley>)
