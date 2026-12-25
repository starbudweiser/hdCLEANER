"""hdCLEANER, document « Guide » (FR | EN)."""
from socle_pdf import *

S1, S2, S3, S4 = ("Démarrer", "Start"), ("Nettoyer", "Clean"), ("Analyser", "Analyze"), ("Outils", "Tools")
d = Doc("guide", ("Guide de l'utilisateur", "User guide"), "cover-guide.jpg")
d.cover(("Installer, analyser, nettoyer et utiliser chaque outil.", "Install, scan, clean and use each tool."))
d.toc()

def page(kick, ttl, body, sec):
    d.add(title(kick, ttl) + body, sec)

d.opener("1", ("Prise en main", "Getting started"),
         ("Installer l'appli, lancer une première analyse et lire l'écran d'accueil.", "Install the app, run a first scan and read the home screen."), "start.jpg", S1)
page(S1, ("Installation", "Installation"),
     steps([("Téléchargez la dernière version notarisée sur github.com/starbudweiser/hdCLEANER/releases/latest.", "Download the latest notarized release from github.com/starbudweiser/hdCLEANER/releases/latest."),
            ("Décompressez l'archive et placez <b>hdCLEANER.app</b> dans Applications. macOS 14 Sonoma ou plus récent est nécessaire.", "Unzip it and move <b>hdCLEANER.app</b> to Applications. macOS 14 Sonoma or later is required."),
            ("Ouvrez l'appli puis cliquez « Tout analyser ».", "Open the app, then click “Scan everything”.")]) +
     note(("<b>Accès complet au disque.</b> Si une catégorie affiche un cadenas, ouvrez Réglages Système > Confidentialité et sécurité, ajoutez hdCLEANER, puis relancez l'analyse.",
           "<b>Full Disk Access.</b> If a category shows a padlock, open System Settings > Privacy & Security, add hdCLEANER, then scan again.")) +
     shot("apercu", ("L'écran Aperçu. « Nettoyer les éléments sûrs » reprend ce qui est coché d'office.", "The Overview screen. “Clean safe items” takes what is ticked by default."), width="90%"), S1)

d.opener("2", ("Nettoyer", "Cleaning"),
         ("Catégories de fichiers inutiles, désinstallation, doublons et rangement.", "Junk categories, uninstalling, duplicates and sorting."), "clean.jpg", S2, right=True)
page(S2, ("L'écran Nettoyage", "The Cleaning screen"),
     shot_marked("nettoyage", [(52, 18), (97, 29), (90, 94), (94, 10)],
                 [("Les catégories et leur taille. La case coche toute la catégorie.", "Categories and their size. The box ticks the whole category."),
                  ("Le détail : loupe pour montrer dans le Finder, œil barré pour exclure.", "Details: magnifier reveals in Finder, crossed eye excludes."),
                  ("« Nettoyer » ouvre la confirmation.", "“Clean” opens the confirmation."),
                  ("Relancer l'analyse.", "Scan again.")]), S2)
page(S2, ("Que devient chaque élément", "What happens to each item"),
     table((["Catégories", "Sort"], ["Categories", "What happens"]),
           [(["Caches d'applis, de navigateurs, de développement, de photos iOS, de Musique, journaux d'applis, mises à jour iOS, Corbeille", "supprimé directement"], ["App, browser, developer, iOS photo and Music caches, app logs, iOS updates, Trash", "deleted directly"]),
            (["Téléchargements, pièces jointes de Mail, gros fichiers, restes d'applis, sauvegardes iPhone et iPad, paquets d'installation, captures d'écran", "mis à la Corbeille"], ["Downloads, Mail attachments, large files, app leftovers, iPhone and iPad backups, installer packages, screenshots", "moved to the Trash"]),
            (["Caches système, journaux système, langues inutilisées, installeurs de macOS", "supprimés avec le mot de passe administrateur"], ["System caches, system logs, unused languages, macOS installers", "removed with the administrator password"]),
            (["Instantanés Time Machine locaux", "supprimés avec le mot de passe ; macOS ne donne pas leur taille"], ["Local Time Machine snapshots", "removed with the password; macOS does not report their size"])]) +
     note(("Les éléments d'une appli ouverte sont signalés et ne sont pas cochés d'office. Retirer des langues modifie des applis, dont la signature peut devenir invalide.",
           "Items of a running app are flagged and not ticked by default. Removing languages modifies apps, whose signature may become invalid.")) +
     shot("gros", ("Gros fichiers : rien n'est coché, à vous de choisir.", "Large files: nothing is ticked, you choose."), width="46%"), S2)
