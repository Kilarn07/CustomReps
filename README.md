<p align="center">
  <img src="docs/logo.png" alt="CustomRep" width="720"/>
</p>

# CustomReps — Réputations Perso

Addon WoW (Mainline 12.x) de gestion de **réputations personnalisées** : 
- Créer une réputation de votre choix (une faction qui existe en jeu mais qui n'a pas de réputation, une faction de votre invention, une guilde, un PNJ...)
- Associer des quêtes RP à cette réputation, en décrivant simplement une description de la quête, une condition de succès et un montant de points de réputation gagnés.

![Version](https://img.shields.io/badge/version-1.2.1-blue) ![Interface](https://img.shields.io/badge/Interface-120105-orange)

## Fonctionnalités

- **Fenêtre unique « CustomRep »** : liste de vos réputations avec barres de progression et paliers officiels (Haïe → Exaltée), réordonnancement par flèches ▲▼.
- **Réputations par personnage** : chaque personnage du compte possède ses propres réputations, quêtes et positions de fenêtres. Un nouveau personnage démarre avec l'addon vierge.
- **Création et édition** : nom, description multi-lignes et valeur actuelle (-42 000 à +42 000), accès par clic droit sur une barre → *Editer*.
- **Journal de quêtes** : par réputation, avec onglets *En cours / Terminées*. Chaque quête validée rapporte des points de réputation (annonce dans le chat).
- **Import de réputations prédéfinies** : partagez vos factions grâce à des fichiers `.lua` simples, avec fenêtre de prévisualisation avant import.
- **Bouton minimap** : cliquer pour ouvrir/fermer, glisser pour le déplacer, halo bleuté au survol.

## Captures d'écran

**Fenêtre principale et fiche détaillée d'une réputation**

![Fenêtre principale et fiche de réputation](docs/fiche-reputation.png)

**Journal de quêtes et formulaire de création**

![Journal de quêtes et création de quête](docs/journal-quetes.png)

**Détail d'une quête**

![Détail d'une quête](docs/detail-quete.png)

## Installation

1. Copiez le dossier `CustomReps` dans `Interface\AddOns\` de votre client :
   ```
   .../Interface/AddOns/CustomReps/
   ├── CustomReps.lua
   ├── CustomReps.toc
   ├── Imports/
   │   └── Exemple-Guilde-des-Marchands.lua
   └── Media/
       ├── Logo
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
- **Clic droit** sur une réputation : détails, description, édition et suppression.
- **Icône de livre** sur une ligne : ouvre le journal de quêtes de la réputation.

## Importer une réputation

Un fichier `.lua` par réputation dans le dossier `Imports/` (voir l'exemple fourni) :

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
