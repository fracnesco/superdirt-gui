# Tidal

Everything SuperDirtGUI has for TidalCycles, in one folder.

| | |
|---|---|
| [BootTidal.hs](BootTidal.hs) | the boot file: starts Tidal and loads every file of `functions/` - it stays the same, new Tidal code goes in a file of its own |
| [functions/](functions/) | Haskell BootTidal.hs loads, every `.hs` file in name order: [00-words.hs](functions/00-words.hs) every SuperDirtGUI word (`sdgcomb 0.4` instead of `pF "sdgcomb" 0.4`), [01-words-fx.hs](functions/01-words-fx.hs) the insert effects' words (made by `make-fx-words.scd`), [running.hs](functions/running.hs) changes what a `d` plays in place (`with`, `undo`, `briefly`, `clone`, `shadow` ...), [scenes.hs](functions/scenes.hs) is the crossfader (`scene`, `morph`, `blend`, `xfadeAt`, `sceneIn`, `xf`), [readers.hs](functions/readers.hs) picks a sample player per event (`readers`, `tuned`, `grainy`, `frozen` ...) |
| [lessons/](lessons/) | a file per thing, from `00-setup.tidal`: the synth, the module, the players, the global effects, the drum machine, tags, sync; then 26 to 34, five pieces of nine parts each |
| [multi target tidal/](multi%20target%20tidal/) | a boot that sends to TouchDesigner as well as SuperDirt, on time with the sound; its header has the TouchDesigner callback |

## Booting

Make `BootTidal.hs` your Boot Tidal Path - in Pulsar, Settings > Packages >
tidalcycles; in VS Code, the tidalcycles extension's settings - and point it at
the file where the quark put it:

- macOS: `~/Library/Application Support/SuperCollider/downloaded-quarks/superdirt-gui/examples/tidal/BootTidal.hs`
- Linux: `~/.local/share/SuperCollider/downloaded-quarks/superdirt-gui/examples/tidal/BootTidal.hs`
- Windows: `%LOCALAPPDATA%\SuperCollider\downloaded-quarks\superdirt-gui\examples\tidal\BootTidal.hs`

`Quarks.update` then keeps it up to date with the rest. When Tidal starts it
names each file of `functions/` it loaded, then says `SuperDirtGUI: 5 files
loaded from ...`. If it says `functions/` was not found, set the environment
variable `SDG_TIDAL` to this folder, or write it into `sdgFolderByHand` in a
copy of BootTidal.hs.

## Your own words and functions

Put them in [functions/local/](functions/local/README.md): every `.hs` file
there is loaded after the ones of `functions/`. Files you make with **new...**
in the window bring words of their own - `mywarp = pF "mywarp"` in a file of
`functions/local/` is enough. git ignores that folder, so your files are never
published and never stop `Quarks.update` (a file changed or deleted anywhere
else in the quark does). To leave out a file of `functions/`, write its name in
`functions/local/skip.txt` instead of deleting it.

A file with an error stops only itself: Tidal shows the error with the file's
name, and loads the rest.
