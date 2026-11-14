-- functions/expression.hs - how a note is played: vel, acc, art, expr, and the band's dyn
--
-- the words vel, acc, art, expr, dyn; and human, conduct, cresc, hits.
--
-- Not loaded by the boot file yet: load it once, after Tidal has started,
--
--   :sdgload expression
--
-- or, with a boot file of your own,
--
--   :script "/path/to/superdirt-gui/examples/tidal/functions/expression.hs"
--
-- The words mean the same on every sound - a sample, a drum voice, a synth.
-- SuperCollider (SDGExpression) turns them into the level and length of the
-- note and into each sound's own parameters, as its file says under
-- "expression:". All numbers; the middle value is the sound as it was made.
--
--   vel   0 to 1, 0.8 as made    how hard: each 0.1 is 3 dB, and the colour moves with it
--   acc   -1 to 1, 0 none        an accent on top of vel (1), a ghost note (-1)
--   art   0 to 1, 0.5 as made    short and detached (0) to long and joined (1)
--   expr  0 to 1, 0.5 as made    darker and gentler (0) to brighter and harder (1)
--   dyn   0 to 1, 0.8 neutral    the conductor: added to every note's vel (see conduct)
--
-- A ghci script, not a module: :{ :} around each let.

:{
let vel = pF "vel"
    acc = pF "acc"
    art = pF "art"
    expr = pF "expr"
    dyn = pF "dyn"
:}

:{
let -- a player's hands: each note up to amt x 20 ms early or late, and its
    -- accent up to amt x 0.35 off, different every time. 0.2 is a steady
    -- drummer, 1 a sloppy one:  d3 $ human 0.3 $ s "sdghat*16"
    human :: Pattern Double -> ControlPattern -> ControlPattern
    human amt pat = pat |+ nudge (amt * 0.02 * (rand * 2 - 1))
                        |+ acc (amt * 0.35 * ((0.37 ~> rand) * 2 - 1))
    -- the band's dynamics: every note of every pattern, on every orbit, gets
    -- this added to its vel (0.8 adds nothing). It is a pattern of its own,
    -- so hush stops it where it was: conduct 0.8 to put it back.
    --   conduct "<0.8 1 0.6 0.9>"      conduct (slow 16 $ range 0.5 1 sine)
    conduct :: Pattern Double -> IO ()
    conduct dyns = p "sdgconduct" $ segment 8 (dyn dyns) # s "sdgconduct"
    -- vel going from one value to another over n cycles, again and again: a
    -- crescendo, or a diminuendo when from is the louder
    --   d2 $ s "sdgsnare*8" # cresc 4 0.4 1
    cresc :: Pattern Time -> Pattern Double -> Pattern Double -> ControlPattern
    cresc n from to = vel (slow n $ range from to saw)
    -- a rhythm written as weights: every number is a hit and how hard, ~ a rest
    --   d1 $ hits "sdgkick:1" "1 ~ ~ 0.6 0.9 ~ ~ ~"
    hits :: Pattern String -> Pattern Double -> ControlPattern
    hits sound vels = vel vels # s sound
:}
