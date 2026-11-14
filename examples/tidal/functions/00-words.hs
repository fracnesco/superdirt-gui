-- functions/00-words.hs - every word SuperDirtGUI adds, so sdgcomb 0.4 works for pF "sdgcomb" 0.4
--
-- the synths, the drum voices, the modules, the drum effects, the sample
-- players, the global effects, the tag picker; fx, which sends words to an
-- insert effect by its name. The insert effects' own words are in
-- 01-words-fx.hs, made by ../make-fx-words.scd.
--
-- BootTidal.hs loads every file of this folder when Tidal starts, in name
-- order, so this one comes first. A ghci script, not a module: :{ :} around
-- each let.

-- Numbers are pF, names pS. A word is only heard by the files that have it:
-- docs/library.md lists which synth, player or effect reads each one, with
-- its range.

:{
let -- synths (s "sdgacid", s "sdgpad" ...)
    sdgshape = pF "sdgshape"
    sdgcut = pF "sdgcut"
    sdgq = pF "sdgq"
    sdgenv = pF "sdgenv"
    sdgdecay = pF "sdgdecay"
    sdgaccent = pF "sdgaccent"
    sdgslide = pF "sdgslide"
    sdgglide = pF "sdgglide"
    sdgwave = pF "sdgwave"
    sdgvowel = pF "sdgvowel"
    sdgbreath = pF "sdgbreath"
    sdgdetune = pF "sdgdetune"
    sdgvib = pF "sdgvib"
    sdgvibdelay = pF "sdgvibdelay"
    sdgrate = pF "sdgrate"
    sdgatk = pF "sdgatk"
    sdgrel = pF "sdgrel"
    sdgratio = pF "sdgratio"
    sdgindex = pF "sdgindex"
    sdgsquare = pF "sdgsquare"
    sdgdrive = pF "sdgdrive"
    sdgmove = pF "sdgmove"
    sdgdamp = pF "sdgdamp"
    sdgbright = pF "sdgbright"
    sdgsub = pF "sdgsub"
    sdgchorus = pF "sdgchorus"
    sdgmix = pF "sdgmix"
    sdgwidth = pF "sdgwidth"
    sdgsync = pF "sdgsync"
    sdgsweep = pF "sdgsweep"
    -- drum voices (s "sdgkick:1", s "sdghat" ...): the shared words, docs/drums.md
    sdgfreq = pF "sdgfreq"
    sdgpunch = pF "sdgpunch"
    sdgbend = pF "sdgbend"
    sdgclick = pF "sdgclick"
    sdgtone = pF "sdgtone"
    sdgsnap = pF "sdgsnap"
    sdgnoise = pF "sdgnoise"
    sdgmetal = pF "sdgmetal"
    sdgfb = pF "sdgfb"
    sdgbits = pF "sdgbits"
    sdgwavefold = pF "sdgwavefold"
    sdgcount = pF "sdgcount"
    sdgcurve = pF "sdgcurve"
    sdgspread = pF "sdgspread"
    sdgtail = pF "sdgtail"
    sdgcolor = pF "sdgcolor"
    -- drum voices: the words of one voice each
    sdgbloom = pF "sdgbloom"
    sdgrise = pF "sdgrise"
    sdgwobble = pF "sdgwobble"
    sdgslip = pF "sdgslip"
    sdglen = pF "sdglen"
    sdgwalk = pF "sdgwalk"
    -- modules: an effect on each event that asks for it
    sdgcomb = pF "sdgcomb"
    sdgres = pF "sdgres"
    -- drum effects (modules too, docs/drum-fx.md)
    sdgtrans = pF "sdgtrans"
    sdgtransbody = pF "sdgtransbody"
    sdgboom = pF "sdgboom"
    sdgboomfreq = pF "sdgboomfreq"
    sdgboomdecay = pF "sdgboomdecay"
    sdgbody = pF "sdgbody"
    sdgbodyfreq = pF "sdgbodyfreq"
    sdgbodytype = pF "sdgbodytype"
    sdgbodydecay = pF "sdgbodydecay"
    sdglatex = pF "sdglatex"
    sdglatexfreq = pF "sdglatexfreq"
    sdglatextime = pF "sdglatextime"
    sdgchrome = pF "sdgchrome"
    sdgchromefreq = pF "sdgchromefreq"
    sdgchromefb = pF "sdgchromefb"
    sdgroll = pF "sdgroll"
    sdgrolltime = pF "sdgrolltime"
    sdgrollcurve = pF "sdgrollcurve"
    sdgrollpitch = pF "sdgrollpitch"
    sdggated = pF "sdggated"
    sdggatedtime = pF "sdggatedtime"
    sdgdive = pF "sdgdive"
    sdgdivetime = pF "sdgdivetime"
    -- sample players: the switch picks the player (or # player "sdgwarp")
    player = pS "player"
    sdgwarp = pF "sdgwarp"
    sdgpitch = pF "sdgpitch"
    sdgcloud = pF "sdgcloud"
    sdggrain = pF "sdggrain"
    sdgscatter = pF "sdgscatter"
    sdgrev = pF "sdgrev"
    sdgcross = pS "sdgcross"
    sdgcrush = pF "sdgcrush"
    sdgfold = pF "sdgfold"
    sdgfreeze = pF "sdgfreeze"
    sdghold = pF "sdghold"
    sdglayer = pF "sdglayer"
    sdgonset = pF "sdgonset"
    sdgscan = pF "sdgscan"
    sdgstep = pF "sdgstep"
    sdgscratch = pF "sdgscratch"
    sdgdepth = pF "sdgdepth"
    sdgself = pF "sdgself"
    sdgsmear = pF "sdgsmear"
    -- global effects: sdgspace is in every orbit; the others only once added
    -- to the orbit in the window (the effects tab's add menu)
    sdgspace = pF "sdgspace"
    sdgtime = pF "sdgtime"
    sdgecho = pF "sdgecho"
    sdgechotime = pF "sdgechotime"
    sdgechofb = pF "sdgechofb"
    sdgechoblur = pF "sdgechoblur"
    sdgechodamp = pF "sdgechodamp"
    sdgechomod = pF "sdgechomod"
    sdghole = pF "sdghole"
    sdgholetime = pF "sdgholetime"
    sdgholesize = pF "sdgholesize"
    sdgholedamp = pF "sdgholedamp"
    sdgholediff = pF "sdgholediff"
    sdgholefb = pF "sdgholefb"
    sdgholemod = pF "sdgholemod"
    sdgholerate = pF "sdgholerate"
    sdgjverb = pF "sdgjverb"
    sdgjverbtime = pF "sdgjverbtime"
    sdgjverbsize = pF "sdgjverbsize"
    sdgjverbdamp = pF "sdgjverbdamp"
    sdgjverbearly = pF "sdgjverbearly"
    sdgjverbmod = pF "sdgjverbmod"
    sdgjverblow = pF "sdgjverblow"
    sdgjverbhigh = pF "sdgjverbhigh"
    sdgroom = pF "sdgroom"
    sdgroomtime = pF "sdgroomtime"
    sdgroomsize = pF "sdgroomsize"
    sdgroomdamp = pF "sdgroomdamp"
    sdgroomcut = pF "sdgroomcut"
    sdgshimmer = pF "sdgshimmer"
    sdgshimmertime = pF "sdgshimmertime"
    sdgshimmerfb = pF "sdgshimmerfb"
    sdgshimmerpitch = pF "sdgshimmerpitch"
    sdgshimmerdamp = pF "sdgshimmerdamp"
    -- global effects that need mi-UGens
    sdgmiverb = pF "sdgmiverb"
    sdgmiverbtime = pF "sdgmiverbtime"
    sdgmiverbdamp = pF "sdgmiverbdamp"
    sdgmiverbdiff = pF "sdgmiverbdiff"
    sdgmiverbhp = pF "sdgmiverbhp"
    sdgmiverbfreeze = pF "sdgmiverbfreeze"
    sdgclouds = pF "sdgclouds"
    sdgcloudspit = pF "sdgcloudspit"
    sdgcloudspos = pF "sdgcloudspos"
    sdgcloudssize = pF "sdgcloudssize"
    sdgcloudsdens = pF "sdgcloudsdens"
    sdgcloudstex = pF "sdgcloudstex"
    sdgcloudsrvb = pF "sdgcloudsrvb"
    sdgcloudsfb = pF "sdgcloudsfb"
    sdgcloudsmode = pF "sdgcloudsmode"
    sdgcloudsfreeze = pF "sdgcloudsfreeze"
    sdgrings = pF "sdgrings"
    sdgringspit = pF "sdgringspit"
    sdgringsstruct = pF "sdgringsstruct"
    sdgringsbright = pF "sdgringsbright"
    sdgringsdamp = pF "sdgringsdamp"
    sdgringspos = pF "sdgringspos"
    sdgringsmodel = pF "sdgringsmodel"
    sdgringspoly = pF "sdgringspoly"
    sdgwarps = pF "sdgwarps"
    sdgwarpsfreq = pF "sdgwarpsfreq"
    sdgwarpsalgo = pF "sdgwarpsalgo"
    sdgwarpstimb = pF "sdgwarpstimb"
    sdgwarpsosc = pF "sdgwarpsosc"
    sdgwarpsdrive = pF "sdgwarpsdrive"
    -- picking samples by their tags (s "sdgany", or a bank): docs/sample-tags.md
    sdgtag = pS "sdgtag"
    sdgnot = pS "sdgnot"
    sdgbpm = pF "sdgbpm"
    sdgkey = pS "sdgkey"
    -- helpers the examples use: a speed or sdgpitch from semitones, a
    -- frequency from semitones above 110 Hz
    semi p = fmap (\x -> 2 ** (x / 12)) p
    hz p = fmap (\x -> 110 * 2 ** (x / 12)) p
    -- your own files
    playGrain = pF "playGrain"
:}

-- the insert effects, played from Tidal: right click an insert of the mixer,
-- "listen to tidal", and its tidal name is a sound that moves it
--   d9 $ s "growl*8" # drive1 (range 0 24 sine) # tone 2000 # n "<0 3>"
-- n picks a preset; a menu takes an item's name or its index ("3"). With a
-- sound, fx sends the words to an insert by its name:
--   d1 $ s "bd*4" # fx "growl" (mix "0 1" # tone 800)
:{
let fx :: String -> ControlPattern -> ControlPattern
    fx name = fmap (GHC.Exts.fromList . map (\(k, v) -> (name ++ "_" ++ k, v)) . GHC.Exts.toList)
:}
