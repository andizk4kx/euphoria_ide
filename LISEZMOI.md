# Euphoria IDE

Un éditeur pour OpenEuphoria, écrit en OpenEuphoria. Windows, 64 bits.

Autres langues : [English](README.md) · [Deutsch](LIESMICH.md) · [Español](LEEME.md)

**Prérequis :** Euphoria (64 bits) est installé, et son dossier `bin`, qui
contient `eui.exe` et `euiw.exe`, figure dans le `PATH`.

**Démarrage :** dans l'invite de commandes, depuis ce dossier :

    euiw euphoria_ide.exw
![euphoria_ide](./fr.png)
## Touches

| Touche | Action |
|---|---|
| F1 | Ouvrir le manuel au mot situé sous le curseur |
| Ctrl+Espace | Afficher les suggestions |
| Ctrl+Maj+Espace | Afficher les paramètres de l'appel au curseur |
| Ctrl+K | Commenter les lignes sélectionnées avec `--`, ou les décommenter |
| Ctrl+I | Insérer l'include manquant pour le nom au curseur |
| F8 | Afficher ou masquer la liste des routines à gauche ; un clic mène à la routine |
| Maj+F8 | Trier une fois la liste des routines par nom ; de nouveau : ordre du texte |
| F12 / Ctrl+F12 | Aller à la déclaration du nom au curseur / revenir |
| F5 / Maj+F5 | Exécuter / arrêter le programme |
| Ctrl+F5 | Exécuter le programme avec des paramètres |
| F7 | Vérifier la syntaxe sans exécuter le programme |
| F4 | Aller à l'erreur, puis à l'appelant suivant |
| F9 | Ouvrir une console dans le dossier du fichier actuel |
| Ctrl+F / Ctrl+H | Rechercher / remplacer |
| F3 / Maj+F3 | Rechercher le suivant / le précédent |

Un clic droit sur un onglet permet de l'enregistrer, de l'enregistrer sous un
autre nom, de le fermer ou d'ouvrir une console dans son dossier.

F5 enregistre les fichiers modifiés avant d'exécuter le programme. Si un fichier
include (`.e`, `.ew`) est actif, F5 relance le dernier programme exécuté.

Ctrl+F5 demande d'abord les paramètres. Ils s'écrivent comme dans l'invite de commandes,
avec des guillemets droits autour des noms contenant des espaces. L'IDE les retient pour la
fois suivante. Le programme les lit avec `command_line()`, à partir du troisième élément.

## Suggestions pendant la saisie

Une liste apparaît après trois lettres, ou immédiatement après un espace de noms
(`map:`). Entrée ou Tab accepte une suggestion, Échap ferme la liste. Elle propose
les mots-clés, les routines intégrées, les noms du fichier actuel (paramètres et
variables locales seulement à l'intérieur de leur routine) et les noms des
fichiers inclus.

Les fichiers include sont recherchés à côté du fichier qui les inclut, à côté du
fichier actif et dans le dossier `include` d'Euphoria. Les chemins indiqués dans
`eu.cfg` ne sont pas lus.

### Noms sans include

Tous les noms de la bibliothèque standard (`include\std` et ses sous-dossiers)
sont également proposés, même si leur include manque encore. Ils figurent sous les
noms connus, avec le fichier entre parenthèses : `trim  (std/text.e)`. Après le
choix, l'IDE propose `insérer include std/text.e` : Entrée ou Tab accepte, Échap ou
la poursuite de la saisie refuse.

Si le nom est déjà entièrement saisi, l'indication apparaît dans la barre d'état
ou dans l'affichage des paramètres. Ctrl+I insère alors l'include ; si plusieurs
fichiers conviennent, il faut d'abord en choisir un. La nouvelle ligne est placée
après le dernier include au début du fichier.

## Fermeture automatique des blocs

La touche Entrée à la fin d'une ligne qui ouvre un bloc insère la fin correspondante et
place le curseur (`|`) en retrait entre les deux :

    for index = 1 to 10 do
        |
    end for

Cela vaut pour `for`, `while`, `loop`, `if`, `ifdef`, `switch`, `function`, `procedure`
et `type`. Si la fin existe déjà, la nouvelle ligne est seulement mise en retrait. Ctrl+Z
retire la fin insérée. L'en-tête du bloc doit tenir sur une seule ligne.

## Paramètres

Menu « Paramètres » → « Couleurs et police ». Les réglages sont enregistrés dans
`settings.txt`, dans le dossier du programme. Supprimer ce fichier rétablit les
valeurs par défaut.

## Interpréteur

L'IDE cherche `eui.exe` à côté de l'interpréteur en cours, puis au moyen des
variables d'environnement `EUDIR` et `PATH`. Le menu « Paramètres » → « Choisir
l'interpréteur Euphoria » permet de choisir un fichier précis. Les fichiers `.ex`
sont exécutés avec la version console (`eui.exe`), les fichiers `.exw` avec la
version fenêtrée (`euiw.exe`) du même dossier. Les paires renommées comme
`eui41.exe` et `eui41w.exe` fonctionnent aussi. Ce dossier détermine également où
l'IDE trouve les fichiers include (`..\include`) et le manuel fourni avec Euphoria
(`..\docs\html`).

## Manuel pour F1

Par défaut, F1 ouvre le manuel de l'interpréteur. Le menu « Aide » → « Choisir un
manuel » permet d'en choisir un autre. L'IDE cherche à deux endroits et propose
chaque sous-dossier qui contient un fichier `index.html` :

- `docs` à côté de l'IDE, par exemple `docs\html_de` et `docs\html_en`
- `..\docs` près de l'interpréteur

Pour ajouter un manuel, il suffit de placer son dossier à l'un de ces endroits. F1
ne trouve les mots que si le dossier contient aussi `key_index.html`.

## Session

À la fermeture, l'IDE enregistre dans `session.txt` les fichiers ouverts, les
lignes du curseur, la position de la fenêtre, l'interpréteur choisi et le manuel
choisi.

## Créer un .exe

Dans l'invite de commandes, depuis ce dossier :

    eubind euphoria_ide.exw -out euphoria_ide.exe

Le compilateur de ressources `wrc` d'Open Watcom inscrit ensuite l'icône, le
manifeste et les informations de version de `ide.rc` dans le fichier `.exe` terminé.
Exécutez d'abord `owsetenv.bat`, dans le dossier Watcom, pour préparer
l'environnement :

    wrc ide.rc euphoria_ide.exe

L'avertissement W113 (anciennes ressources de l'interpréteur) est ici sans conséquence.