page(S2, ("Désinstaller une appli", "Uninstall an app"),
     text("Dans « Applications », choisissez une appli ou glissez-en une dans la fenêtre. hdCLEANER liste ses préférences, caches, conteneurs et services de démarrage. Décochez ce que vous gardez, puis « Désinstaller ». L'appli doit être fermée.",
          "In “Applications”, pick an app or drag one onto the window. hdCLEANER lists its preferences, caches, containers and launch services. Untick what you want to keep, then “Uninstall”. The app must be closed.") +
     shot("applications", ("Les fichiers liés partent à la Corbeille ; les services système demandent le mot de passe.", "Related files go to the Trash; system services need the password."), width="90%") +
     text("La même chose se fait depuis la barre des menus : « Désinstaller une application… » ouvre une petite boîte où déposer l'icône.",
          "You can also use the menu bar: “Uninstall an app…” opens a small box where you drop the icon."), S2)
page(S2, ("La boîte de désinstallation", "The uninstall box"),
     shot_side("boite", "La boîte reste au premier plan pendant que vous cherchez l'appli dans le Finder. Elle montre les fichiers trouvés, le gain, puis demande une confirmation.",
               "The box stays on top while you look for the app in Finder. It shows the files found, the space gained, then asks you to confirm.", width="72mm"), S2)
page(S2, ("Doublons", "Duplicates"),
     text("Choisissez un dossier et une taille minimale, puis « Chercher ». Les fichiers au contenu identique sont regroupés. Un exemplaire de chaque groupe est toujours gardé, les autres vont à la Corbeille. Les applis, les bibliothèques Photos et le dossier Library sont ignorés.",
          "Pick a folder and a minimum size, then “Find”. Files with identical content are grouped. One copy of each group is always kept, the others go to the Trash. Apps, Photos libraries and the Library folder are skipped.") +
     shot("doublons", ("« Garder celui-ci » change l'exemplaire conservé.", "“Keep this one” changes which copy is kept."), width="100%"), S2)
page(S2, ("Rangement", "Organizer"),
     text("Le rangement trie les fichiers en vrac d'un dossier (Téléchargements par défaut) dans un sous-dossier par type. Rien n'est écrasé, les sous-dossiers ne bougent pas, les fichiers très récents ou en cours de téléchargement restent, et le rangement s'annule.",
          "The organizer sorts the loose files of a folder (Downloads by default) into one subfolder per type. Nothing is overwritten, subfolders stay, very recent or still downloading files are left alone, and the sort can be undone.") +
     shot("rangement", ("Vérifiez la liste avant de ranger.", "Check the list before sorting."), width="100%"), S2)

d.opener("3", ("Analyser", "Analyzing"),
         ("Voir où va la place, suivre son évolution et repérer les éléments suspects.", "See where space goes, follow how it changes and spot suspicious items."), "analyze.jpg", S3)
page(S3, ("Carte du disque", "Disk map"),
     text("Choisissez un dossier ou un volume et cliquez « Cartographier ». La surface de chaque rectangle suit la taille. Un clic sélectionne, un double clic ouvre le dossier. Vous pouvez montrer l'élément dans le Finder ou le mettre à la Corbeille.",
          "Pick a folder or volume and click “Map it”. Each rectangle's area follows its size. Click to select, double-click to open a folder. You can reveal the item in Finder or move it to the Trash.") +
     shot("carte", ("Le fil d'Ariane en haut permet de remonter.", "The breadcrumb at the top takes you back up."), width="100%"), S3)
