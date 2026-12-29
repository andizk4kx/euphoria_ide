# Euphoria IDE

Un editor para OpenEuphoria, escrito en OpenEuphoria. Windows, 64 bits.

Otros idiomas: [English](README.md) · [Deutsch](LIESMICH.md) · [Français](LISEZMOI.md)

**Requisito:** Euphoria (64 bits) está instalado y su carpeta `bin`, que contiene
`eui.exe` y `euiw.exe`, está en el `PATH`.

**Inicio:** en el símbolo del sistema, desde esta carpeta:

    euiw euphoria_ide.exw
![euphoria_ide](./es.png)
## Teclas

| Tecla | Acción |
|---|---|
| F1 | Abrir el manual en la palabra situada bajo el cursor |
| Ctrl+Espacio | Mostrar sugerencias |
| Ctrl+Mayús+Espacio | Mostrar los parámetros de la llamada en el cursor |
| Ctrl+K | Comentar las líneas seleccionadas con `--`, o descomentarlas |
| Ctrl+I | Insertar el include que falta para el nombre en el cursor |
| F8 | Mostrar u ocultar la lista de rutinas a la izquierda; un clic salta a la rutina |
| Mayús+F8 | Ordenar una vez la lista de rutinas por nombre; de nuevo: orden del texto |
| F12 / Ctrl+F12 | Ir a la declaración del nombre en el cursor / volver |
| F5 / Mayús+F5 | Ejecutar / detener el programa |
| Ctrl+F5 | Ejecutar el programa con parámetros |
| F7 | Comprobar la sintaxis sin ejecutar el programa |
| F4 | Ir al error y después a la siguiente llamada |
| F9 | Abrir una consola en la carpeta del archivo actual |
| Ctrl+F / Ctrl+H | Buscar / reemplazar |
| F3 / Mayús+F3 | Buscar siguiente / anterior |

Con un clic derecho en una pestaña se puede guardar, guardar con otro nombre,
cerrar o abrir una consola en su carpeta.

F5 guarda los archivos modificados antes de ejecutar el programa. Si está activo un
archivo include (`.e`, `.ew`), F5 ejecuta el último programa iniciado.

Ctrl+F5 pregunta antes por los parámetros. Se escriben como en el símbolo del sistema,
con comillas rectas en los nombres que contienen espacios. El IDE los recuerda para la
próxima vez. El programa los lee con `command_line()` a partir del tercer elemento.

## Sugerencias al escribir

La lista aparece después de tres letras, o inmediatamente después de un espacio de
nombres (`map:`). Intro o Tab acepta una sugerencia, Esc cierra la lista. Ofrece
palabras clave, rutinas integradas, nombres del archivo actual (parámetros y
variables locales solo dentro de su rutina) y nombres de los archivos incluidos.

Los archivos include se buscan junto al archivo que los incluye, junto al archivo
activo y en la carpeta `include` de Euphoria. Las rutas de `eu.cfg` no se leen.

### Nombres sin include

También se sugieren todos los nombres de la biblioteca estándar (`include\std` y
sus subcarpetas), aunque todavía falte su include. Aparecen debajo de los nombres
conocidos, con el archivo entre paréntesis: `trim  (std/text.e)`. Después de elegir
uno, el IDE ofrece `insertar include std/text.e`: Intro o Tab acepta; Esc o seguir
escribiendo lo rechaza.

Si el nombre ya está escrito por completo, el aviso aparece en la barra de estado o
en la indicación de parámetros. Ctrl+I inserta entonces el include; si hay varios
archivos posibles, primero se elige uno. La nueva línea se coloca después del
último include al principio del archivo.

## Cierre automático de bloques

Al pulsar Intro al final de una línea que abre un bloque, el IDE inserta el final
correspondiente y coloca el cursor (`|`) con sangría en medio:

    for index = 1 to 10 do
        |
    end for

Esto vale para `for`, `while`, `loop`, `if`, `ifdef`, `switch`, `function`, `procedure`
y `type`. Si el final ya existe, solo se aplica la sangría. Ctrl+Z quita el final
insertado. El encabezado del bloque debe estar en una sola línea.

## Configuración

Menú «Configuración» → «Colores y fuente». Los ajustes se guardan en `settings.txt`,
en la carpeta del programa. Al borrar ese archivo se restablecen los valores
predeterminados.

## Intérprete

El IDE busca `eui.exe` junto al intérprete en ejecución y después mediante las
variables de entorno `EUDIR` y `PATH`. En el menú «Configuración» → «Elegir el
intérprete de Euphoria» se puede elegir un archivo concreto. Los archivos `.ex` se
ejecutan con la versión de consola (`eui.exe`) y los `.exw` con la versión de
ventanas (`euiw.exe`) de la misma carpeta. Las parejas con otro nombre, como
`eui41.exe` y `eui41w.exe`, también funcionan. Esta carpeta determina además dónde
encuentra el IDE los archivos include (`..\include`) y el manual incluido con
Euphoria (`..\docs\html`).

