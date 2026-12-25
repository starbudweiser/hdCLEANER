# hdCLEANER user guide

Version 1.9.6, macOS 14 Sonoma or later. The interface is in English, French, Spanish and Italian, following your Mac's language (English otherwise).

hdCLEANER is a disk cleaner: it shows what each category would free and only removes what you tick and confirm.

## Install

1. Download the [latest notarized release](https://github.com/starbudweiser/hdCLEANER/releases/latest).
2. Unzip it and move `hdCLEANER.app` to Applications.
3. Open the app and click "Scan everything".

If a category shows a padlock, open System Settings > Privacy & Security > Full Disk Access, add hdCLEANER, then scan again.

![Overview screen](img/apercu-en.png)

## Cleaning

![Cleaning screen](img/nettoyage-en.png)

The 19 categories and their sizes are on the left, details on the right. The magnifier reveals an item in Finder, the crossed eye excludes it. "Clean" opens a confirmation that says what will be erased, what goes to the Trash and what needs the password.

After a scan, only app, browser, iOS photo and Music caches and app logs are ticked. Items of a running app are flagged and left unticked.

| Categories | What happens |
| --- | --- |
| App, browser, developer, iOS photo and Music caches, app logs, iOS updates, Trash | deleted directly |
| Downloads, Mail attachments, large files, uninstalled app leftovers, iPhone and iPad backups, installer packages, screenshots | moved to the Trash |
| System caches, system logs, unused languages, macOS installers | administrator password |
| Local Time Machine snapshots | password; macOS does not report their size |

For browsers, only caches are touched (not history, cookies or passwords). Apple's and AI model caches are left alone. Removing languages modifies apps, whose signature may become invalid.

## Uninstall an app

In "Applications", pick an app or drag one onto the window. Its preferences, caches, containers and launch services are listed. Untick what you want to keep, then click "Uninstall". The app must be closed.

![Applications](img/applications-en.png)

From the menu bar, "Uninstall an app…" opens a small box where you drop the icon.

<img src="img/boite-en.png" width="420" alt="Uninstall box">

## Duplicates and organizer

"Duplicates": pick a folder and a minimum size, then "Find". Files with identical content are grouped, one copy of each group is always kept and the others go to the Trash. Apps, Photos libraries and the Library folder are skipped.

![Duplicates](img/doublons-en.png)

"Organizer": loose files of a folder (Downloads by default) are sorted into one subfolder per type. Nothing is overwritten, subfolders stay, very recent or still downloading files are left alone, and the sort can be undone.

![Organizer](img/rangement-en.png)

## Analyze

### Map

Pick a folder or volume and click "Map it". Each rectangle's area follows its size. Double-click opens a folder.

![Disk map](img/carte-en.png)

### Timeline

While the app runs, free space is recorded every 30 minutes and folders once a day. The curve shows the trend, "What grew" names the folders responsible, and a notification warns you if the disk fills unusually fast.

![Timeline](img/chronologie-en.png)

### Security

A YARA antivirus fed with Apple's XProtect rules. "Quick scan" checks startup items, Applications and Downloads; "Scan a folder…" takes any folder. Real-time protection quarantines a suspicious startup item as soon as it appears. From the quarantine you can restore or delete it.

![Security](img/securite-en.png)

## Tools

### Maintenance

Flush the DNS cache, rebuild the Spotlight index or the Launch Services database, run the periodic scripts, repair home folder permissions, verify the startup disk. Some tasks ask for your password.

![Maintenance](img/entretien-en.png)

### Permissions

"Repair access" unblocks files you can no longer delete or edit after a copy. "Scan for problems" shows what blocks before anything changes. The repair makes you the owner, removes locks and ACLs and grants read and write. "Advanced" sets flags, modes, owner and attributes, with a preview. System folders are refused.

![Permissions](img/permissions-en.png)

### Hidden files

Finds `.DS_Store` and `._` files, `__MACOSX`, `.TemporaryItems` and volume system folders. Custom icons are kept. "Watching" removes new `.DS_Store`, `._` and `__MACOSX` items as they appear, while the app runs.

![Hidden files](img/invisibles-en.png)

### System fixes

- Open With: removes records of missing or duplicate apps without deleting files; "By file type" trims the list for one format.
- Extensions and Services: hide or restore them.
- Thumbnails and icons: empty the Quick Look and icon caches.
- Busy disk: find what keeps a volume from ejecting.
- Quarantine: lift the quarantine of an app whose source you know.

![System fixes](img/corrections-en.png)

## Settings

- General: theme, size of "large files" (100 MB to 10 GB), icon in the Dock, the menu bar or both, real-time protection, launch at login.
- Threshold: monitored volume and alert threshold from 5 to 50%.
- Exclusions: items ignored by cleaning, map, duplicates and timeline.
- Updates: daily check on GitHub; what's new is shown before installing.

<img src="img/reglages-general-en.png" width="420" alt="Settings">

## Troubleshooting

- Space not freed: items in the Trash are only freed once it is emptied.
- Password refused: system items are skipped, the others are processed.
- Bugs and ideas: [GitHub Issues](https://github.com/starbudweiser/hdCLEANER/issues).

MIT license, © 2026 Starbudweiser, no warranty. Optional support: [GitHub Sponsors](https://github.com/sponsors/starbudweiser).