page(S3, ("Chronologie", "Timeline"),
     text("Tant que l'appli tourne, l'espace libre est relevé toutes les 30 minutes et les dossiers une fois par jour. La courbe indique la tendance et « Ce qui a grossi » nomme les dossiers responsables. Une notification prévient si le disque se remplit anormalement vite.",
          "While the app runs, free space is recorded every 30 minutes and folders once a day. The curve shows the trend and “What grew” names the folders responsible. A notification warns you if the disk fills unusually fast.") +
     shot("chronologie", ("Cliquez sur la courbe pour choisir le point de départ de la comparaison.", "Click the curve to choose where the comparison starts."), width="100%"), S3)
page(S3, ("Sécurité", "Security"),
     text("L'onglet utilise le moteur YARA et les règles XProtect d'Apple. « Analyse rapide » regarde les éléments de démarrage, Applications et Téléchargements ; « Analyser un dossier… » prend n'importe quel dossier. La protection en temps réel met en quarantaine un élément de démarrage suspect dès qu'il apparaît. La quarantaine permet de restaurer ou de supprimer.",
          "This tab uses the YARA engine and Apple's XProtect rules. “Quick scan” checks startup items, Applications and Downloads; “Scan a folder…” takes any folder. Real-time protection quarantines a suspicious startup item as soon as it appears. From the quarantine you can restore or delete it.") +
     shot("securite", ("Ici, un élément de démarrage d'essai est signalé.", "Here a test startup item is flagged."), width="100%"), S3)

d.opener("4", ("Outils", "Tools"),
         ("Entretien, permissions, fichiers invisibles et corrections de macOS.", "Maintenance, permissions, hidden files and macOS fixes."), "tools.jpg", S4, right=True)
page(S4, ("Entretien", "Maintenance"),
     text("Vider le cache DNS, reconstruire l'index Spotlight ou la base Launch Services, lancer les scripts périodiques, réparer les permissions du dossier personnel, vérifier le disque de démarrage. Le journal s'affiche en direct ; « mot de passe » indique les tâches qui le demandent.",
          "Flush the DNS cache, rebuild the Spotlight index or the Launch Services database, run the periodic scripts, repair home folder permissions, verify the startup disk. The log shows live; “password” marks the tasks that ask for it.") +
     shot("entretien", ("Chaque tâche a son bouton « Lancer ».", "Each task has its own “Run” button."), width="100%"), S4)
page(S4, ("Permissions", "Permissions"),
     text("« Réparer les accès » sert quand on ne peut plus supprimer ou modifier des fichiers après une copie. « Analyser les problèmes » montre ce qui bloque avant tout changement. La réparation vous rend propriétaire, retire les cadenas et les ACL, et donne lecture et écriture. Le mode « Avancé » règle flags, droits, propriétaire et attributs, avec un aperçu. Les dossiers système sont refusés.",
          "“Repair access” is for files you can no longer delete or edit after a copy. “Scan for problems” shows what blocks before anything changes. The repair makes you the owner, removes locks and ACLs and grants read and write. “Advanced” sets flags, modes, owner and attributes, with a preview. System folders are refused.") +
     shot("permissions", ("Le diagnostic de deux fichiers sans droit d'écriture.", "Diagnosis of two files without write permission."), width="100%"), S4)
page(S4, ("Fichiers invisibles", "Hidden files"),
     text("Analysez un dossier ou un volume pour trouver les .DS_Store, les fichiers « ._ », les dossiers __MACOSX et les dossiers système d'un volume. Les icônes personnalisées sont conservées. La « Surveillance » supprime les nouveaux .DS_Store, « ._ » et __MACOSX dès leur apparition, tant que l'appli tourne.",
          "Scan a folder or volume for .DS_Store files, “._” files, __MACOSX folders and volume system folders. Custom icons are kept. “Watching” removes new .DS_Store, “._” and __MACOSX items as they appear, while the app runs.") +
     shot("invisibles", ("Le mot de passe est demandé pour les dossiers système d'un volume.", "Volume system folders require the password."), width="100%"), S4)
