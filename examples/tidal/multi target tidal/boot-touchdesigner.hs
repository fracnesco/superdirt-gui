-- boot-touchdesigner.hs - BootTidal.hs, sending to TouchDesigner as well
--
-- Use it instead of ../BootTidal.hs as your Boot Tidal Path (Pulsar: Settings >
-- Packages > tidalcycles; VS Code: the tidalcycles extension). Everything
-- in ../BootTidal.hs is here too - d1 .. d16, every SuperDirtGUI word, the
-- functions - and one word more: td.
--
-- Two targets:
--
--   SuperDirt       every event with an s, as always
--   TouchDesigner   every event with a td word, at /tidal/<td>: td "flash"
--                   arrives at /tidal/flash. An event can have both and go
--                   to both. A pattern with td and no s never reaches
--                   SuperDirt (Tidal drops an event with no s for it)
--
-- A message to TouchDesigner carries every word of its event as name/value
-- pairs: td flash size 0.5 cps 0.5625 cycle 12.25 delta 0.444 orbit 1 ...
-- Your own words travel too: # pF "size" 0.5.
--
-- On time, not early. SuperDirt gets its events about 0.25 s ahead, stamped
-- with the time they must sound, and waits for it. TouchDesigner does not
-- wait: it acts on a message when it arrives, so a stamped message would be
-- drawn a quarter of a second before it is heard. So the TouchDesigner
-- target is Live: Tidal holds each message back and sends it at the moment
-- SuperDirt starts the sound (its latency is SuperDirt's, dirtLatency).
-- Nothing to schedule in TouchDesigner.
--
-- tdAhead sends sooner than that, in seconds: TouchDesigner draws a message
-- in its next frame and the screen shows it a frame or two later, while
-- the sound only has the audio buffer to cross. Start at 0; if the pictures
-- trail the sound, try 0.017 (one frame at 60 fps) to 0.05. Up to 0.25.
--
-- In TouchDesigner: an OSC In DAT on port 10000 (tdPort), and in its
-- callbacks DAT, onReceiveOSC reads the pairs:
--
--   def onReceiveOSC(dat, rowIndex, message, byteData, timeStamp, address, args, peer):
--       words = dict(zip(args[0::2], args[1::2]))   # td, size, cycle, delta ...
--       if address == '/tidal/flash':
--           op('flash').par.value0 = words.get('size', 1)
--       return
--
-- with a Constant CHOP named flash to write into, played by
-- d1 $ td "flash*4" # pF "size" "1 0.4 0.7 0.4"
--
-- This is ../BootTidal.hs with section 1 changed and td added after it: a
-- change to one of them belongs in the other too. It loads the same
-- functions/ (and functions/local/), so it has every word and function.

-- directory lists functions/; a GHC package, hidden until asked for, and asked
-- for before anything is bound (it would unload what is)

:set -package directory

:set -XOverloadedStrings
:set prompt ""

import Sound.Tidal.Context

import System.IO (hSetEncoding, stdout, utf8)

hSetEncoding stdout utf8

-- 1. Tidal, to SuperDirt and to TouchDesigner --------------------------------

:{
let dirtLatency = 0.05 :: Double
    tdAddress = "127.0.0.1"
    tdPort = 10000 :: Int
    tdAhead = 0 :: Double
    tdTarget = Target {oName = "TouchDesigner", oAddress = tdAddress, oPort = tdPort,
                       oLatency = dirtLatency + tdAhead, oSchedule = Live, oWindow = Nothing,
                       oHandshake = False, oBusPort = Nothing}
    -- only events with a td word: the {td} in the address needs one
    tdShape = OSC "/tidal/{td}" (Named {requiredArgs = []})
:}

tidal <- startStream (defaultConfig {cVerbose = True, cFrameTimespan = 1/20}) [(superdirtTarget {oLatency = dirtLatency, oAddress = "127.0.0.1", oPort = 57120}, [superdirtShape]), (tdTarget, [tdShape])]

:{
let -- TouchDesigner: the address an event goes to, /tidal/<td>
    td = pS "td"
:}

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