## Manual para F1

De forma predeterminada, F1 abre el manual del intérprete. En el menú «Ayuda» →
«Elegir un manual» se puede elegir otro. El IDE busca en dos lugares y ofrece cada
subcarpeta que contenga un archivo `index.html`:

- `docs` junto al IDE, por ejemplo `docs\html_de` y `docs\html_en`
- `..\docs` en relación con el intérprete

Para añadir otro manual, basta con colocar su carpeta en uno de estos lugares. F1
solo encuentra palabras si la carpeta contiene también `key_index.html`.

## Sesión

Al salir, el IDE guarda en `session.txt` los archivos abiertos, las líneas del
cursor, la posición de la ventana, el intérprete elegido y el manual elegido.

## Crear un .exe

En el símbolo del sistema, desde esta carpeta:

    eubind euphoria_ide.exw -out euphoria_ide.exe

Después, el compilador de recursos `wrc` de Open Watcom escribe en el `.exe` ya
creado el icono, el manifiesto y los datos de versión de `ide.rc`. Antes, ejecute
`owsetenv.bat`, en la carpeta de Watcom, para preparar el entorno:

    wrc ide.rc euphoria_ide.exe

La advertencia W113 (recursos antiguos del intérprete) no tiene importancia aquí.

La carpeta `scintilla` debe estar junto al archivo `.exe`.

## Icono

Las ventanas usan el icono `ICONA` del archivo `.exe` (un recurso de `ide.rc`). Si
no hay ninguno, se carga `ide.ico` desde la carpeta del programa.

## Idioma de la interfaz

Todos los textos visibles están en `app_texts.e`. Para cambiar de idioma, copie uno
de estos archivos a `app_texts.e`:

| Archivo | Idioma |
|---|---|
| `app_texts_en.e` | inglés |
| `app_texts_de.e` | alemán |
| `app_texts_fr.e` | francés |
| `app_texts_es.e` | español |

Si usa el archivo `.exe`, vuelva a crearlo después.

## Módulos

| Archivo | Función |
|---|---|
| `euphoria_ide.exw` | Archivo de inicio |
| `main_window.e` | Ventana principal, menú, atajos de teclado, barra de estado |
| `document_tabs.e` | Documentos abiertos y pestañas; abrir, guardar, cerrar |
| `editor.e` | Campo de texto; el único módulo que se comunica con Scintilla |
| `syntax_highlighter.e` | Reconoce comentarios, cadenas, números y palabras clave |
| `color_settings.e` | Colores y fuente: valores predeterminados, cargar, guardar |
| `settings_dialog.e` | Ventana «Colores y fuente» con vista previa |
| `color_font_dialogs.e` | Diálogos de Windows para elegir colores y fuentes |
| `declaration_navigation.e` | F12: ir a la declaración y volver |
| `interpreter.e` | Encuentra el intérprete de Euphoria y sus carpetas |
| `session.e` | Carga y guarda la última sesión |
| `code_completion.e` | Lista de sugerencias e indicación de parámetros |
| `block_completion.e` | Detecta qué línea abre un bloque y qué final le corresponde |
| `routine_list.e` | Panel con todas las rutinas del archivo activo |
| `symbol_index.e` | Reúne los nombres visibles, también los de los includes |
| `standard_library.e` | Todos los nombres de la biblioteca estándar |
| `missing_include.e` | Detecta los includes que faltan y los inserta |
| `source_scanner.e` | Encuentra rutinas, variables e includes en el código fuente |
| `builtin_routines.e` | Tabla de las rutinas integradas |
| `context_help.e` | Ayuda con F1 |
| `manuals.e` | Encuentra los manuales y recuerda el elegido |
| `program_runner.e` | Inicia, supervisa y detiene programas |
| `parameter_dialog.e` | Ventana para introducir los parámetros del programa |
| `error_report.e` | Lee el archivo de error `ex.err` |
| `error_navigation.e` | Goto error: salta a las posiciones de los errores |
| `find_replace.e` | Buscar y reemplazar |
| `text_file.e` | Lee y escribe archivos (UTF-8 y ANSI) |
| `file_dialogs.e` | Diálogos «Abrir» y «Guardar como» |
| `windows_api.e` | Acceso a la API de Windows |
| `app_texts.e` | Todos los textos visibles |
| `app_texts_*.e` | Los mismos textos en cada idioma |
| `comment_toggle.e` | Comenta y descomenta líneas |
| `tests\` | Pruebas de los módulos sin ventana |
| `scintilla\` | Scintilla 3.5.4 con su licencia |

Dentro del programa todos los textos están en UTF-8. La conversión se hace solo en
`windows_api.e` y `text_file.e`.
