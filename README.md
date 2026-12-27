<p align="center">
  <img src="docs/logo.png" alt="CustomRep" width="720"/>
</p>

# CustomRep

Addon WoW (WoW Forever, interface 16001) de gestion de **réputations personnalisées** : 
- Créer une réputation de votre choix (une faction qui existe en jeu mais qui n'a pas de réputation, une faction de votre invention, une guilde, un PNJ...)
- Associer des quêtes RP à cette réputation, en décrivant simplement une description de la quête, une condition de succès et un montant de points de réputation gagnés.

![Version](https://img.shields.io/badge/version-2.0.0-blue) ![Interface](https://img.shields.io/badge/Interface-16001-orange)

## Fonctionnalités

- **Fenêtre unique à deux volets** (80 % de l'écran) : à gauche la liste des réputations avec barres de progression et paliers officiels (Haïe → Exaltée) et réordonnancement ▲▼ ; à droite une page contextuelle (accueil, création, import, fiche, journal de quêtes, détail et édition de quête).
- **Réputations par personnage** : chaque personnage du compte possède ses propres réputations, quêtes et position de fenêtre. Un nouveau personnage démarre avec l'addon vierge.
- **Création guidée** : nom, description multi-lignes et palier de départ (la valeur initiale est fixée au minimum du palier choisi).
- **Journal de quêtes** : par réputation, avec onglets *En cours / Terminées*. Chaque quête validée rapporte des points de réputation (annonce dans le chat).
- **Import de réputations prédéfinies** : partagez vos factions grâce à des fichiers `.lua` simples, avec liste de prévisualisation avant import.
- **Bouton minimap** : cliquer pour ouvrir/fermer, glisser pour le déplacer, halo bleuté au survol.

## Captures d'écran

**Fenêtre principale — volet gauche (liste) et page d'accueil**

![Fenêtre principale et page d'accueil](screenshots/accueil.png)

**Fiche d'une réputation — barre de progression, quêtes terminées, description**

![Fiche d'une réputation](screenshots/fiche-reputation.png)

**Journal de quêtes — onglets En cours / Terminées et gains de réputation**

![Journal de quêtes](screenshots/journal-quetes.png)

**Détail d'une quête — statut, description, conditions, récompense**

![Détail d'une quête](screenshots/detail-quete.png)

## Installation

1. Copiez le dossier `CustomReps` dans `Interface\AddOns\` de votre client :
   ```
   .../Interface/AddOns/CustomReps/
   ├── CustomReps.toc
   ├── Core.lua          (base de données, commandes, logique)
   ├── Imports.lua       (lecture des réputations importées)
   ├── Main.lua          (fenêtre, volet gauche, bouton minimap)
   ├── Pages.lua         (pages du volet droit)
   ├── Imports/
   │   ├── Exemple-Guilde-des-Marchands.lua
   │   ├── Ligue_des_explorateurs.lua
   │   └── Egide.lua
   └── Media/
       ├── Logo
       ├── Logo_Accueil.tga
       └── Logo_low_pixel_bg
   ```
2. Relancez le jeu ou tapez `/reload`.

## Utilisation

| Action | Effet |
|---|---|
| `/crep` | Ouvre/ferme la fenêtre principale |
| `/crep add <nom>` | Crée une réputation |
| `/crep remove <nom>` | Supprime une réputation (confirmation ; les quêtes associées sont supprimées avec) |
| `/crep list` | Liste vos réputations |
| `/crep help` | Aide |

- **Clic gauche** sur la barre de la minimap : ouvrir/fermer la fenêtre — **glisser** pour la déplacer.
- **Volet gauche** : clic gauche sur une réputation → journal de quêtes ; clic droit → fiche détaillée.
- **Page d'accueil** (volet droit) : création et import de réputations.
- **Fiche d'une réputation** : barre de progression, compteur de quêtes X/Y, description, édition et suppression.
- **Détail d'une quête** : statut, description, conditions, récompense ; boutons *Editer*, *Supprimer* et *Quête terminée* (clic droit sur la quête dans le journal = édition directe).

## Importer une réputation

Un fichier `.lua` par réputation dans le dossier `Imports/` (trois exemples fournis) :

```lua
CustomRepsImports = CustomRepsImports or {}
table.insert(CustomRepsImports, [[
Nom: Compagnie des Voyageurs
Valeur: 800
Description:
Caravane de marcheurs qui fait le tour des royaumes.
Quêtes:
- Titre: Escorter la caravane
  Récompense: 200
  Description: Protéger la caravane jusqu'à la prochaine auberge.
  Conditions: Être présent au départ de Hurlevent.
]])
```

Puis ajoutez une ligne à la fin de `CustomReps.toc` :

```
Imports\Ma-Guilde.lua
```

En jeu : `/reload`, bouton **« Importer une réputation »**, sélectionnez la réputation et confirmez.

## Données sauvegardées

Les données sont stockées par personnage dans `CustomRepsDB` (WTF) : réputations, quêtes, ordre d'affichage et positions des fenêtres. La migration depuis les anciennes versions (base unique) est automatique au premier chargement.

## Licence

Voir [LICENSE](LICENSE).