Le dossier `scintilla` doit se trouver à côté du fichier `.exe`.

## Icône

Les fenêtres utilisent l'icône `ICONA` du fichier `.exe` (une ressource de
`ide.rc`). S'il n'y en a pas, `ide.ico` est chargé depuis le dossier du programme.

## Langue de l'interface

Tous les textes visibles se trouvent dans `app_texts.e`. Pour changer de langue,
copier l'un de ces fichiers vers `app_texts.e` :

| Fichier | Langue |
|---|---|
| `app_texts_en.e` | anglais |
| `app_texts_de.e` | allemand |
| `app_texts_fr.e` | français |
| `app_texts_es.e` | espagnol |

Si vous utilisez le fichier `.exe`, il faut ensuite le recréer.

## Modules

| Fichier | Rôle |
|---|---|
| `euphoria_ide.exw` | Fichier de démarrage |
| `main_window.e` | Fenêtre principale, menu, raccourcis clavier, barre d'état |
| `document_tabs.e` | Documents ouverts et onglets ; ouvrir, enregistrer, fermer |
| `editor.e` | Zone de texte ; seul module qui communique avec Scintilla |
| `syntax_highlighter.e` | Reconnaît les commentaires, les chaînes, les nombres et les mots-clés |
| `color_settings.e` | Couleurs et police : valeurs par défaut, chargement, enregistrement |
| `settings_dialog.e` | Fenêtre « Couleurs et police » avec aperçu |
| `color_font_dialogs.e` | Boîtes de dialogue Windows pour les couleurs et la police |
| `declaration_navigation.e` | F12 : aller à la déclaration et revenir |
| `interpreter.e` | Trouve l'interpréteur Euphoria et ses dossiers |
| `session.e` | Charge et enregistre la dernière session |
| `code_completion.e` | Liste de suggestions et affichage des paramètres |
| `block_completion.e` | Détecte quelle ligne ouvre un bloc et quelle fin lui correspond |
| `routine_list.e` | Volet avec toutes les routines du fichier actif |
| `symbol_index.e` | Rassemble les noms visibles, y compris ceux des includes |
| `standard_library.e` | Tous les noms de la bibliothèque standard |
| `missing_include.e` | Détecte les includes manquants et les insère |
| `source_scanner.e` | Trouve les routines, les variables et les includes dans le code source |
| `builtin_routines.e` | Tableau des routines intégrées |
| `context_help.e` | Aide F1 |
| `manuals.e` | Trouve les manuels et retient celui qui est choisi |
| `program_runner.e` | Lance, surveille et arrête les programmes |
| `parameter_dialog.e` | Fenêtre de saisie des paramètres du programme |
| `error_report.e` | Lit le fichier d'erreur `ex.err` |
| `error_navigation.e` | Goto error : va aux emplacements des erreurs |
| `find_replace.e` | Rechercher et remplacer |
| `text_file.e` | Lit et écrit les fichiers (UTF-8 et ANSI) |
| `file_dialogs.e` | Boîtes de dialogue « Ouvrir » et « Enregistrer sous » |
| `windows_api.e` | Accès à l'API Windows |
| `app_texts.e` | Tous les textes visibles |
| `app_texts_*.e` | Les mêmes textes dans chaque langue |
| `comment_toggle.e` | Commente et décommente les lignes |
| `tests\` | Tests des modules sans fenêtre |
| `scintilla\` | Scintilla 3.5.4 avec sa licence |

À l'intérieur du programme, tous les textes sont en UTF-8. La conversion a lieu
uniquement dans `windows_api.e` et `text_file.e`.
