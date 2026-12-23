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
Nom: Guilde des Marchands
Valeur: 1200
Description:
Marchande itinérante, elle achète tout et revend plus cher.
Ses quêtes font le tour des continents.
Quêtes:
- Titre: Livrer 10 caisses de thé
  Récompense: 150
  Description: Apporter les caisses au comptoir de la guilde.
  Conditions: Parler au maître de guilde, récupérer les caisses au port.
- Titre: Retrouver le carnet volé
  Récompense: 300
  Description: Le carnet des comptes a disparu.
  Conditions: Interroger trois témoins à Hurlevent.
]])
