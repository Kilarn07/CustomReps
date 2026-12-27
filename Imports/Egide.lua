-- Fichier d'import pour l'addon CustomRep
--
-- Réputation : Égide — coalition de héros volontaires de l'Alliance.
-- Pour l'importer en jeu : /reload, puis bouton « Importer une réputation ».

CustomRepsImports = CustomRepsImports or {}
table.insert(CustomRepsImports, [[
Nom: Égide
Description:
L'Égide est une coalition de héros volontaires prêts à se battre pour les valeurs de l'Alliance, en coopération avec les forces armées régulières de Hurlevent, Forgefer et Darnassus.
Les missions de l'Égide se recoupent avec celles de l'armée :
- défendre les bastions de l'Alliance en Azeroth,
- consolider les positions de l'Alliance dans les territoires contestées,
- renforcer les relations de l'Alliance avec les factions non affiliées,
- réduire le potentiel offensif des menaces diverses et variées qui visent l'Alliance.
L'Égide est une entité constitutive des armées de l'Alliance. Lancée sur l'initiative du Paladin Bolvar Fordragon, son commandement est assuré par un intendant.
Quêtes:
- Titre: Plaines de Tirisfal - Forteresse de Bandarion
  Récompense: 1000
  Description: La Forteresse de Bandarion est une place forte tenue par les Réprouvés. Elle forme notamment les paladins de la Horde, qui sont considérés comme des abominations pour la prêtrise de Hurlevent. Les paladins de Bandarion refusèrent de rejoindre l’Aube d’Argent pour rester indépendants et notamment servir la Horde. Ils soutiennent indirectement les assauts sur les positions du Kirin Tor ainsi que sur les forces humaines encore présentes dans les plaines de Tirisfal.
  Conditions: Mener un assaut contre la Forteresse de Bandarion et affronter Danitha Morr, la meneuse des paladins de Bandarion.
- Titre: Plaines de Tirisfal - Le Glas
  Récompense: 1000
  Description: Le Glas est un petit village à l’Ouest des plaines de Tirisfal. De manière régulière, sa crypte relève des morts vivants libérés de l’influence du Roi Liche, ce qui en fait le berceau principal des Réprouvés. À la sortie de la crypte, le village a été occupé par divers formateurs dont le rôle est d’assurer la survie de ces nouveaux mort-vivants avant de les envoyer promettre allégeance à la Dame Noire. Le Glas est responsable directement des assauts sur le Kirin Tor et les fermes humaines de Tirisfal.
  Conditions: Mener un assaut sur Le Glas, affronter les formateurs des Réprouvés, l’exécuteur Arren et purifier la crypte.
- Titre: Plaines de Tirisfal - Brie
  Récompense: 1000
  Description: Brie est un ancien village du royaume de Lordaeron, l’un des premiers lieux infectés par la Peste du Fléau. Les Réprouvés ont depuis pris possession des lieux et, ironiquement, developpe une « nouvelle Peste » dont l’objectif est incertain. Entre autre, un quai à zeppelins se trouve à Brie, permettant des échanges commerciaux avec la Horde présente à Kalimdor. L’Alliance ne peut tolérer le developpement d’une nouvelle peste et son expot vers Kalimdor.
  Conditions: Mener un assaut sur Brie, affronter la société royale des apothicaires, le magistrat Sevren et perturber le fonctionnement des zeppelins de la Horde.
- Titre: Plaines de Tirisfal - Fossoyeuse
  Récompense: 5000
  Description: Fossoyeuse a été construite sur les ruines de l'ancienne capitale du royaume de Lordaeron. Aujourd'hui, elle est le bastion des Réprouvés et est dirigée par Sylvanas Windrunner. Dans ses cercles, la société royale des apothicaires mène ses expériences horribles et renforce la puissance militaire de la Horde. Sa position centrale dans le nord des Royaumes de l’Est pèse sur le développement des communautés de l’Alliance et sur la reconstruction de la cite des mages du Kirin Tor, Dalaran.
  Conditions: Monter une armée, mener un assaut sur Fossoyeuse et affronter Sylvanas Windrunner.
- Titre: La Forêt des Pins Argentés - Le Sépulcre
  Récompense: 1000
  Description: Le Sépulcre est un ancien cimetière de Lordaeron dont les Réprouvés ont pris possession à la fin de la Troisième Guerre. Depuis le Sépulcre, ils menent leurs opérations dans la Forêt des Pins Argentés et notamment contre le Moulin de l’Ambre qui approvisionnent et contribuent à la reconstruction de Dalaran. La région est fortement contesté entre les forces du Kirin Tor et celles des Réprouvés.
  Conditions: Mener un assaut sur le Sépulcre, affronter le grand exécuteur Hadrec et retrouver dans ses cryptes les artefacts magiques volés du Kirin Tor.
- Titre: Les contreforts de Hautebrande - Moulin de Tarren
  Récompense: 1000
  Description: Le Moulin-de-Tarren est une ville ayant appartenu à la famille Barov, de riches propriétaires de Lordaeron. Depuis la Troisième Guerre, le Moulin-de-Tarren est détenu par les Réprouvés. Régulièrement, des affrontements ont lieu avec la milice de Austrivage, à quelques lieux de là, ainsi que les fermiers des champs de Hautebrande. Le Moulin-de-Tarren est une nuisance pour l’Alliance dans la région.
  Conditions: Mener un assaut sur le Moulin-de-Tarren, affronter la grande exécutrice Darthalia et bruler les céréales volées aux champs de Hautebrande.
- Titre: Hinterlands - Le village des Vengebroches
  Récompense: 1000
  Description: Le village des Vengebroches est le campement de la tribu éponyme, dernière tribu troll encore alliée avec la Horde. S'ils sont en infériorité numérique face aux autres tribus trolls de la région, ils restent néanmoins une nuisance pour les nains Wildhammer et les griffons qu'ils élèvent au service de l’Alliance.
  Conditions: Mener un assaut sur le village des Vengebroches, affronter l’ancien des Vengebroches et récupérer les oeufs volés des griffons Wildhammer.
- Titre: Les Hautes Terres d’Arathi - Trépas-d’Orgrim
  Récompense: 1000
  Description: Le Trépas-d’Orgrim était un ancien camp d’entrainement de l’Alliance avant qu'il soit anéanti par Thrall et ses orcs. Depuis, il s’agit du dernier bastion des orcs dans le nord des Royaumes de l’Est. Les rapports de l’Alliance mentionnent que la société royale des apothicaires de Fossoyeuse y développe sa nouvelle Peste pour l’essayer sur les humains de la région. Une situation inacceptable pour le refuge de l’Ornière.
  Conditions: Mener un assaut sur le Trépas-d’Orgrim, affronter Drum Fel et brûler les recherches des Réprouvés.
- Titre: Rives Claires - Rog’Mar
  Récompense: 1000
  Description: Rog’Mar est un avant poste hautement fortifié de la horde à Rives Claires. En conflit permanent avec Fort Lointain, les orcs de Rog’Mar menacent les fermes et les postes de la Confrérie du Cheval qui peine à survivre dans la région. La Confrérie du Cheval n’est pas officiellement dans l’Alliance, mais tout support contre Rog’Mar sera apprécié par les humains de la région.
  Conditions: Mener un assaut sur Rog’Mar, affronter les troupes orcs et ramener des caisses de ravitaillements volés à Fort Lointain.
- Titre: Marais des Chagrins - Stonard
  Récompense: 1000
  Description: Stonard est un avant poste isolé des orcs dans le Marais des Chagrins. Établi par la Horde lors de la Première Guerre, Stonard a une position stratégique pour la maîtrise des routes menant vers la Porte des Ténèbres et notamment la forteresse de l’Alliance, Rempart du Néant. De nombreux convois de ravitaillement passant par les marécages sont ainsi pillés par les orcs. Au nord du Marais, les draeneis ayant fui Draenor et l’esclavage de la Horde survivent tant bien que mal, la peur au ventre lorsqu'une sentinelle orc passe non loin de leur camp.
  Conditions: Mener un assaut sur Stonard, affronter le commandant d’ordonnance Ruag et libérer les éventuels Draeneis emprisonnés.
- Titre: Vallée de Strangleronce - Campement Grom’Gol
  Récompense: 1000
  Description: Le campement Grom’Gol est un poste orc fortifié dans la vallée de Strangleronce, dont la position est imprenable, tant sur la côte que sur la vallée toute entière. Le campement est aussi un point de convergence des zeppelins de Fossoyeuse et d’Orgrimmar, le rendant d'autant plus vital pour la Horde. Sans le campement Grom’Gol, la Horde n’a aucun accès sur la mer interieure dans les Royaumes de l’Est.
  Conditions: Mener un assaut sur le campement Grom’Gol, affronter le commandeur Aggro'gosh et perturber les routes logistiques de la Horde.
]])
