# Guide utilisateur de hdCLEANER

Version 1.9.6, macOS 14 Sonoma ou plus récent. Interface en français, anglais, espagnol et italien, selon la langue du Mac (anglais sinon).

hdCLEANER est un nettoyeur de disque : il montre ce que chaque catégorie libérerait et ne supprime que ce que vous avez coché et confirmé.

## Installation

1. Téléchargez la [dernière version notarisée](https://github.com/starbudweiser/hdCLEANER/releases/latest).
2. Décompressez-la et placez `hdCLEANER.app` dans Applications.
3. Ouvrez l'appli et cliquez « Tout analyser ».

Si une catégorie affiche un cadenas, ouvrez Réglages Système > Confidentialité et sécurité > Accès complet au disque, ajoutez hdCLEANER, puis relancez l'analyse.

![Écran Aperçu](img/apercu-fr.png)

## Nettoyer

![Écran Nettoyage](img/nettoyage-fr.png)

Les 19 catégories sont à gauche avec leur taille, le détail à droite. La loupe montre un élément dans le Finder, l'œil barré l'exclut. « Nettoyer » ouvre une confirmation qui dit ce qui sera effacé, ce qui ira à la Corbeille et ce qui demande le mot de passe.

Après une analyse, seuls sont cochés les caches d'applis, de navigateurs, de photos iOS et de Musique, et les journaux d'applis. Les éléments d'une appli ouverte sont signalés et restent décochés.

| Catégories | Sort |
| --- | --- |
| Caches d'applis, de navigateurs, de développement, photos iOS, Musique, journaux d'applis, mises à jour iOS, Corbeille | supprimés directement |
| Téléchargements, pièces jointes de Mail, gros fichiers, restes d'applis désinstallées, sauvegardes iPhone et iPad, paquets d'installation, captures d'écran | mis à la Corbeille |
| Caches système, journaux système, langues inutilisées, installeurs de macOS | mot de passe administrateur |
| Instantanés Time Machine locaux | mot de passe ; taille non communiquée par macOS |

Pour les navigateurs, seuls les caches sont concernés (ni historique, ni cookies, ni mots de passe). Les caches d'Apple et des modèles d'IA sont laissés de côté. Retirer des langues modifie des applis, dont la signature peut devenir invalide.

## Désinstaller une appli

Dans « Applications », choisissez une appli ou glissez-en une dans la fenêtre. Ses préférences, caches, conteneurs et services de démarrage sont listés. Décochez ce que vous gardez puis cliquez « Désinstaller ». L'appli doit être fermée.

![Applications](img/applications-fr.png)

Depuis la barre des menus, « Désinstaller une application… » ouvre une petite boîte où déposer l'icône.

<img src="img/boite-fr.png" width="420" alt="Boîte de désinstallation">

## Doublons et rangement

« Doublons » : choisissez un dossier et une taille minimale, puis « Chercher ». Les fichiers au contenu identique sont regroupés, un exemplaire de chaque groupe est toujours gardé, les autres vont à la Corbeille. Les applis, les bibliothèques Photos et le dossier Library sont ignorés.

![Doublons](img/doublons-fr.png)

« Rangement » : les fichiers en vrac d'un dossier (Téléchargements par défaut) sont triés en un sous-dossier par type. Rien n'est écrasé, les sous-dossiers ne bougent pas, les fichiers très récents ou en cours de téléchargement restent, et le rangement s'annule.

![Rangement](img/rangement-fr.png)

## Analyser

### Carte

Choisissez un dossier ou un volume, cliquez « Cartographier ». La surface des rectangles suit la taille. Un double clic ouvre un dossier.

![Carte](img/carte-fr.png)

### Chronologie

L'espace libre est relevé toutes les 30 minutes et les dossiers une fois par jour, tant que l'appli tourne. La courbe montre la tendance, « Ce qui a grossi » nomme les dossiers responsables, et une notification prévient si le disque se remplit anormalement vite.

![Chronologie](img/chronologie-fr.png)

### Sécurité

Antivirus YARA alimenté par les règles XProtect d'Apple. « Analyse rapide » regarde les éléments de démarrage, Applications et Téléchargements ; « Analyser un dossier… » prend n'importe quel dossier. La protection en temps réel met en quarantaine un élément de démarrage suspect dès son apparition. La quarantaine permet de restaurer ou de supprimer.

![Sécurité](img/securite-fr.png)

## Outils

### Entretien

Vider le cache DNS, reconstruire l'index Spotlight ou la base Launch Services, lancer les scripts périodiques, réparer les permissions du dossier personnel, vérifier le disque de démarrage. Certaines tâches demandent le mot de passe.

![Entretien](img/entretien-fr.png)

### Permissions

« Réparer les accès » débloque les fichiers qu'on ne peut plus supprimer ou modifier après une copie. « Analyser les problèmes » montre ce qui bloque avant tout changement. La réparation vous rend propriétaire, retire les cadenas et les ACL et donne lecture et écriture. Le mode « Avancé » règle flags, droits, propriétaire et attributs, avec un aperçu. Les dossiers système sont refusés.

![Permissions](img/permissions-fr.png)

### Invisibles

Recherche des `.DS_Store`, fichiers `._`, dossiers `__MACOSX`, `.TemporaryItems` et dossiers système d'un volume. Les icônes personnalisées sont conservées. La « Surveillance » supprime les nouveaux `.DS_Store`, `._` et `__MACOSX` dès leur apparition, tant que l'appli tourne.

![Invisibles](img/invisibles-fr.png)

### Corrections système

- Ouvrir avec : retire les enregistrements d'applis absentes ou en double, sans supprimer de fichier ; la vue « Par type de fichier » allège la liste d'un format.
- Extensions et Services : masquer ou réactiver.
- Vignettes et icônes : vider les caches Quick Look et d'icônes.
- Disque occupé : trouver ce qui empêche d'éjecter un volume.
- Quarantaine : lever la quarantaine d'une appli dont vous connaissez la source.

![Corrections système](img/corrections-fr.png)

## Réglages

- Général : thème, taille des « gros fichiers » (100 Mo à 10 Go), icône dans le Dock, la barre des menus ou les deux, protection en temps réel, lancement à l'ouverture de session.
- Seuil : volume surveillé et seuil d'alerte de 5 à 50 %.
- Exclusions : éléments ignorés par le nettoyage, la carte, les doublons et la chronologie.
- Mises à jour : vérification quotidienne sur GitHub ; les nouveautés s'affichent avant l'installation.

<img src="img/reglages-general-fr.png" width="420" alt="Réglages">

## En cas de souci

- Place non rendue : ce qui est à la Corbeille n'est libéré qu'après l'avoir vidée.
- Mot de passe refusé : les éléments système ne sont pas traités, les autres le sont.
- Bugs et idées : [Issues GitHub](https://github.com/starbudweiser/hdCLEANER/issues).

Licence MIT, © 2026 Starbudweiser, sans garantie. Soutien facultatif : [GitHub Sponsors](https://github.com/sponsors/starbudweiser).
