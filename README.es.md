# Notas de Marknote

Widget de escritorio para Plasma 6 que muestra tus notas de [Marknote](https://apps.kde.org/marknote/). Marca pendientes, agrega nuevos y edita tus notas sin abrir la app.

[Read in English](README.md)

![Notas de Marknote en el escritorio](screenshots/overview.png)

## Funciones

- **Listas de pendientes**: márcalos como hechos, edítalos en línea, bórralos y reordénalos arrastrando o con <kbd>Alt</kbd>+<kbd>↑</kbd>/<kbd>↓</kbd>.
- **Los pendientes nuevos aparecen arriba de los completados**, así no tienes que recorrer los que ya terminaste.
- **Modo libre** para notas que no son listas: se muestran con formato y, al hacer clic, editas el Markdown tal cual, así que el resto del archivo queda exactamente como lo guardó Marknote.
- **Formato** en ambos modos: negrita (<kbd>Ctrl</kbd>+<kbd>B</kbd>), cursiva (<kbd>Ctrl</kbd>+<kbd>I</kbd>) y convertir una línea en tarea, viñeta, título o texto.
- **Encuentra cualquier nota rápido**: haz clic en el título para buscar por nombre o cuaderno, aunque tengas cientos, y muévete con las flechas.
- **Sincronizado con Marknote**: lee y escribe los mismos archivos Markdown, detecta cambios externos cada pocos segundos y nunca sobrescribe una nota que cambió en otro lado.
- **Colores**: sigue el tema del sistema o usa uno de seis colores tipo nota adhesiva.
- **Idiomas**: inglés y español.

## Requisitos

- KDE Plasma 6
- Marknote, o cualquier carpeta con archivos Markdown (`.md`)

El widget usa automáticamente la carpeta de notas de Marknote, también en la versión Flatpak. Puedes elegir otra carpeta en la configuración del widget.

## Instalación

**Desde la KDE Store**: clic derecho en el escritorio → *Añadir widgets…* → *Obtener widgets nuevos…* → *Descargar nuevos widgets de Plasma* y busca "Marknote Notes".

**Desde un archivo**: descarga el `.plasmoid` en [Releases](../../releases) y ejecuta:

```sh
kpackagetool6 -t Plasma/Applet -i marknote-notes-*.plasmoid
```

Para actualizar, usa `-u` en vez de `-i`.

## Uso

- Haz clic en el título para buscar y cambiar de nota (también con <kbd>↑</kbd>/<kbd>↓</kbd> y <kbd>Enter</kbd>), activar el modo libre, crear una lista o abrir Marknote.
- Escribe en el campo de abajo y pulsa <kbd>Enter</kbd> para añadir un pendiente.
- Haz clic en una línea para editarla. Al pasar el cursor aparecen el asa para arrastrar y el botón para quitarla.
- El texto que empieza con `#`, `-`, `1.` o `>` se añade como título, viñeta, elemento numerado o cita.

## Desarrollo

```sh
./scripts/extract-messages.sh   # actualiza po/*.pot y lo combina en cada po/*.po
./scripts/build.sh              # compila las traducciones y crea dist/*.plasmoid
kpackagetool6 -t Plasma/Applet -u dist/marknote-notes-*.plasmoid
systemctl --user restart plasma-plasmashell
```

Necesita `gettext` y `zip`.

### Traducciones

Copia `po/plasma_applet_com.aleffeco.marknotewidget.pot` a `po/<idioma>.po`, tradúcelo y abre un pull request.

## Licencia

[MIT](LICENSE) © Aleff Espinosa Cordova. Proyecto de la comunidad, sin relación oficial con KDE ni con Marknote.
