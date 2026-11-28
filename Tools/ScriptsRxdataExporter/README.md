# Scripts.rxdata Exporter

A small, **read-only** exporter for RPG Maker XP / Pokémon Essentials. It turns the scripts stored inside Data/Scripts.rxdata into individual .rb files that GitHub can display.

It does **not** replace, rewrite, or otherwise modify Scripts.rxdata. It only reads the archive and writes a separate export folder.

## Requirements

- Python 3.9 or newer
- The rubymarshal Python package

Install the dependency once:

~~~bat
py -3 -m pip install --user rubymarshal
~~~

## Run it

From Command Prompt:

~~~bat
py -3 export_scripts.py "C:\Path\To\YourGame\Data\Scripts.rxdata"
~~~

By default, the tool creates a Scripts_Export folder beside Scripts.rxdata.

To send the exported source directly into a folder in your Git working copy:

~~~bat
py -3 export_scripts.py "C:\Path\To\YourGame\Data\Scripts.rxdata" --output "C:\Path\To\dasdasdasdsads\Extracted Scripts"
~~~

You can also drag Scripts.rxdata onto EXPORT_SCRIPTS.bat. The batch file checks for Python and installs rubymarshal on first use if it isn't already installed.

When it asks for the path, you may paste it either with or without surrounding double quotes. Make sure you replace any older local copy of EXPORT_SCRIPTS.bat with the latest copy from this repository; GitHub updates do not update files already downloaded to your computer. The fixed launcher prints `Exporter launcher: v2 - corrected path input` when it starts. Paths containing spaces or parentheses are supported. The launcher removes pasted quote characters before checking the file and keeps Windows delayed expansion disabled so exclamation marks in folder names aren't lost.

## Output

- One .rb file per archive entry, named with its archive order and original script ID.
- manifest.json, mapping each exported file back to its original script name, ID, and archive position.
- .error.txt files for entries that couldn't be decompressed, so failures aren't silently hidden.

The output is deliberately kept separate from the game data. Put the exported folder in your Git repository and commit it; GitHub will then display the Ruby source normally. You can update that folder by re-running the exporter and approving the overwrite prompt. For a non-interactive run, use the --overwrite option.

## Important notes

- This is an inspection/version-control exporter, not a compiler. It does not rebuild Scripts.rxdata.
- The script source is written as raw bytes to avoid silently changing line endings or text encoding.
- The original archive is never opened for writing.
- Before publishing extracted scripts in a public repository, check the licenses and redistribution terms for Pokémon Essentials and any third-party plugins included in the archive.
