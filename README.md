# Marknote Notes

A Plasma 6 desktop widget for your [Marknote](https://apps.kde.org/marknote/) notes. Check off tasks, add new ones, and edit notes without opening the app.

[Leer en español](README.es.md)

![Marknote Notes on the desktop](screenshots/overview.png)

## Features

- **Task lists**: check off tasks, edit them inline, delete them, and reorder them by dragging or with <kbd>Alt</kbd>+<kbd>↑</kbd>/<kbd>↓</kbd>.
- **New tasks go above completed ones**, so you never have to scroll past finished tasks.
- **Free-form mode** for notes that aren't lists: they're shown formatted, and you edit the plain Markdown when you click them, so the rest of the file stays exactly as Marknote wrote it.
- **Formatting** in both modes: bold (<kbd>Ctrl</kbd>+<kbd>B</kbd>), italic (<kbd>Ctrl</kbd>+<kbd>I</kbd>), and switching a line between task, bullet, heading, and text.
- **Find any note fast**: click the title to search your notes by name or notebook, even with hundreds of them, and move with the arrow keys.
- **Stays in sync with Marknote**: it reads and writes the same Markdown files, and picks up outside changes every few seconds.
- **Colors**: follows your system theme or uses one of six sticky-note colors.
- **Languages**: English and Spanish.

## Requirements

- KDE Plasma 6
- Marknote, or any folder of Markdown (`.md`) files

The widget uses Marknote's notes folder automatically, including the Flatpak version. You can choose another folder in the widget's settings.

## Installation

**From the KDE Store**: right-click the desktop → *Add Widgets…* → *Get New Widgets…* → *Download New Plasma Widgets*, then search for "Marknote Notes".

**From a file**: download the `.plasmoid` file from [Releases](../../releases) and run:

```sh
kpackagetool6 -t Plasma/Applet -i marknote-notes-*.plasmoid
```

To update, use `-u` instead of `-i`.

## Usage

- Click the title to search and switch notes (<kbd>↑</kbd>/<kbd>↓</kbd> and <kbd>Enter</kbd> work too), turn on free-form mode, create a list, or open Marknote.
- Type in the bottom field and press <kbd>Enter</kbd> to add a task.
- Click any line to edit it. Hover over it to see the drag handle and the remove button.
- Text that starts with `#`, `-`, `1.` or `>` is added as a heading, bullet, numbered item, or quote.

## Development

```sh
./scripts/extract-messages.sh   # update po/*.pot and merge it into each po/*.po
./scripts/build.sh              # compile translations and create dist/*.plasmoid
kpackagetool6 -t Plasma/Applet -u dist/marknote-notes-*.plasmoid
systemctl --user restart plasma-plasmashell
```

Requires `gettext` and `zip`.

### Translations

Copy `po/plasma_applet_com.aleffeco.marknotewidget.pot` to `po/<language>.po`, translate it, and open a pull request.

## License

[MIT](LICENSE) © Aleff Espinosa Cordova. This is a community project and is not affiliated with KDE or Marknote.
