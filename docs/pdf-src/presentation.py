"""hdCLEANER, document « Présentation » (FR | EN)."""
from socle_pdf import *

d = Doc("presentation", ("Présentation", "Overview"), "cover-presentation.jpg")
d.cover(("Voir ce qui encombre votre disque, choisir ce qui part, puis libérer la place.",
         "See what is filling your disk, choose what goes, then free the space."))
d.toc()

d.opener("1", ("Pourquoi hdCLEANER", "Why hdCLEANER"),
         ("Caches, journaux, installeurs oubliés et restes d'applis s'accumulent. hdCLEANER montre ce que chaque catégorie libérerait et ne supprime que ce que vous avez coché et confirmé.",
          "Caches, logs, forgotten installers and leftovers from old apps pile up. hdCLEANER shows what each category would free and only removes what you tick and confirm."),
         "start.jpg", ("Présentation", "Overview"))

d.add(title(("Présentation", "Overview"), ("Ce que fait hdCLEANER", "What hdCLEANER does")) +
      cards([("Nettoyer", "19 catégories avec leur taille, désinstallation d'applis avec leurs fichiers, doublons, rangement par type.",
              "Clean", "19 categories with their size, app uninstalling with related files, duplicates, sorting by file type."),
             ("Analyser", "Carte du disque en rectangles, chronologie de l'espace libre, antivirus basé sur les règles XProtect d'Apple.",
              "Analyze", "Disk map drawn as rectangles, free space timeline, antivirus based on Apple's XProtect rules."),
             ("Outils", "Entretien de macOS, réparation des droits, fichiers invisibles, corrections du menu « Ouvrir avec », des extensions et des vignettes.",
              "Tools", "macOS maintenance, permission repair, hidden files, fixes for the Open With menu, extensions and thumbnails."),
             ("Surveiller", "Alerte quand l'espace libre passe sous un seuil, icône dans la barre des menus, lancement possible à l'ouverture de session.",
              "Monitor", "Alert when free space drops below a threshold, menu bar icon, optional launch at login.")]),
      ("Présentation", "Overview"))

d.add(title(("Aperçu", "Overview"), ("Où va la place", "Where the space goes")) +
      shot("apercu", ("L'écran d'accueil après une analyse : espace utilisé, catégories triées par taille, étiquette « sûr » ou « à vérifier ». Données de démonstration.",
                      "The home screen after a scan: used space, categories sorted by size, each tagged safe or to review. Demo data."), width="100%"),
      ("Présentation", "Overview"))

d.opener("2", ("Comment ça marche", "How it works"),
         ("Analyser, relire, confirmer. Les données qui se régénèrent seules sont supprimées, vos fichiers vont à la Corbeille.",
          "Scan, review, confirm. Data that rebuilds itself is deleted, your own files go to the Trash."),
         "clean.jpg", ("Fonctionnement", "How it works"), right=True)

d.add(title(("Fonctionnement", "How it works"), ("En trois étapes", "In three steps")) +
      steps([("<b>Analyser.</b> « Tout analyser » parcourt les emplacements habituels et calcule la taille de chaque catégorie.",
              "<b>Scan.</b> “Scan everything” goes through the usual places and sizes each category."),
             ("<b>Relire.</b> Après une analyse, seuls les caches d'applis, de navigateurs, de photos iOS et de Musique, ainsi que les journaux d'applis, sont cochés. Le reste attend votre choix.",
              "<b>Review.</b> After a scan, only app, browser, iOS photo and Music caches, plus app logs, are ticked. The rest waits for you."),
             ("<b>Confirmer.</b> Une dernière fenêtre dit ce qui sera effacé, ce qui ira à la Corbeille et ce qui demande le mot de passe administrateur.",
              "<b>Confirm.</b> A last dialog says what will be erased, what goes to the Trash and what needs the administrator password.")]) +
      shot("nettoyage", ("Les catégories à gauche, le détail à droite.", "Categories on the left, details on the right."), width="92%"),
      ("Fonctionnement", "How it works"))

d.opener("3", ("En bref", "At a glance"),
         ("La fiche technique et ce que hdCLEANER ne fait pas.", "Technical facts and what hdCLEANER does not do."),
         "brief.jpg", ("En bref", "At a glance"))

d.add(title(("En bref", "At a glance"), ("Fiche technique", "Facts and limits")) +
      table((["Sujet", "Détail"], ["Topic", "Detail"]),
            [(["Version", "1.9.6, licence MIT"], ["Version", "1.9.6, MIT license"]),
             (["Système", "macOS 14 Sonoma ou plus récent"], ["System", "macOS 14 Sonoma or later"]),
             (["Langues", "français, anglais, espagnol, italien"], ["Languages", "French, English, Spanish, Italian"]),
             (["Antivirus", "moteur YARA embarqué, règles XProtect d'Apple et règles propres aux éléments de démarrage"], ["Antivirus", "bundled YARA engine, Apple's XProtect rules plus rules for startup items"]),
             (["Mises à jour", "vérification quotidienne sur GitHub, installation avec votre accord"], ["Updates", "daily check on GitHub, installed only with your consent"])]) +
      h3(("Ce que hdCLEANER ne fait pas", "What hdCLEANER does not do")) +
      bullets([("Les caches de navigateurs sont les seules données de navigation concernées : historique, cookies et mots de passe restent.", "Browser caches are the only browsing data it touches: history, cookies and passwords stay."),
               ("Il ne coche jamais d'office les fichiers personnels ni les éléments système.", "It never ticks personal files or system items by itself."),
               ("Il ne propose pas les caches d'Apple ni ceux des modèles d'IA, longs à refaire.", "It does not offer Apple's caches or AI model caches, which are slow to rebuild."),
               ("Certains dossiers (Mail, Safari, conteneurs) demandent l'Accès complet au disque.", "Some folders (Mail, Safari, containers) need Full Disk Access.")]) +
      note(("hdCLEANER est une version personnelle inspirée de Disk Cleaner d'AppYogi, sans lien avec ses auteurs.",
            "hdCLEANER is a personal take on AppYogi's Disk Cleaner, not affiliated with its authors.")),
      ("En bref", "At a glance"))

d.chapter("4", ("Licence et soutien", "License and support"))
d.add(title(("Licence et soutien", "License and support"), ("Libre et gratuit", "Free and open source")) +
      identity("hdCLEANER fait partie du DESKTOP MAC TOOLKIT.", "hdCLEANER is part of the DESKTOP MAC TOOLKIT.") +
      text("hdCLEANER est publié sous <b>licence MIT</b>, en l'état et sans garantie. Code source : <b>github.com/starbudweiser/hdCLEANER</b>.",
           "hdCLEANER is released under the <b>MIT license</b>, as is and without warranty. Source code: <b>github.com/starbudweiser/hdCLEANER</b>.", tags=True) +
      note(("<b>Soutenir le projet</b> (facultatif, sans contrepartie) : github.com/sponsors/starbudweiser.",
            "<b>Support the project</b> (optional, no reward expected): github.com/sponsors/starbudweiser.")) +
      stats([("19", ("catégories de nettoyage", "cleanup categories")), ("4", ("langues", "languages")), ("1.9.6", ("version décrite ici", "version described here"))]),
      ("Licence", "License"))
