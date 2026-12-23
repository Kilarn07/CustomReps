-- Exemple de fichier d'import pour l'addon CustomReps (Réputations Perso)
--
-- Pour importer votre propre réputation prédéfinie :
--   1. Copiez ce fichier dans le dossier Imports et renommez-le
--      (par exemple : Imports\Ma-Guilde.lua)
--   2. Modifiez uniquement le texte entre les doubles crochets [[ ]]
--   3. Ajoutez une ligne à la fin du fichier CustomReps.toc :
--          Imports\Ma-Guilde.lua
--   4. En jeu : /reload, puis bouton « Importer une réputation »
--
-- Syntaxe du texte (entre les crochets) :
--   Nom: <nom de la réputation>            (obligatoire, première ligne)
--   Valeur: <nombre>                       (optionnel, défaut 0, entre -42000 et 42000)
--   Description:                           (optionnel, texte libre sur plusieurs lignes)
--   Quêtes:                                (optionnel, liste de quêtes)
--     - Titre: <titre de la quête>
--       Récompense: <nombre>               (points de réputation gagnés)
--       Description: <texte>
--       Conditions: <texte>
--
-- Chaque fichier importe UNE seule réputation.

CustomRepsImports = CustomRepsImports or {}
table.insert(CustomRepsImports, [[
Nom: La Ligue des Explorateurs (test)
Valeur: 3000
Description:
La Ligue des explorateurs est une organisation civile dédiée initialement à la recherche des origines de la race Naine. Explorant tous les recoins d'Azeroth à la recherche d'artefacts sur leur passé, ils ont amassé une des plus grandes bases d'informations sur l'Histoire, les peuples et les cultures d'Azeroth. Menés par Brann Barbe-de-bronze, ces archéologues portent la tâche de réunir autant d'informations que possibles sur le monde dans l'espoir de trouver des indices que les Titans auraient laissé pour guider leur progéniture dans le droit chemin.
Quêtes:
- Titre: La salle des Thanes
  Récompense: 500
  Description: La Ligue des Explorateurs soupçonne que la salle des Thanes renferme des stèles gravées racontant l'histoire oubliée des dynasties naines de Forgefer et de leur lien avec les titans. Nous avons besoin d'un aventurier assez téméraire pour transcrire ces inscriptions.
  Conditions: Relever trois estampages de stèles runiques dans la salle des Thanes et les rapporter à l'archiviste de la Ligue.
- Titre: Ruines de Lordaeron
  Récompense: 500
  Description: Avant sa chute, la capitale de Lordaeron abritait des archives royales contenant les cartes les plus anciennes du continent. La Ligue souhaite savoir si des documents ont survécu sous terre, malgré les Réprouvés.
  Conditions: Récupérer cinq reliques de parchemin scellé dans les tréfonds des ruines et prouver leur authenticité en rapportant également un sceau royal intact.
- Titre: Cavernes des lamentations
  Récompense: 500
  Description: Des rumeurs évoquent des cristaux de résonance enfouis dans les Cavernes des lamentations, capables d'enregistrer des sons anciens. La Ligue voudrait en analyser un pour comprendre les rites des premiers occupants des terres.
  Conditions: Extraire un cristal de résonance intact, échapper aux araignées géantes et le livrer en un seul morceau.
- Titre: Mortemines
  Récompense: 500
  Description: La Ligue s'intéresse depuis longtemps aux plans d'ingénierie des Defias, dispersés dans les Mortemines depuis la mort d'Edwin VanCleef. Ces plans éclaireraient notre propre corps de sapeurs.
  Conditions: Récupérer le plan de construction du Shredder, vaincre le gardien qui veille sur les chantiers et ramener le document sans l'ouvrir (les encres de Defias sont réputées toxiques).
  - Titre: Donjon d'Ombrecroc
  Récompense: 500
  Description: Cette forteresse ogre cache des tablettes de pierre rapportées de Nagrand par les anciens chefs de clan. La Ligue soupçonne qu'elles décrivent des portals oubliés. Nous devons les authentifier.
  Conditions: Récupérer deux tablettes ogres intactes dans les cellules profondes du donjon et attester leur provenance en ramenant aussi un brandon de chef de guerre non consumé.
  - Titre: Profondeurs de Brassenoire
  Récompense: 500
  Description: Les cryptes de Brassenoire abritent des espèces de champignons et de silithides inconnues du reste d'Azeroth. La Ligue des Explorateurs a besoin de spécimens pour son herbier vivant.
  Conditions: Récolter un échantillon de spores luminescentes, une carapace de scarabée intacte et une fiole d'eau de la crypte la plus profonde, sans contaminer les échantillons entre eux.
  - Titre: Prison de Stormwind
  Récompense: 1000
  Description: Les murs de la Prison de Stormwind portent des gravures laissées par des prisonniers depuis des générations, dont certains auraient voyagé très loin. La Ligue veut les inventorier avant une rénovation.
  Conditions: Copier dix gravures de murs sans omettre la cellule dite « du vieux marin », et recueillir le témoignage d'un détenu affirmant avoir vu un portail. Toute falsification entraîne l'exclusion de l'expédition.
  - Titre: Excavations : Les Paluns
  Récompense: 1000
  Description: Les rapports initiaux des membres de la Ligue présents à l'Excavation des Paluns mentionnaient des reliques de l'ère des Titans ! Mais depuis plusieurs semaines, plus aucune information ne remonte des excavateurs. Retrouvez le camp de la Ligue et profitez-en pour ramener les trouvailles des explorateurs.
  Conditions: Retrouver le camp de la Ligue des Explorateurs dans les excavations et rapportez toutes les reliques que vous trouvez sur place. Il se peut que certaines reliques aient été éparpillées par les créatures des marais, fouillez les alentours avant de revenir pour ne rien oublier sur place !
  - Titre: Cité de Dalaran
  Récompense: 1000
  Description: Le bouclier de la Cité de Dalaran a disparu. Cela tombe bien, car le Kirin Tor avait empruné à la Ligue plusieurs ouvrages qu'ils n'ont jamais rendu ! Rendez-vous à Dalaran et retrouvez les ouvrages de la Ligue, en espérant qu'ils soient encore en bon état...
  Conditions: Retrouvez "Histoire de la magie chamanique naine", "La magie élémentaire des Sombrefers" et "La voie de la Lumière souterraine". Pendant que vous y êtes, si vous trouvez des ouvrages abandonnés qui intéresseraient la Ligue, personne ne vous en voudra... 
  - Titre: Kraal de Tranchebauge
  Récompense: 1000
  Description: Les quilgores marquent leurs totems de symboles que personne n'a jamais déchiffrés. La Ligue pense qu'ils racontent la migration des tribus depuis Kalimdor.
  Conditions: Fabriquer trois moulages de totems quilgorens en plâtre de qualité, sans alerter le kraal entier, et les rapporter au laboratoire de la Ligue.
  - Titre: Gnomeragan
  Récompense: 1000
  Description: Gnomeragan est une mine de prototypes abandonnés : mécaniques à vapeur, schémas de golems, outils inédits. La Ligue souhaite documenter cette ingénierie avant la contamination radiologique ne la détruisse.
  Conditions: Récupérer cinq schémas d'ingénierie gnomes, un rotor de vibromètre intact et prouver le passage au cœur du donjon en ramenant un badge d'ingénieur en chef scellé.
  - Titre: Cimetière écarlate
  Récompense: 500
  Description: La Ligue s'intéresse aux rituels funéraires de la Croisade écarlate : leurs sceaux funéraires auraient des propriétés d'enchantement inconnues. Le cimetière en regorge, mais les morts y veillent.
  Conditions: Récolter cinq sceaux funéraires écarlates, un gant de prêtre consacré et effectuer un rituel de nettoyage sur chacun avant la livraison à l'archiviste.
  - Titre: Bibliothèque écarlate
  Récompense: 500
  Description: La bibliothèque de la Croisade contiendrait un exemplaire unique d'un traité sur les ténèbres, écrit avant l'ouverture du portail des ténèbres. La Ligue veut le comparer à nos propres archives interdites.
  Conditions: Récupérer le traité, le relire entièrement sans le déchirer et le rapporter en un seul morceau, avec une transcription intégrale signée par deux témoins de la'expédition.
  - Titre: Armurerie Écarlate
  Récompense: 500
  Description: L'armurerie écarlate forge des armes bénies aux techniques de soudure perdues depuis la destruction du royaume. La Ligue souhaite documenter ces techniques pour son propre atelier.
  Conditions: Récupérer un moule de lame consacré, trois barres de fonte bénie et le livre de forge ouvert par le maître forgeron. Chaque pièce doit être accompagnée d'un certificat de fabrication écarlate.
  - Titre: Cathédrale Écarlate
  Récompense: 500
  Description: Les vitraux de la cathédrale écarlate racontent l'histoire de la Croisade vue par ses membres, un témoignage rare d'un ordre radicalisé.
  Conditions: Dessiner huit vitraux avec une précision suffisante pour reconnaissance des couleurs, et rapporter un missel de consécration intact. Un dessin flou sera refusé au dépôt.
  - Titre: La cité Submergée
  Récompense: 1000
  Description: Dans la vallée de Strangleronce, la cité submergée est une antique cité troll citée par de nombreux parchemins retrouvés par la Ligue des Explorateurs au fil de ses excavations. Parmi ses trésors se trouveraient des perles élémentaires ayant servi de catalyseurs magiques aux chamans trolls.
  Conditions: Récupérer une dizaine de perles élémentaires de la cité submergée. Les perles doivent être en parfait état, sans fissure. Retrouver aussi sur place le parchemin de Tan'Rupir, un haut prêtre troll connu pour sa maîtrise des perles.
  - Titre: Souilles de Tranchebauge
  Récompense: 1000
  Description: Les Souilles de Tranchebauge cachent des plantes médicinales uniques, exploitables seulement dans un état de putréfaction contrôlé. La Ligue a besoin d'un échantillonnage rigoureux pour ses alchimistes.
  Conditions: Récolter un lot de dix champignons cartilagineux, trois fleurs de putréfaction et une fiole de sève noire, en respectant les protocoles de conservation du kit d'expédition.
  - Titre: Bastion Krol'dok
  Récompense: 1000
  Description: La culture ogre a longtemps été méprisée, jusqu'à l'ouverture d'un secteur dédié à leur histoire au sein de la Ligue. Le Bastion Krol'dok doit contenir des quantités d'objets du quotidien qui peuvent intéresser la Ligue. Prenez un grand sac et embarquez tout ce que vous pouvez !
  Conditions: Ramenez au moins 10 kg d'objets divers et variés du Bastion Krol'dok. Chaque objet doit être unique et être clairement utilisé par les ogres. Précisez les conditions dans lesquelles vous avez trouver ces objets afin de faciliter les recherches de la Ligue.
  - Titre: Uldman
  Récompense: 1000
  Description: Uldaman est le joyau de nos recherches : un complexe titanesque intouché. La Ligue y a perdu une tablette lors d'une expédition précédente. Elle contient les clés de la langue des créateurs.
  Conditions: Retrouver la tablette de Modgud dans les salles profondes et la ramener intacte. Toute fissure nouvelle la rend inutilisable pour nos érudits.
  - Titre: Zul'Farrak
  Récompense: 1000
  Description: Zul'Farrak abrite des idoles ornées de motifs inconnus des autres tribus trolls. La Ligue souhaite les cataloguer pour son grand répertoire des cultures troll.
  Conditions: Récupérer cinq idoles intactes, transcrire les symboles de la grande pyramide et esquiver la plate-forme du sacrifice sans se faire sacrifier. Une idole cassée est refusée.
  - Titre: Maraudon
  Récompense: 1500
  Description: Maraudon présente une flore sans équivalent, nourrie par des énergies élémentaires. La Ligue s'y intéresse depuis que nos botanistes y ont repéré une plante qui n'existe nulle part ailleurs.
  Conditions: Récolter une plante céleste intacte avec ses racines, un échantillon de terre enchantée et survivre au passage des ravins. Les racines coupées ne permettent plus la mise en culture.
  - Titre: Prison d'Alcaz
  Récompense: 1500
  Description: La prison d'Alcaz est entourée de mystère : qui y a été enfermé, et pourquoi une forteresse si éloignée ? La Ligue veut y découvrir des documents d'incarcération.
  Conditions: Récupérer trois registres de prison, un sceau de gardien intact et survivre au retour sans être repéré. Les registres illisibles à cause de l'humidité seront refusés.
  - Titre: Temple englouti
  Récompense: 1500
  Description: Le Temple Englouti est un site majeur pour l'étude du culte d'Atal'Hakkar. La Ligue veut récupérer des disques d'offrande avant qu'une expédition concurrente n'y accède.
  Conditions: Récupérer trois disques d'offrande, un totem de serpent d'eau et documenter les fresques du temple central. Un disque tombé dans les eaux profondes est perdu pour la science.
  - Titre: Profondeurs de Rochenoire
  Récompense: 1500
  Description: Les Profondeurs de Rochenoire contiennent des filières de minerai rare que la Ligue souhaite cartographier pour l'Alliance. La Forge des flammes y est particulièrement riche.
  Conditions: Cartographier trois galeries avec précision, récolter cinq échantillons de minerai marqué et rapporter un outil de forgeron forgé dans la Forge des flammes. Les cartes approximatives ne sont pas retenues.
  - Titre: Haches-Tripes (est)
  Récompense: 1500
  Description: L'aile est d'Haches-Tripes abrite des tablettes gravées par les chamanes ogres, dont certains mots ressemblent à de l'ogron ancien. La Ligue veut les comparer à ses autres transcriptions.
  Conditions: Rapporter quatre estampages de tablettes chamaniques et un fétiche de chamane intact. Sans les estampages, le fétiche reste un simple objet de collection.
    - Titre: Haches-Tripes (ouest)
  Récompense: 1500
  Description: L'aile ouest d'Haches-Tripes abrite des créatures que la Ligue n'a jamais cataloguées. Nos naturalistes attendent des esquisses détaillées et des restes exploitables.
  Conditions: Produire six esquisses de créatures différentes, rapporter une mâchoire intacte et un échantillon de sang conservé dans le kit d'expédition. Une créature sans nom ne compte pas : nommez-les.
  - Titre: Haches-Tripes (nord)
  Récompense: 1500 
  Description: Le trône du roi ogre du nord d'Haches-Tripes serait orné d'une couronne d'inspiration titanique. La Ligue soupçonne que les rois ogres se sont approprié des regalia plus anciens.
  Conditions: Rapporter la couronne du roi, un sceptre de couronnement et un relevé complet du trône royal. La couronne doit être entière : les joyaux arrachés sont refusés.
  - Titre: Repaire des Noiregueules
  Récompense: 1500
  Description: Les Noiregueules auraient pillé des artefacts humains dans toute la région et les auraient accumulés dans leur repaire. La Ligue veut récupérer ce qui appartient à des familles de l'Alliance.
  Conditions: Récupérer trois objets authentifiés comme pillés (médaillon, bague, coffret), un manifeste de butin et prouver leur origine par les poinçons gravés dessus.
  - Titre: Bas du Pic de Rochenoire
  Récompense: 1500
  Description: Au bas du pic Rochenoire s'accumulent des scories issues de la forge de Nefarian : des alliages que nos métallurgistes n'ont jamais analysés. La Ligue veut des échantillons.
  Conditions: Rapporter sept échantillons de scories différentes, un lingot d'alliage noir et le croquis du four de forge où ils ont été produits. Les échantillons mélangés sont inexploitables.
  - Titre: Stratholme (Porte principale)
  Récompense: 1500
  Description: Les cloches de la cathédrale de Stratholme ont sonné pendant le grand incendie et contiennent peut-être des inscriptions du clergé d'avant la chute. La Ligue veut les documenter.
  Conditions: Relever les inscriptions des trois cloches principales et rapporter un amuleton de clergé intact.
  - Titre: Stratholme (Porte de service) 
  Récompense: 1500
  Description: Les égouts accessibles par la porte de service auraient servi de cache aux résistants pendant la chute de la ville. La Ligue espère y trouver des journaux de bord et des effets personnels.
  Conditions: Récupérer deux journaux de bord, une bague de résistant identifiable et une bouteille de courrier scellée. Les journaux brûlés ne sont pas exploitables, mais rapportez-les quand même : nos restaurateurs essaieront.
  - Titre: Scholomance
  Récompense: 1500
  Description: La Scholomance est un gisement unique de grimoires interdits, que la Ligue veut confisquer et étudier pour comprendre comment la peste a été conçue. Certains volumes sont irremplaçables.
  Conditions: Récupérer cinq grimoires scellés, un cahier de laboratoire de Kel'Thuzad si vous le trouvez, et prouver que les grimoires ont été désenchantés avant le transport. Un grimoire vivant ne franchira pas la porte de la Ligue.
  - Titre: La Terrasse du Façonneur
  Récompense: 1500
  Description: La terrasse du Façonneur serait un atelier de création laissé par les créateurs eux-mêmes. La Ligue veut y relever les instruments restés en place et leurs supports d'inscription.
  Conditions: Réaliser trois relevés d'instruments avec croquis cotés, rapporter un fragment de marteau de façonnage et documenter l'ordre dans lequel les instruments sont disposés. Le relevé de disposition est aussi important que les instruments.
  - Titre: Sommet du Pic Rochenoire
  Récompense: 1500
  Description: Au sommet du pic Rochenoire règne Nefarian, dont les expériences ont laissé des traces que la Ligue veut étudier : écailles altérées, œufs modifiés, instruments de vivisection draconique.
  Conditions: Rapporter une écaille altérée, un fragment de coquille d'œuf et un instrument de laboratoire de Nefarian, ainsi qu'un dessin de la salle du trône. 
]])