page(S4, ("Corrections système", "System fixes"),
     cards([("Ouvrir avec", "Retire les enregistrements d'applis absentes ou en double, sans supprimer de fichier. Vue « Par type de fichier » pour alléger la liste d'un format.", "Open With", "Removes records of missing or duplicate apps without deleting files. “By file type” trims the list for one format."),
            ("Extensions et Services", "Masquer ou réactiver les extensions et les entrées du menu Services.", "Extensions and Services", "Hide or restore extensions and Services menu entries."),
            ("Vignettes et icônes", "Vider les caches Quick Look et d'icônes, relancer le Finder.", "Thumbnails and icons", "Empty the Quick Look and icon caches, relaunch Finder."),
            ("Disque occupé, Quarantaine", "Trouver les processus qui empêchent d'éjecter un volume ; lever la quarantaine d'une appli de source connue.", "Busy disk, Quarantine", "Find the processes keeping a volume from ejecting; lift the quarantine of an app you trust.")]) +
     shot("corrections", ("Exemple de diagnostic « Ouvrir avec » (données fictives).", "Sample Open With diagnosis (made-up data)."), width="70%"), S4)

d.opener("5", ("Réglages", "Settings"),
         ("Thème, seuil d'alerte, exclusions et mises à jour.", "Theme, alert threshold, exclusions and updates."), "brief.jpg", ("Réglages", "Settings"))
page(("Réglages", "Settings"), ("Général et seuil", "General and threshold"),
     shot_side("reglages-general", "Thème sombre, clair ou système ; taille des « gros fichiers » (100 Mo à 10 Go) ; icône dans le Dock, la barre des menus ou les deux ; protection en temps réel ; lancement à l'ouverture de session.",
               "Dark, light or system theme; size of “large files” (100 MB to 10 GB); icon in the Dock, the menu bar or both; real-time protection; launch at login.", width="55mm") +
     shot_side("reglages-monitor", "Activez la surveillance, choisissez un volume et un seuil de 5 à 50 %. Une notification prévient quand l'espace disponible passe dessous.",
               "Turn monitoring on, pick a volume and a threshold from 5 to 50%. A notification warns you when available space drops below it.", width="55mm"), ("Réglages", "Settings"))
page(("Réglages", "Settings"), ("Exclusions et mises à jour", "Exclusions and updates"),
     shot_side("reglages-exclusions", "Un élément exclu est ignoré par le nettoyage, la carte, les doublons et la chronologie. Ajoutez-le ici, par l'œil barré ou par clic droit.",
               "An excluded item is ignored by cleaning, map, duplicates and timeline. Add it here, with the crossed eye or by right-click.", width="55mm") +
     shot_side("reglages-updates", "La version GitHub est vérifiée une fois par jour. Les nouveautés s'affichent avant l'installation ; le paquet est contrôlé (empreinte et signature).",
               "GitHub is checked once a day. What's new is shown before installing; the package is verified (hash and signature).", width="55mm"), ("Réglages", "Settings"))

d.chapter("6", ("Aide, licence et soutien", "Help, license and support"))
page(("Aide", "Help"), ("En cas de souci", "Troubleshooting"),
     table((["Situation", "Que faire"], ["Situation", "What to do"]),
           [(["Catégorie avec un cadenas", "Accordez l'Accès complet au disque, puis relancez l'analyse."], ["Category with a padlock", "Grant Full Disk Access, then scan again."]),
            (["Mot de passe refusé", "Les éléments système ne sont pas traités ; les autres le sont."], ["Password refused", "System items are skipped; the others are processed."]),
            (["Place non rendue", "Ce qui est à la Corbeille n'est libéré qu'après l'avoir vidée."], ["Space not freed", "Items in the Trash are only freed once it is emptied."]),
            (["Appli qui ne se désinstalle pas", "Fermez-la d'abord."], ["App will not uninstall", "Quit it first."])]) +
     identity("Licence MIT, sans garantie. Bugs et idées : github.com/starbudweiser/hdCLEANER/issues. Soutien facultatif : github.com/sponsors/starbudweiser.",
              "MIT license, no warranty. Bugs and ideas: github.com/starbudweiser/hdCLEANER/issues. Optional support: github.com/sponsors/starbudweiser."), ("Aide", "Help"))
