# functions/local

Your own Tidal code: every `.hs` file here is loaded when Tidal starts, after
the files of `functions/`, in name order - words for files you made with
new... in the window (`mywarp = pF "mywarp"`), helpers you use, anything.

git ignores everything in this folder but this README, so a file here is
never published and never stops `Quarks.update`.

To leave out one of the files of `functions/` without deleting it (a deleted
file would stop `Quarks.update`), write its name in `skip.txt` here, one a
line, with or without `.hs`:

```
# not today
scenes
readers.hs
```

A file here is a ghci script, like the ones in `functions/`: `:{ :}` around
each `let`, each import on its own line, a signature on every function.
