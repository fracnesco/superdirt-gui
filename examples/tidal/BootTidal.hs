-- BootTidal.hs - the Tidal boot file for SuperDirtGUI
--
-- Use it as your BootTidal.hs: in Pulsar, Settings > Packages > tidalcycles >
-- Boot Tidal Path; in VS Code, the tidalcycles extension's Boot Tidal Path.
-- Point it at this file where it is - in the quark, inside SuperCollider's
-- downloaded-quarks/superdirt-gui/examples/tidal/ - so an update of the quark
-- updates it too. Tidal 1.9.
--
-- It does three things, in order:
--
--   1. starts Tidal and sends to SuperDirt on 57120, as Tidal's own boot does
--   2. the usual names: d1 .. d16 (d1 plays on orbit 0, d12 on orbit 11),
--      hush, once, setcps, xfade ... and setF for the knobs (cF)
--   3. loads every .hs file of functions/, then of functions/local/, in name
--      order: the words (00-words.hs, 01-words-fx.hs), running.hs, scenes.hs,
--      readers.hs, and whatever a branch or you add. It says each file it
--      loaded; a file that is not there is simply not loaded.
--
-- This file stays the same: new Tidal code goes in a file of its own in
-- functions/. Your own words and functions (mywarp, myecho, helpers) go in
-- functions/local/, which git ignores - a file there never stops
-- Quarks.update, and is never published. A file of functions/ you do not
-- want: write its name in functions/local/skip.txt instead of deleting it.
--
-- It finds functions/ by itself in the places a quark lives (macOS, Linux,
-- Windows). If it says it cannot, write this folder's path into
-- sdgFolderByHand below, or set the environment variable SDG_TIDAL to it.
-- multi target tidal/ has a boot that also sends to TouchDesigner.
--
-- One import or : command per paragraph, and one :{ :} per paragraph: with
-- a space in this file's path (Application Support, superdirt gui) Pulsar
-- feeds it paragraph by paragraph, stripping only the first :{ and :} of each.

-- directory lists functions/; a GHC package, hidden until asked for, and asked
-- for before anything is bound (it would unload what is)

:set -package directory

:set -XOverloadedStrings
:set prompt ""

import Sound.Tidal.Context

import System.IO (hSetEncoding, stdout, utf8)

hSetEncoding stdout utf8

-- 1. Tidal, to SuperDirt ---------------------------------------------------

tidal <- startTidal (superdirtTarget {oLatency = 0.05, oAddress = "127.0.0.1", oPort = 57120}) (defaultConfig {cVerbose = True, cFrameTimespan = 1/20})

default (Pattern String, Integer, Double)

-- 2. the usual names ---------------------------------------------------------

:{
let only = (hush >>)
    p = streamReplace tidal
    hush = streamHush tidal
    panic = do hush
               once $ sound "superpanic"
    list = streamList tidal
    mute = streamMute tidal
    unmute = streamUnmute tidal
    unmuteAll = streamUnmuteAll tidal
    unsoloAll = streamUnsoloAll tidal
    solo = streamSolo tidal
    unsolo = streamUnsolo tidal
    once = streamOnce tidal
    first = streamFirst tidal
    asap = once
    nudgeAll = streamNudgeAll tidal
    all = streamAll tidal
    resetCycles = streamResetCycles tidal
    setCycle = streamSetCycle tidal
    setcps = asap . cps
    getcps = streamGetcps tidal
    getnow = streamGetnow tidal
    xfade i = transition tidal True (Sound.Tidal.Transition.xfadeIn 4) i
    xfadeIn i t = transition tidal True (Sound.Tidal.Transition.xfadeIn t) i
    histpan i t = transition tidal True (Sound.Tidal.Transition.histpan t) i
    wait i t = transition tidal True (Sound.Tidal.Transition.wait t) i
    waitT i f t = transition tidal True (Sound.Tidal.Transition.waitT f t) i
    jump i = transition tidal True (Sound.Tidal.Transition.jump) i
    jumpIn i t = transition tidal True (Sound.Tidal.Transition.jumpIn t) i
    jumpIn' i t = transition tidal True (Sound.Tidal.Transition.jumpIn' t) i
    jumpMod i t = transition tidal True (Sound.Tidal.Transition.jumpMod t) i
    jumpMod' i t p = transition tidal True (Sound.Tidal.Transition.jumpMod' t p) i
    mortal i lifespan release = transition tidal True (Sound.Tidal.Transition.mortal lifespan release) i
    interpolate i = transition tidal True (Sound.Tidal.Transition.interpolate) i
    interpolateIn i t = transition tidal True (Sound.Tidal.Transition.interpolateIn t) i
    clutch i = transition tidal True (Sound.Tidal.Transition.clutch) i
    clutchIn i t = transition tidal True (Sound.Tidal.Transition.clutchIn t) i
    anticipate i = transition tidal True (Sound.Tidal.Transition.anticipate) i
    anticipateIn i t = transition tidal True (Sound.Tidal.Transition.anticipateIn t) i
    forId i t = transition tidal False (Sound.Tidal.Transition.mortalOverlay t) i
    d1 = p 1 . (|< orbit 0)
    d2 = p 2 . (|< orbit 1)
    d3 = p 3 . (|< orbit 2)
    d4 = p 4 . (|< orbit 3)
    d5 = p 5 . (|< orbit 4)
    d6 = p 6 . (|< orbit 5)
    d7 = p 7 . (|< orbit 6)
    d8 = p 8 . (|< orbit 7)
    d9 = p 9 . (|< orbit 8)
    d10 = p 10 . (|< orbit 9)
    d11 = p 11 . (|< orbit 10)
    d12 = p 12 . (|< orbit 11)
    d13 = p 13
    d14 = p 14
    d15 = p 15
    d16 = p 16
:}

:{
let getState = streamGet tidal
    setI = streamSetI tidal
    setF = streamSetF tidal
    setS = streamSetS tidal
    setR = streamSetR tidal
    setB = streamSetB tidal
:}

-- 3. the functions, and the words ---------------------------------------------

import qualified System.Environment as SDGEnv

import qualified System.Directory as SDGDir

import qualified Data.List as SDGList

:{
let -- this folder (the one BootTidal.hs is in), if the boot cannot find it:
    -- sdgFolderByHand = "/Users/me/Library/Application Support/SuperCollider/downloaded-quarks/superdirt-gui/examples/tidal"
    sdgFolderByHand = ""
    sdgCandidates :: IO [FilePath]
    sdgCandidates = do
      home <- maybe "" id <$> SDGEnv.lookupEnv "HOME"
      appData <- maybe "" id <$> SDGEnv.lookupEnv "LOCALAPPDATA"
      own <- maybe "" id <$> SDGEnv.lookupEnv "SDG_TIDAL"
      let supportDirs = [home ++ "/Library/Application Support/SuperCollider",
                         home ++ "/.local/share/SuperCollider",
                         appData ++ "/SuperCollider"]
          inside = ["downloaded-quarks/superdirt-gui", "Extensions/SuperDirtGUI"]
      return (filter (not . null) [sdgFolderByHand, own]
              ++ [d ++ "/" ++ i ++ "/examples/tidal" | d <- supportDirs, i <- inside])
    sdgSlashed :: String -> String
    sdgSlashed = map (\c -> if c == '\\' then '/' else c)
    sdgHasFunctions :: FilePath -> IO Bool
    sdgHasFunctions dir = SDGDir.doesDirectoryExist (dir ++ "/functions")
    sdgFirst :: [FilePath] -> IO (Maybe FilePath)
    sdgFirst [] = return Nothing
    sdgFirst (d:ds) = do ok <- sdgHasFunctions d
                         if ok then return (Just d) else sdgFirst ds
    -- the .hs files of a folder, by name; none when there is no folder
    sdgHsFiles :: FilePath -> IO [FilePath]
    sdgHsFiles dir = do
      ok <- SDGDir.doesDirectoryExist dir
      names <- if ok then SDGDir.listDirectory dir else return []
      return [dir ++ "/" ++ n | n <- SDGList.sort names, ".hs" `SDGList.isSuffixOf` n]
    -- the names in functions/local/skip.txt, one a line, with or without .hs; # starts a comment
    sdgSkips :: FilePath -> IO [String]
    sdgSkips dir = do
      let f = dir ++ "/functions/local/skip.txt"
          trim = SDGList.dropWhileEnd (== ' ') . dropWhile (== ' ')
          bare n = if ".hs" `SDGList.isSuffixOf` n then take (length n - 3) n else n
      ok <- SDGDir.doesFileExist f
      text <- if ok then readFile f else return ""
      return [bare w | l <- lines text, let w = trim (takeWhile (/= '#') l), not (null w)]
    -- one ghci command that loads every file: a script of one :script a file, in
    -- order (ghci runs the commands a macro returns out of order), so a file with
    -- an error stops only itself, and the error names it
    sdgLoadAll :: String -> IO String
    sdgLoadAll _ = do
      found <- sdgFirst =<< sdgCandidates
      case found of
        Nothing -> return "putStrLn \"SuperDirtGUI: functions/ not found, so neither the words nor the functions are loaded - set sdgFolderByHand in BootTidal.hs, or SDG_TIDAL\""
        Just found' -> do
          let dir = sdgSlashed found'
              name f = reverse (takeWhile (/= '/') (reverse f))
              bare f = take (length (name f) - 3) (name f)
          skips <- sdgSkips dir
          shared <- sdgHsFiles (dir ++ "/functions")
          own <- sdgHsFiles (dir ++ "/functions/local")
          let files = [f | f <- shared ++ own, bare f `notElem` skips]
          let parts = [":script \"" ++ f ++ "\"\nputStrLn \"  " ++ drop (length dir + 1) f ++ "\"\n" | f <- files]
          tmp <- SDGDir.getTemporaryDirectory
          let script = sdgSlashed tmp ++ "/superdirt-gui-boot.ghci"
          writeFile script (concat parts ++ "putStrLn \"SuperDirtGUI: " ++ show (length files) ++ " files loaded from " ++ dir ++ "\"\n")
          return (":script \"" ++ script ++ "\"")
    -- one file by hand, by its name in functions/ (or local/...): :sdgload scenes
    sdgLoad :: String -> IO String
    sdgLoad n = do
      found <- sdgFirst =<< sdgCandidates
      return $ case found of
        Just dir -> ":script \"" ++ sdgSlashed dir ++ "/functions/" ++ n ++ ".hs\""
        Nothing -> "putStrLn \"SuperDirtGUI: functions/ not found\""
:}

:def! sdgloadall sdgLoadAll

:def! sdgload sdgLoad

:sdgloadall

:set prompt "tidal> "
:set prompt-cont ""
