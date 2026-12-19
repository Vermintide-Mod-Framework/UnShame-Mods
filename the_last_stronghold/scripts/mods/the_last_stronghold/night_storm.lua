local NightStorm = {}

-- The night is Fortunes of War's (the user, 2026-11-21: "map is a bit too dark - copy the nightime of fortunes of
-- war as well as fortunes of war rain the rain right now is too much"): that mission's main sky-and-light set and
-- three of its lightning sets, copied byte for byte into the map's own environment resource by
-- work/map-sky-sets/build_assets.py. Its ambient light is about twenty times the Keep's thunderstorm set that the
-- night used before, and its sky is two thirds brighter. A map package without those sets (`fallback`) keeps the
-- Keep's storm and the darkening that went with it.
local STORM = { volume = "lotr_hd_thunderstorm", environment = "plaza_night", fallback = "thunder_default_01", priority = 50 }
local FLASHES = {
    strike_a = { volume = "lotr_hd_lightning_strike_01", environment = "plaza_lightning_01", fallback = "lightning_01",
        priority = 70, fade = 0.35 },
    strike_b = { volume = "lotr_hd_lightning_strike_02", environment = "plaza_lightning_02", fallback = "lightning_02",
        priority = 70, fade = 0.45 },
    distant = { volume = "lotr_hd_lightning_distant_01", environment = "plaza_lightning_04", fallback = "thunder_distant_01",
        priority = 60, fade = 0.9 },
}
-- Dials for the night under open sky. NIGHT_VEIL: 0 leaves Fortunes of War's night exactly as the game lights it,
-- 1 puts back the full darkening the old storm had (sky to 22%, mist colour to 23%, light to about 40%).
-- NIGHT_FOG_NEAR and NIGHT_FOG_FAR multiply the thickness of that mission's two fog layers (1 = its own; the near
-- one starts 19 m from the eye, the far one at 578 m).
local NIGHT_VEIL = 0
local NIGHT_FOG_NEAR = 1
local NIGHT_FOG_FAR = 1
-- The same two dials for the morning's fog (Empire in Flames' near layer starts 27 m off and is thick).
local DAY_FOG_NEAR = 1
local DAY_FOG_FAR = 1
-- The most of the night's light an enclosed room takes (the torches light the rooms). Under the old storm a room's
-- ambient tint came to .03, its direct light to .002 and its haze colour to .04; the new night's values are far
-- above that, so they are held to these ceilings, a little above the old levels.
-- (The ambient ceiling is lifted: 10 is above anything the night gives. Held at .05 it cut a covered place's ambient
-- light and reflections to a tenth of the open night's, so every roof with a wall beside it was a dark patch; the
-- user, 2026-11-21: "going from undercover to outside its gets really dark and bright". The two nights' ambient
-- tints are not on one scale, each multiplies its own sky map, so .05 was never "a little above the old level".)
local NIGHT_ROOM_AMBIENT = 10
local NIGHT_ROOM_SUN = .003
local NIGHT_ROOM_HAZE = .06
-- Inside the castle the night is the old one (the user, 2026-11-21, playing the new night with friends: "its toto
-- dark in teh castle now revert the in castle lightingbut its perfect outside"). Fortunes of War's set suits open
-- ground; in an enclosed room its faint direct light and the ceilings above left the halls darker than before.
-- While the local view is enclosed (more shut in than a roof with open sides), the Keep's thunderstorm set that the
-- whole night used before is blended in over the new night by the game's own volume blend, and the room formula
-- works on it as it did, value for value. `enter` and `leave` are shelter levels (0 open sky, .5 a roof with open
-- sides, 1 an enclosed room); `fade` is the seconds the change takes on stepping in or out.
-- The old night comes in only deep under a roof: with a roof overhead and over at least three of the four
-- places sampled around the viewer (shelter 7/8, enter = .85), and it stays until the roof covers only one of
-- them (leave = .7). It used to come in at .6, one step in under any roof: every porch edge, tower top and
-- gate passage switched the whole view, the sky and the field with it, to the old darker night and back
-- within a step or two.
-- `fade` is short: until the old night has blended in, an enclosed corridor is lit by the new night's ambient light
-- (about twenty times a room's) and shows nearly white; the second in-game check (2026-11-22) still caught a pale
-- frame at the rock passage's mouth with a 1.5 s blend.
-- Since 2026-11-22 the enclosed set is no longer the Keep's storm but Fortunes of War's own (the user: "going
-- underover changes the lighting and has the exposure issue - we took the lighting and sky from fortunes of war take
-- exactly how they handle it when going under and in things from that map as well"). That mission's environment
-- carries, beside its night, sets that differ from it in the ambient light alone (a seventeenth of it), one of them
-- with the moon off as well: the same fog, sky, reflections, exposure and eye. `lotr_hd_inside` is a byte-for-byte
-- copy of that one (environment/holly_plaza_01, set 3E4CC56A; work/map-gate-waves/build_env.py). Going in now only
-- dims the ambient light, as walking into a building does in that mission. (The Keep's set changed the fog, the sky,
-- the reflection maps, the motion blur and the exposure with it, and its wide eye blew the fires out under cover.)
local INDOOR = { volume = "lotr_hd_indoor_night", environment = "lotr_hd_inside", priority = 55, fade = .35,
    enter = .85, leave = .6 }
-- Since the evening of 2026-11-22 nothing about the light changes under cover (the user: "no its not right whenever
-- you are undercover it has comepltel differnt lighting and looking out the night turns super dark - i think you are
-- missing something go back to how fortunes of war or any vermitnide 2 map handles is  pleease going through a
-- tunnel or osmething should look the same and see the same lighting and weather"). What was missing: every switch
-- here worked on the whole picture. A camera has one set, one exposure and one light for everything it sees, so a set
-- or a dimmer chosen because the camera stood under a roof darkened the field and the sky seen through the doorway as
-- well. Fortunes of War and the game's other maps keep one set for the whole mission and let walls, roofs, shadows and
-- the lights placed in the level make a tunnel darker. With COVER_LIGHTING false: the open night's set everywhere
-- (INDOOR is never switched on), no room formula by night or by day, no lift, the moonlight units at one level
-- everywhere, and lightning seen and heard under cover as outside. The rain still stops at a roof (its drops would
-- fall through it) and the rain and the wind still sound muffled under one. true puts all of it back.
local COVER_LIGHTING = false
-- Inside or out is now decided once and held (the user, 2026-11-22: "going from inside to outside has bad exposure
-- or walk through a hall way lighting is contantly changing from dark to full bright"). Before, the room light
-- followed the sampled shelter step by step and the old night switched at .85/.7 of its smoothed value, so every
-- arch, window and gap in a passage's roof sent the light and the exposure up and down. A view now counts as inside
-- once the shelter has stayed at or above INDOOR.enter for ROOM.dwell_in seconds, and as outside once it has stayed
-- below INDOOR.leave for ROOM.dwell_out; the room light and the old night follow that, fading in over ROOM.fade_in
-- and out over ROOM.fade_out (time constants, seconds).
-- Going in is quick and coming out is slow. The open night's ambient light is about twenty times a room's, and an
-- enclosed corridor still lit by it shows nearly white: the first in-game test (2026-11-22) caught exactly that
-- picture in the rock passage while the view waited 0.45 s to count as inside. A room now takes one enclosed sample
-- and fades in within about 0.75 s; leaving still needs 0.7 s of open sky, which is what keeps arches and windows
-- from flipping the light.
local ROOM = { dwell_in = .15, dwell_out = .7, fade_in = .25, fade_out = .5 }
-- Auto-exposure. Fortunes of War's night holds the eye to a narrow band (adapted brightness .0025 to .003); the
-- Keep's storm set, blended in for rooms, lets it range from .0009 to .005, so a dark room is shown up to 2.8 times
-- brighter. Coming out, the eye had to climb back down while the open night was already in view: over-exposed for
-- a second or two. The band is now set here from the held inside/outside state: it widens to the room's over
-- EXPOSURE.fade_in seconds on going in and narrows back to the night's within EXPOSURE.fade_out on coming out, so
-- the eye is clamped to the open night's brightness at once. {adaptation speed, lowest, highest}
-- Since 2026-11-22 the eye keeps Fortunes of War's band inside too, as it does in that mission's own buildings.
local EXPOSURE = { open = { 2.0, .0025, .003 }, room = { 2.0, .0025, .003 }, fade_in = 1.5, fade_out = .15 }
-- The ambient tint (red) of Fortunes of War's night and of the Keep's storm: where a blended value lies between
-- them tells how much of the old night is in the view. (The storm's own is .0706; a hair above it, so that a
-- room fully on the old night reads as exactly that.)
local AMBIENT_NEW, AMBIENT_OLD = 1.543, .072
-- The night's rooms are lit by the enclosed set alone (INDOOR): 0 keeps the room formula below off under Fortunes of
-- War's night, as that mission does; 1 puts it back. It still comes in with the daybreak (DAY_ROOM_*).
local NIGHT_ROOM_FORMULA = 0
-- Whether the enclosed set is the old night (the Keep's storm), which the shading below measures and darkens.
local INDOOR_OLD_NIGHT = INDOOR.environment == "thunder_default_01"
-- The least of the open night's ambient light a place under cover keeps at night. Fortunes of War's enclosed set
-- keeps a seventeenth (.059), which in that mission's lamp-lit buildings is enough; the castle's tunnels and halls have
-- far fewer lights, and the user found them "like pitch black walking through tunnels and going under things"
-- (2026-11-22). The ambient light is lifted to this share as the enclosed set blends in; the exposure stays the
-- night's, so nothing pumps. Before, the Keep's set lit rooms at about a twentieth and the wide eye brightened them.
local NIGHT_INSIDE_SHARE = .25
-- Read each frame from here, so a photo tour can compare levels in one run (night_storm.dials).
local DIALS = { inside_share = NIGHT_INSIDE_SHARE }
-- The steady night's blue sunlight and sky brightness and a full strike's, for reading how far a flash is blended
-- in: Fortunes of War's sets, and the Keep's for the fallback. The steady levels sit a hair above the sets' own
-- (.00727 and .45304) so that the steady night reads as no flash at all.
local FLASH_LEVELS = { plaza = { .0073, .277, .4531, 1.789 }, keep = { .027, .416, .273, .613 } }
local FLASH_ORDER = { "strike_a", "strike_b", "distant" }
-- Daybreak, once Sauron has fallen: the storm blends over DAWN.fade seconds into Empire in Flames' day (the user,
-- 2026-11-21: "switch to the day time at theend to the one from empire of flames"), with that mission's own
-- sunlight, ambient light, haze, colour table, light shafts and sun flare: a byte-for-byte copy of its main set in
-- the map's own environment resource (MAP_ENVIRONMENT). The day before it was Athel Yenlui's (`previous`, still in
-- the resource: put its name in `environment` to have it back).
-- The rain and the lightning stop. Only the place of the sun is the map's own:
-- it keeps its bearing just to the left of the Horn Tower as seen from the way out on the field, at about the
-- height of the tower's top from there (Athel Yenlui's own sun stands at 53 degrees), so its shafts break past
-- the tower. A map package without that resource falls back to the Keep's evening set and its low sun.
local DAWN = { volume = "lotr_hd_daybreak", environment = "ussingen_day", previous = "athel_yenlui_day",
    fallback = "evening_default_02", priority = 90, fade = 16 }
local MAP_ENVIRONMENT = "levels/the_last_stronghold/environment/the_last_stronghold"
-- Compass bearing from the field towards the sun (degrees from +x, anticlockwise) and its height above the horizon.
-- The Horn Tower stands at bearing -114 from the way out and is 6 degrees wide either side; its top is 43 degrees up.
local DAWN_SUN_BEARING = -104.4
local DAWN_SUN_HEIGHT = 44
local FALLBACK_SUN_HEIGHT = 26
-- The most daylight an enclosed room takes. Athel Yenlui's ambient light is nine times the old evening's and its
-- sun nine times as strong, so the night's room formula alone would floodlight the halls. A room's light rises
-- with the daybreak until it reaches these ceilings and stays there, while the full day shows through doors and
-- windows. For scale: ambient tint in a room was .03 in the storm and .07 under the old sunrise; direct light
-- .002 and .008; the haze colour .04 and .67.
local DAY_ROOM_AMBIENT = .12
local DAY_ROOM_SUN = .012
local DAY_ROOM_HAZE = .7
-- Morning mist lying on the field under the day sky, as a share of the night mist's thickness. The day's haze is
-- about three times as bright as the old evening's, so the mist is thinner by as much.
local DAY_MIST = .15
-- Dials. 1 leaves the game's own sunlight and sky brightness for that set.
local DAWN_SUN_SCALE = 1
local DAWN_SKY_SCALE = 1
-- Morning mist lying on the field, as a share of the night mist's thickness.
local DAWN_MIST = .4
-- The rain thins out over this many seconds and stops falling after the first six tenths of it.
local DAWN_RAIN_FADE = 10
local DAWN_WIND = .45
-- This level has no sky dome of its own, so what showed as sky was the flat colour of the distant fog: a
-- featureless plane that breaks into coloured bands when it is dark and glares white-violet when it is bright
-- (the playtest of November 20). The Keep's own sky dome is put up when the level starts and stays for the whole
-- mission, so the storm and the morning both have the game's real sky behind them: the same unit and cloud
-- texture the Keep itself shows under these weather sets. It carries no moon. The storm's darkening of the sky
-- applies to it as it did to the flat sky.
local SKY_DOME = "units/skydome/skydome_hdr"
-- Dial: 1 leaves the night sky at the storm's own darkness (22% of the game's level for this weather).
local NIGHT_SKY_SCALE = 1
-- The clouds may brighten to at most this many times their steady night level during lightning. Distant sheet
-- lightning would otherwise light them almost four times over.
local FLASH_DOME = 2
-- Lightning. A strike used to lift the whole storm darkening for a moment: the flat sky and the mist jumped to
-- 4.3 times their night brightness, the rain-filled air lit up with the strike, and the moonlight units flashed
-- to sixteen times their level, which from a dark courtyard filled the screen with the same white-violet glare.
-- A flash now lifts the sky and mist colour by FLASH_SKY of the way (1.7 times), lights the air at FLASH_AIR and
-- the ground at FLASH_LIGHT of the strike's full strength. 1 restores the old flash.
local FLASH_SKY = .2
local FLASH_AIR = .3
local FLASH_LIGHT = .5
local VOLUME_RADIUS = 5000

local RAIN_EFFECT = "fx/environment_rain_01"
-- Fortunes of War's rain (the game's fx/environment_rain_heavy_02): one emitter rains thin streaks over a 15 m circle (100 a second) with a few large drifting sheets.
-- The Keep's effect above is made to be used once, around the camera (1000 streaks a second within 8 m); the map
-- used to put up to twenty-one of them around the viewer, some forty times the rain of this one, which also cost
-- frame rate. An emitter stands on every RAIN_CELL_STEP-th cell of the 12 m rain grid, RAIN_HEIGHT above the ground.
local PLAZA_RAIN = "fx/environment_rain_heavy_02"
local RAIN_CELL_STEP = 2
local RAIN_HEIGHT = 8
-- The shipped mod's embers and splashes were effects of its own, which can't be ported: these are the game's
local EMBER_EFFECT = "fx/burning_flakes_falling_01"
local EMBER_HEIGHT = 4
local SPLASH_EFFECT = "fx/environment_rain_splash_land_01"
local MUD_SPLASH = "fx/environment_rain_splash_land_02"
local FIRE_EFFECT = "fx/torch_08"
-- The game's own ground fog: each emitter fills a 10 m square with large, slowly drifting sprites.
-- The billow is the tall rolling bank (5 to 6 m sprites), the wisp the low streaks (5 to 6 m wide, 2 m high).
local FOG_BILLOW = "fx/ground_fog_01"
local FOG_WISP = "fx/ground_fog_04"
-- Burning debris on the field, so the fog and the ranks around it catch firelight. Each fire is the game's own
-- one-metre ground fire or campfire with a flickering fire light above it, seated on the ground found beneath it.
-- Four burn in front of the ranks, one on each flank and three just behind the spawn line. {x, y, kind}
local GROUND_FIRE = "fx/environment_fire_1m"
local CAMP_FIRE = "fx/environment_fire_camp"
local FIELD_FIRES = {
    {-14, 15.5, "ground_fire"}, {2, 14.5, "camp_fire"}, {18, 15.5, "ground_fire"}, {31, 16, "camp_fire"},
    {-25, 26, "camp_fire"}, {37.5, 26, "ground_fire"},
    {-11, 35.5, "ground_fire"}, {11, 35.8, "camp_fire"}, {21.5, 35.5, "ground_fire"},
}
local FIELD_FIRE_LIGHT_HEIGHT = 1.2
local FIELD_FIRE_LIGHT_SCALE = 1.25

-- The passage above the cliff stair (the arch beside the cliff, the short vaulted bend behind it and the rock
-- tunnel that comes out above the courtyard) burns from end to end once the party has gone through it, so nobody
-- wonders why the enemy does not follow that way. It is only a picture: flames, smoke, firelight and a fire sound,
-- with nothing that hurts or blocks anyone. Each player's game lights it for itself from the stage the host sends.
-- It is lit when the party is on its way to the gate and every hero has come through it (none inside it or still on
-- the courtyard side of it, PASSAGE_BEHIND), or at the latest when the gate defence starts, and it burns for the rest
-- of the mission.
-- {x, y} along the middle of the passage floor, from the arch (south) to the tunnel mouth (north).
local PASSAGE_FIRES = {
    {-37.99, -64.76}, {-39.75, -63.00}, {-41.45, -61.20},
    {-41.73, -58.0}, {-41.73, -54.5}, {-41.73, -51.0}, {-41.73, -47.5}, {-41.73, -45.2},
}
-- Low ground flames between the big ones, a little to either side. {x, y}
local PASSAGE_EMBERS = {
    {-38.55, -64.45}, {-40.35, -61.95}, {-42.15, -59.7}, {-41.3, -56.2}, {-42.15, -52.8}, {-41.3, -49.2}, {-42.1, -46.3},
}
-- {x, y, metres above the floor}: where the smoke leaves the passage at either end.
local PASSAGE_SMOKE = { {-37.55, -65.75, 2.3}, {-41.73, -44.1, 2.3} }
-- Firelight: the numbers of the big fires above that carry a light, its height and its strength against the
-- game's own large fire light.
local PASSAGE_LIGHTS = { 1, 3, 5, 8 }
local PASSAGE_LIGHT_HEIGHT = 1.5
local PASSAGE_LIGHT_SCALE = 1.8
local PASSAGE_FLOOR = 21.55
-- Any hero with their feet in this box is still in the passage. {x min, y min, z min, x max, y max, z max}
local PASSAGE_BOX = {-43.4, -67.3, 20.6, -36.2, -43.6, 25.6}
-- Where a hero has not come through yet (the user, 2026-11-23: "if one person go through the hallway to the next
-- checkpoint and fire block some people cant make it through", then "make it so all plaayers ahve to pass through to
-- blockw ith fire please"): the courtyard behind the Deeping Wall with the cliff stair and the rock beside it (east of
-- x -33, south of y -10), the landing at the cliff stair's top with the corridor to the arch, and the passage itself.
-- From any of them the only way on to the gate is through the passage. siege_army.lua's passage_box, the same boxes.
local PASSAGE_BEHIND = { {-33, -110, -20, 60, -10, 30}, {-38.6, -80.5, 17, -31.0, -64.4, 24}, PASSAGE_BOX }
local function behind_passage(p)
    for _, b in ipairs(PASSAGE_BEHIND) do
        if p.x >= b[1] and p.y >= b[2] and p.z >= b[3] and p.x <= b[4] and p.y <= b[5] and p.z <= b[6] then return true end
    end
    return false
end
local PASSAGE_FLAME = "fx/environment_fire_1m"
local PASSAGE_SMOKE_EFFECT = "fx/environment_smoke_rising_02"
local PASSAGE_SOUND = "Play_props_lamp_oil_fire"
local PASSAGE_CHECK_INTERVAL = .25
-- Once it burns the passage is closed (the user, 2026-11-22: "when players cross into the next section and the fire
-- comes on they should not be able to go back through it"): the game's invisible one-metre blocks, PASSAGE_SEAL_LEVELS
-- high, across its tunnel mouth over the courtyard (the side the party leaves by) and across its arch by the cliff.
-- A hero still behind it when it lights (the gate's defence lights it regardless) is never shut out: their own game puts
-- the blocks up only once they have come through, alive (not while dead, nor after a respawn behind it). {x, y, yaw degrees}
local PASSAGE_SEALS = {
    {-42.30, -44.80, 0}, {-41.30, -44.80, 0},
    {-37.64, -64.41, 45}, {-38.34, -65.11, 45}, {-37.99, -64.76, 45},
}
local PASSAGE_SEAL_LEVELS = 3
local PASSAGE_SEAL_UNIT = "units/whitebox/whitebox_cube_1x1_invis_mover_blocker"
-- Stages of the fortress defence during which the party is still coming up to or through the passage.
local PASSAGE_AHEAD = { stairs = true, hallway = true }

-- Beside the left pier of that arch the corridor wall has no outer face, and through the slit between the pier and
-- the cliff the game drew nothing: one saw the sky and the corridor's torchlight. One of the game's own boulders
-- stands in the pocket and closes it. It stops 9 cm short of the wall's inner face, so nothing shows inside.
-- geometry/tune.py tried 72 placements against every standing place in front of the arch; this one leaves none
-- of the 3,574 see-through sight lines.
local ROCK_PLUGS = {
    { unit = "units/rock/boulders_sharp/rock_boulder_sharp_02", position = {-39.596, -66.665, 23.6},
      rotation = {0, 0, .92388, .38268}, scale = 2.1 },
}

-- The north ridge beyond the battlefield (the mountain the user circled from the courtyard spur, 2026-11-22),
-- the mountain right of it (the valley's east side) and the ridge's foot above the battlefield are dressed with
-- Festering Ground's own rock formations, set out the way that mission builds its far mountains: upright, sunk
-- into the slope, smaller near the battlefield. The units are the mission's own, copied into the map's package
-- with their materials (work/map-festering-rocks/build_payload.py); every figure below is written by
-- work/map-festering-rocks/make_script.py from rocks.json (place.py, then place2.py to place4.py, the last
-- for the far mountain behind the ridge).
local RIDGE_ROCK_UNITS = {
    "levels/the_last_stronghold/units/festering/rock_block_big",
    "levels/the_last_stronghold/units/festering/rock_block_wide",
    "levels/the_last_stronghold/units/festering/rock_boulder",
    "levels/the_last_stronghold/units/festering/rock_ridge",
    "levels/the_last_stronghold/units/festering/rock_spire_a",
    "levels/the_last_stronghold/units/festering/rock_spire_b",
    "levels/the_last_stronghold/units/festering/rock_steps",
    "levels/the_last_stronghold/units/festering/rock_wall_long_a",
    "levels/the_last_stronghold/units/festering/rock_wall_long_b",
}
-- formation, where its origin stands (x y z), its turn (quaternion x y z w), its size
local RIDGE_ROCKS = {
    {3, -92.193, 120.161, 103.768, -0.05254, -0.00135, 0.74511, 0.66487, 6.416},
    {9, -72.164, 91.038, 18.132, 0.02207, -0.0136, 0.73305, 0.67968, 4},
    {6, 74.554, 124.239, 30.864, 0.01033, -0.04107, 0.43812, 0.89792, 7.963},
    {7, -20.212, 141.793, 68.28, 0.02351, -0.00327, -0.0329, 0.99918, 5.588},
    {7, -60.57, 129.128, 74.797, -0.03435, -0.00034, 0.11771, 0.99245, 7.276},
    {6, -60.056, 99.036, 33.509, 0.03607, -0.00487, -0.48974, 0.87111, 4.328},
    {7, -2.813, 142.591, 75.696, -0.01832, -0.01065, -0.32634, 0.94501, 5.135},
    {7, -109.738, 110.713, 58.319, 0.03014, -0.04132, 0.93311, 0.35593, 4.85},
    {1, -32.931, 111.255, 35.531, -0.00291, 0.04918, 0.59217, 0.8043, 4},
    {1, 26.025, 119.391, 41.278, 0.02626, 0.0306, 0.66698, 0.74398, 4},
    {1, -47.942, 97.9, 14.617, 0.03239, 0.02718, 0.60054, 0.79848, 4},
    {2, -84.016, 99.26, 38.329, -0.00233, 0.03666, 0.16905, 0.98492, 4.037},
    {3, 19.12, 162.857, 130.711, 0.03348, -0.03083, -0.40663, 0.91246, 6.384},
    {3, 17.67, 153.173, 113.881, -0.02871, -0.01173, -0.01645, 0.99938, 5.108},
    {7, 3.631, 108.478, 44.728, 0.00582, 0.04096, 0.98081, 0.19051, 4.797},
    {3, -96.357, 100.848, 66.629, -0.02046, -0.02556, -0.25376, 0.96671, 4},
    {7, -85.839, 75.62, 8.551, 0.04222, 0.01682, -0.99852, 0.02976, 4.161},
    {3, -80.678, 89.782, 39.107, 0.02459, 0.0313, 0.89345, 0.44739, 4},
    {7, -5.71, 92.631, 32.467, 0.02866, -0.03016, -0.98557, 0.16409, 4},
    {3, -9.78, 77.052, 33.591, 0.02338, 0.05343, 0.34501, 0.93679, 4},
    {7, -83.406, 101.978, 47.023, 0.0211, 0.03347, -0.98387, 0.17447, 4},
    {7, 53.015, 83.635, 13.719, -0.00705, 0.03917, -0.39092, 0.91956, 4.077},
    {5, -97.119, 86.678, 37.435, -0.00222, 0.01775, 0.81995, 0.57215, 4.505},
    {7, -73.424, 70.798, 4.866, -0.01877, 0.01384, 0.34344, 0.93888, 4},
    {7, -47.333, 109.427, 57.78, -0.01855, -0.02888, -0.99496, 0.09423, 4.324},
    {7, 54.811, 109.989, 36.75, -0.0055, -0.04274, -0.31383, 0.9485, 4},
    {7, 45.472, 77.687, 6.051, -0.02435, -0.00957, -0.99477, 0.09871, 4.222},
    {7, 33.941, 102.315, 25.485, -0.00838, 0.01029, 0.95503, 0.29621, 4.679},
    {7, -39.49, 150.51, 68.233, -0.01789, 0.02001, -0.45199, 0.89162, 7.846},
    {7, -91.821, 111.054, 64.792, -0.04586, 0.03119, 0.29541, 0.95376, 6.297},
    {6, 4.571, 76.127, 7.402, -0.02895, 0.02845, 0.51785, 0.85451, 4.109},
    {3, -14.32, 159.736, 125.574, -0.01385, -0.00723, -0.81528, 0.57886, 5.888},
    {7, 13.819, 144.015, 81.799, 0.01979, -0.0534, -0.49289, 0.86823, 5.701},
    {3, -33.811, 156.99, 131.928, -0.00427, -0.01245, -0.68197, 0.73126, 6.117},
    {3, 50.717, 54.35, 18.183, -0.0078, 0.0436, -0.19246, 0.9803, 4},
    {3, -10.617, 154.115, 100.934, -0.00519, 0.00174, -0.99998, 0.00367, 6.592},
    {5, -149.904, 144.367, 51.981, -0.03998, -0.01974, 0.12499, 0.99116, 10.922},
    {3, -4.83, 72.274, 18.678, 0.02198, 0.01573, 0.79151, 0.61055, 4},
    {7, -61.163, 79.387, 5.214, 0.01665, -0.02305, 0.90468, 0.42515, 4},
    {3, 21.319, 75.74, 18.582, 0.03655, 0.00852, -0.28966, 0.95639, 4},
    {8, -27.702, 85.744, 12.867, 0.02716, 0.00012, -0.82108, 0.57017, 4},
    {7, -142.797, 127.147, 73.622, -0.00254, 0.01274, -0.27957, 0.96004, 7.352},
    {6, -179.71, 115.064, 30.64, -0.04454, -0.00919, -0.73782, 0.67346, 11.429},
    {3, -46.417, 150.166, 117.308, 0.01211, -0.04545, -0.71819, 0.69426, 7.176},
    {7, -22.08, 91.062, 24.715, 0.01875, -0.00354, -0.30099, 0.95344, 4},
    {3, -94.953, 55.743, 25.22, -0.0414, -0.01278, -0.97542, 0.21605, 4},
    {7, -120.576, 124.443, 68.571, 0.03224, 0.02223, -0.97846, 0.20269, 5.835},
    {7, 97.422, 22.487, 53.286, -0.00174, -0.05044, -0.56445, 0.82392, 3.864},
    {5, 96.008, 41.563, 66.536, 0.00216, -0.01974, -0.02442, 0.9995, 4.394},
    {5, 86.836, 8.63, 41.278, 0.02942, 0.0168, 0.29071, 0.95621, 3.135},
    {1, 87.203, 38.618, 38.565, 0.03358, 0.00553, 0.0599, 0.99762, 1.757},
    {3, 67.871, 7.728, 15.763, -0.00451, -0.04417, 0.30753, 0.9505, 1.6},
    {4, 78.982, 41.193, 31.697, -0.00753, -0.00414, 0.96069, 0.27749, 1.89},
    {8, 78.835, -1.983, 19.491, 0.01923, -1e-05, 0.96051, 0.27759, 1.5},
    {3, 87.859, -1.238, 40.578, 0.02104, -0.04352, 0.78748, 0.61444, 1.993},
    {7, 78.878, 14.56, 22.655, 0.0443, 0.01953, -0.55865, 0.82799, 2.156},
    {7, 82.633, -5.764, 25.087, 0.01269, -0.00101, -0.60446, 0.79654, 2.455},
    {8, 75.246, 1.11, 15.03, -0.01917, -0.03249, -0.98253, 0.18226, 1.5},
    {1, 84.728, 18.855, 27.826, 0.00904, 0.02976, -0.94046, 0.33848, 1.805},
    {6, 72.566, 19.75, 7.874, -0.00714, 0.02408, -0.98656, 0.16146, 2.934},
    {4, 79.467, 3.733, 23.269, 0.0556, 0.02221, 0.90663, 0.41767, 1.626},
    {7, 107.181, -11.348, 54.578, 0.05425, 0.00588, 0.7106, 0.70148, 5.025},
    {6, 126.217, -90.709, 63.185, 0.01267, 0.01, -0.10212, 0.99464, 6.023},
    {5, 149.164, -62.121, 63.131, -0.03973, -0.01813, 0.99904, 0.00202, 9.25},
    {7, 114.047, 6.898, 66.995, -0.01011, 0.0104, -0.70086, 0.71315, 5.642},
    {7, 90.112, 23.938, 44.65, -0.00512, -0.0106, -0.44699, 0.89446, 3.134},
    {7, 128.316, -46.619, 58.55, -0.02283, -0.00405, 0.45635, 0.8895, 5.991},
    {1, 85.45, 50.75, 36.591, -0.0046, -0.04047, -0.29959, 0.9532, 1.542},
    {3, 98.435, -12.765, 54.362, 0.00497, -0.00952, -0.57349, 0.81914, 2.416},
    {7, 93.549, -3.076, 38.263, -0.00753, -0.03901, 0.6976, 0.71539, 4.125},
    {3, -91.96, 68.65, 27.036, -0.03033, 0.02979, 0.94093, 0.33591, 2.55},
    {3, -89.062, 74.332, 36.099, 0.01867, 0.01809, 0.88527, 0.46434, 2.547},
    {7, 117.461, -75.884, 50.543, -0.00978, -0.04208, 0.96463, 0.26006, 4.414},
    {9, 73.119, 49.02, 32.362, -0.00989, -0.00944, -0.99359, 0.1122, 1.5},
    {7, 52.954, -19.688, 10.915, 0.0604, 0.0069, -0.62891, 0.7751, 1.685},
    {3, 75.466, 6.915, 23.896, 0.01256, -0.01139, -0.95573, 0.29374, 1.694},
    {7, 115.889, -35.749, 53.349, -0.01289, 0.01063, 0.72856, 0.68478, 3.894},
    {3, 147.668, -42.192, 110.951, -0.0429, 0.02263, -0.99853, 0.02413, 6.066},
    {3, -49.444, 69.43, 14.299, -9e-05, 0.03876, 0.76964, 0.6373, 2.29},
    {7, 66.422, 27.345, 12.151, -0.04132, 0.00848, -0.63413, 0.77207, 2.861},
    {3, 83.96, -55.646, 46.541, 0.00493, 0.00646, -0.99502, 0.09936, 2.841},
    {3, 81.335, 57.435, 49.307, 0.02728, 0.01409, 0.95197, 0.30466, 3.374},
    {3, -33.207, 67.827, 20.216, 0.02289, -0.03979, -0.33982, 0.93937, 2.074},
    {3, -35.056, 64.809, 10.898, -0.02392, 0.02927, 0.72252, 0.69032, 1.5},
    {3, 29.426, 67.459, 10.148, 0.02908, 0.01336, 0.06549, 0.99734, 1.901},
    {7, 22.483, 68.761, 5.947, -0.01672, -0.02618, 0.93301, 0.3585, 1.5},
    {7, 68.988, -34.11, 21.987, 0.01106, -0.01482, -0.69256, 0.72112, 1.73},
    {2, 51.857, -24.144, 11.63, -0.01702, 0.01216, 0.71111, 0.70277, 1.5},
    {3, -43.675, 67.975, 8.28, 0.00558, -0.03267, -0.77988, 0.62505, 1.5},
    {3, 70.778, 64.305, 39.909, -0.03414, 0.02446, -0.88696, 0.45993, 3.377},
    {5, 67.995, 50.553, 26.787, 0.00844, -0.00467, 0.24161, 0.97032, 3.075},
    {5, 139.304, -32.128, 55.783, 0.01384, -0.02986, -0.62198, 0.78234, 8.083},
    {3, -85.902, 58.954, 13.472, 0.02954, 0.02924, -0.19031, 0.98084, 2.791},
    {7, 51.47, -37.296, 4.066, 0.0251, -0.02524, -0.34377, 0.93838, 1.5},
    {7, 72.224, 39.641, 20.196, -0.02681, -0.02772, -0.46502, 0.88446, 3.218},
    {5, 57.753, 25.191, 17.313, -0.0122, -0.02006, 0.13958, 0.98993, 2.561},
    {3, -22.962, 66.666, 14.608, -0.01521, 0.01827, -0.58195, 0.81288, 1.5},
    {7, 103.237, 14.062, 56.032, 0.02719, -0.02408, -0.52326, 0.8514, 4.713},
    {3, 68.357, -4.601, 17.813, 0.04125, -0.00718, -0.74386, 0.66702, 1.784},
    {6, -18.698, 68.306, 5.393, -0.02155, 0.01003, 0.76448, 0.64421, 3.201},
    {3, 45.373, 69.633, 10.086, 0.01058, -0.03166, -0.74593, 0.66518, 1.865},
    {7, 63.518, 18.904, 4.595, -0.0415, 0.00628, 0.91751, 0.3955, 1.5},
    {7, 66.693, 12.348, 7.38, -0.0401, -0.00579, 0.25036, 0.96731, 1.5},
    {7, -84.932, 52.346, 2.02, 0.02306, 0.02095, -0.88395, 0.46654, 1.656},
    {8, 61.513, -35.776, 11.246, 0.03787, -0.00604, -0.98045, 0.19297, 1.5},
    {2, 74.209, -47.195, 25.422, 0.00075, -0.02528, -0.79308, 0.60859, 2.069},
    {3, 109.258, -34.192, 51.505, 0.00151, -0.04554, 0.90496, 0.42305, 4.494},
    {5, 70.036, -22.527, 35.671, 0.0136, -0.01032, -0.98774, 0.15516, 4.571},
    {1, 58.616, -24.952, 10.369, 0.01569, -0.00953, 0.50277, 0.86422, 1.5},
    {7, 136.296, -120.318, 61.02, -0.01335, 0.00907, -0.99915, 0.03781, 8.91},
    {7, 68.701, -43.229, 18.414, -0.0134, 0.00025, -0.92432, 0.38138, 2.099},
    {6, 69.359, -39.807, 19.111, -0.04365, 0.0082, -0.93274, 0.3578, 3.228},
    {5, 116.4, -107.816, 74.123, -0.02329, 0.00744, -0.3087, 0.95084, 7.106},
    {5, 79.017, -64.144, 18.471, -0.03522, 0.01393, -0.81991, 0.57123, 5.709},
    {7, -65.937, 66.926, 4.104, 0.02583, 0.02558, 0.93317, 0.3576, 2.991},
    {7, 14.259, 64.42, 6.672, -0.00866, -0.01817, 0.95846, 0.28453, 1.5},
    {6, 45.557, 58.386, -1.526, 0.00224, 0.02783, 0.20144, 0.9791, 1.575},
    {2, -82.437, 63.465, 1.763, -0.03657, -0.01808, 0.53874, 0.84148, 1.5},
    {7, 45.093, 52.823, 0.924, 0.00111, -0.01049, 0.25488, 0.96692, 1.765},
    {7, -30.265, 66.958, 3.224, 0.00121, 0.02955, -0.99116, 0.12937, 1.973},
    {3, 1.197, 70.093, 10.621, -0.01436, -0.03697, 0.76114, 0.64737, 1.958},
    {6, -8.768, 64.848, -2.894, 0.01529, -0.02924, 0.92548, 0.37736, 1.5},
    {3, 25.912, 70.62, 24.268, 0.01005, 0.02532, -0.03032, 0.99917, 2.111},
    {3, -24.345, 64.762, 8.914, -0.04215, 0.01545, 0.47806, 0.87718, 1.5},
    {7, 30.518, 71.47, 8.681, 0.00257, -0.0124, 0.78846, 0.61496, 2.425},
    {9, 42.834, 68.783, -0.281, 0.01472, -0.04129, 0.6063, 0.79402, 1.5},
    {3, 27.658, 65.675, 5.098, 0.00094, 0.03413, 0.27085, 0.96201, 1.529},
    {3, -25.799, 60.439, 8.675, 0.03001, -0.01168, 0.5581, 0.82915, 1.5},
    {3, 2.685, 67.371, 5.843, 0.03309, -0.01372, -0.79742, 0.60235, 1.5},
    {7, -38.343, 65.855, 0.724, 0.03127, 0.04338, -0.99836, 0.02033, 1.5},
    {2, -39.129, 76.957, 11.232, -0.0224, -0.02924, 0.93832, 0.3438, 2.343},
    {3, -17.542, 59.951, 6.451, 0.00671, 0.03303, -0.23497, 0.97142, 1.5},
    {2, 48.915, 65.915, 4.486, 0.01053, -0.04064, -0.37578, 0.92576, 1.684},
    {7, -70.877, 64.744, 0.392, 0.01122, 0.01197, 0.10113, 0.99474, 1.5},
    {3, -38.866, 68.133, 14.978, 0.04065, -0.01346, -0.74468, 0.66604, 2.826},
    {3, 10.482, 64.486, 9.008, 0.01019, 0.03383, -0.15877, 0.98668, 1.5},
    {3, -2.768, 66.865, 8.661, 0.00985, 0.04866, -0.70615, 0.70632, 1.5},
    {3, 193.537, 189.051, 175.368, -0.01885, -0.04299, 0.54895, 0.83454, 10.499},
    {6, 172.746, 279.24, 35.969, -0.02014, -0.04461, 0.49185, 0.86931, 21},
    {7, 68.074, 1.612, 8.626, -0.0355, 0.01455, -0.74238, 0.66888, 1.5},
    {1, 182.025, 174.722, 96.198, -0.01941, -0.03829, -0.96991, 0.23965, 5.264},
    {3, 178.567, 249.012, 242.316, 0.00218, 0.04659, 0.6302, 0.77503, 12.359},
    {3, 163.471, 231.384, 217.891, 0.01883, 0.01029, -0.83489, 0.55001, 10.382},
    {3, 165.966, 188.498, 175.681, 0.03492, -0.00503, 0.37543, 0.92618, 9.766},
    {3, 180.517, 179.666, 147.971, -0.017, -0.03482, -0.97573, 0.21551, 8.994},
    {7, 165.656, 163.645, 66.746, 0.00181, 0.00371, -0.99595, 0.08981, 9.472},
    {1, 66.868, 261.67, 112.955, -0.02697, -0.01072, -0.27431, 0.9612, 6.249},
    {7, 152.704, 178.46, 92.272, 0.03308, -0.00576, -0.46142, 0.88655, 8.913},
    {7, 101.102, 272.372, 114.411, 0.02994, -0.01708, -0.87478, 0.4833, 13.776},
    {2, 147.274, 194.654, 133.168, -0.01564, 0.04377, 0.86557, 0.49863, 7.763},
    {7, 212.069, 157.315, 111.233, -0.01546, -0.03497, 0.92535, 0.37718, 11.604},
    {3, 79.175, 277.819, 197.261, -0.01873, 0.02385, -0.82012, 0.57138, 13.377},
    {9, 138.648, 231.062, 157.64, 0.04001, 0.00709, 0.36538, 0.92997, 8.716},
    {7, 30.297, 148.617, 87.227, -0.0026, -0.01203, 0.51193, 0.85894, 6.142},
    {3, 108.506, 29.16, 88.841, 0.03406, 0.01572, 0.13941, 0.98952, 4.377},
    {3, 151.117, -79.35, 121.383, -0.02418, 0.00892, 0.99393, 0.10699, 5.585},
    {7, 80.482, 34.258, 31.626, -0.00672, -0.00366, -0.67625, 0.73663, 2.736},
    {1, 135.58, 172.002, 86.075, 0.03074, -0.03064, -0.79939, 0.59924, 3.952},
    {1, 193.34, 151.656, 82.588, -0.01422, -0.03392, -0.9553, 0.29334, 4.845},
    {2, 132.445, 192.482, 117.815, 0.00735, -0.03122, 0.91275, 0.40725, 7.962},
    {3, 129.027, 251.623, 215.881, -0.05195, 0.00965, 0.67318, 0.73759, 10.393},
    {7, 176.776, 145.021, 26.912, 0.02761, 0.02393, 0.8587, 0.51117, 11.489},
    {3, 113.249, -82.714, 72.287, 0.00388, 0.0096, -0.36508, 0.93092, 3.916},
    {3, 104.628, -95.662, 55.621, 0.00962, 0.03722, 0.94668, 0.31986, 4.151},
    {3, 128.711, 161.921, 88.316, 0.02006, 0.03167, 0.44618, 0.89416, 6.701},
    {1, 99.627, 225.285, 112.605, -0.0045, 0.02827, -0.72136, 0.69197, 5.672},
    {7, 94.251, 15.268, 46.585, -0.02037, -0.02044, 0.88816, 0.45863, 3.038},
    {4, 126.605, -74.557, 70.2, -0.01117, 0.03474, -0.91108, 0.41062, 3.057},
    {3, -131.067, 104.282, 63.753, -0.038, 0.01257, -0.19391, 0.9802, 6.859},
    {7, 66.001, 40.355, 7.095, -0.0209, 0.00914, 0.86373, 0.50343, 2.372},
    {3, 143.068, -74.53, 105.953, -0.03694, 0.02594, 0.63815, 0.76859, 6.293},
    {8, -73.717, 106.761, 55.448, 0.01935, 0.02842, 0.78343, 0.62053, 3.057},
    {3, 142.275, 143.493, 70.517, 0.01012, -0.01393, 0.49051, 0.87126, 8.416},
    {7, 67.546, 73.252, 8.607, -0.01085, -0.02942, 0.13752, 0.99, 5.416},
    {3, 102.379, 204.523, 110.183, -0.03278, -0.02789, 0.95379, 0.29738, 10.38},
}

-- Fog over the mud where the army forms and its reinforcements arrive, and at the foot of the gate ramp.
-- {x, y, emitter height, kind, heading in degrees}. The ground there lies between -5.6 and -6.8.
local FIELD_FOG = {
    {-18, 33, -4.8, "fog_billow", 0}, {-6, 33.5, -5.0, "fog_wisp", 180}, {6, 34, -5.6, "fog_billow", 20},
    {18, 33, -5.9, "fog_wisp", 0}, {30, 32, -5.6, "fog_billow", 200},
    {-18, 23, -5.4, "fog_wisp", 160}, {-6, 23, -5.5, "fog_billow", 340}, {6, 23, -5.6, "fog_wisp", 10},
    {18, 23, -5.8, "fog_billow", 190}, {30, 23, -5.6, "fog_wisp", 0},
    {-29, 39.5, -5.6, "fog_billow", 30},
}
local BRAZIER_EFFECT = "fx/prop_brazier"
local WALL_TORCH_EFFECT = "fx/torch_06"
local TORCH_LIGHT_UNIT = "units/lights/flickering_light_fire_small_intense"
local WARM_LIGHT_UNIT = "units/lights/flickering_light_fire_big_calm"
local MOONLIGHT_UNIT = "levels/the_last_stronghold/units/helms_deep_moonlight"

local THUNDER_STRIKE_EVENT = "Play_event_thunder_hit"
local THUNDER_DISTANT_EVENT = "Play_event_thunder_hit_distant"
local THUNDER_CRACK_EVENT = "Play_amb_hub_thundercrack"
local RAIN_EVENT = "Play_ambience_ambisonic_weather_rain"
local ROOF_EVENT = "Play_emitter_rain_on_roof_hub"
local WIND_EVENT = "Play_amb_hub_wind"

local COVER_FILTER = "filter_player_ray_projectile_static_only"
local COVER_RAY_LENGTH = 60
local COVER_CHECK_INTERVAL = 0.2
local AUDIO_UPDATE_INTERVAL = 0.05
local OPEN_SKY_OFFSETS = { {2.4, 0}, {-2.4, 0}, {0, 2.4}, {0, -2.4} }
local FIRE_CHECK_INTERVAL = 2
local MOON_INTENSITY = 0.25
-- The moonlight units' level during a strike. It was 4, sixteen times their steady level.
local MOON_FLASH_INTENSITY = 1.5
local MOON_DIRECTION_Z = -math.sqrt(1 - .14^2 - .76^2)
local MOON_SHADOW_RANGES = { 2.5, 10, 32, 132 }
local DINING_HALL_SCONCES = {
    ["556036"] = true, ["555940"] = true, ["555592"] = true,
    ["113586"] = true, ["554832"] = true, ["555041"] = true,
}
local INNER_HALL_FILL = { ["1247011"] = true, ["1579219"] = true }
local FIRE_LIGHT_REFERENCE_BRIGHTNESS = 200

NightStorm.settings = {
    storm = STORM, flashes = FLASHES, dawn = DAWN, indoor = INDOOR, night_room_formula = NIGHT_ROOM_FORMULA,
    night_inside_share = NIGHT_INSIDE_SHARE, ambient_new = AMBIENT_NEW, cover_lighting = COVER_LIGHTING, volume_radius = VOLUME_RADIUS, rain_effect = RAIN_EFFECT,
    splash_effect = SPLASH_EFFECT, fire_effect = FIRE_EFFECT, torch_light_unit = TORCH_LIGHT_UNIT,
    warm_light_unit = WARM_LIGHT_UNIT,
    cover_filter = COVER_FILTER, room = ROOM, exposure = EXPOSURE,
}

local function sunlight(height)
    return {
        -math.cos(math.rad(DAWN_SUN_BEARING)) * math.cos(math.rad(height)),
        -math.sin(math.rad(DAWN_SUN_BEARING)) * math.cos(math.rad(height)),
        -math.sin(math.rad(height)),
    }
end
local DAWN_LIGHT = sunlight(DAWN_SUN_HEIGHT)
local FALLBACK_LIGHT = sunlight(FALLBACK_SUN_HEIGHT)
NightStorm.settings.dawn_light = DAWN_LIGHT
NightStorm.settings.fallback_light = FALLBACK_LIGHT
NightStorm.settings.map_environment = MAP_ENVIRONMENT

local state = nil
local raise_sky_dome

local function new_state(world)
    return {
        world = world,
        t = 0,
        next_lightning_t = 6 + math.random() * 6,
        timeline = {},
        covered = nil,
        cover_sample = nil,
        cover_streak = 0,
        next_cover_check_t = 0,
        next_fire_check_t = FIRE_CHECK_INTERVAL,
        rain_cells = {},
        impact_sites = {},
        splashes = {},
        next_impact_t = 0,
        ambience = nil,
        fire_ids = {},
        fog_ids = {},
        field_fires = {},
        moon_lights = {},
        lightning_intensity = 0,
        secondary_views = {},
        light_units = {},
        started = false,
        available = nil,
    }
end

-- Creating a particle effect or unit whose package is not loaded is a fatal engine assert that no Lua error handler
-- catches, so every resource is checked once per level world and anything unavailable is skipped (and reported).
local RESOURCES = {
    fire = { "particles", FIRE_EFFECT },
    brazier = { "particles", BRAZIER_EFFECT },
    wall_torch = { "particles", WALL_TORCH_EFFECT },
    rain = { "particles", RAIN_EFFECT },
    plaza_rain = { "particles", PLAZA_RAIN },
    embers = { "particles", EMBER_EFFECT },
    splash = { "particles", SPLASH_EFFECT },
    mud_splash = { "particles", MUD_SPLASH },
    fog_billow = { "particles", FOG_BILLOW },
    fog_wisp = { "particles", FOG_WISP },
    ground_fire = { "particles", GROUND_FIRE },
    camp_fire = { "particles", CAMP_FIRE },
    sky_dome = { "unit", SKY_DOME },
    torch_light = { "unit", TORCH_LIGHT_UNIT },
    warm_light = { "unit", WARM_LIGHT_UNIT },
}
local RESOURCE_ORDER = { "fire", "brazier", "wall_torch", "rain", "plaza_rain", "embers", "splash", "mud_splash", "fog_billow",
    "fog_wisp", "ground_fire", "camp_fire", "sky_dome", "torch_light", "warm_light" }

local function check_resources()
    local available, missing = {}, {}
    for _, key in ipairs(RESOURCE_ORDER) do
        local kind, name = RESOURCES[key][1], RESOURCES[key][2]
        available[key] = Application.can_get(kind, name) and true or false
        if not available[key] then
            missing[#missing + 1] = name
        end
    end
    return available, missing
end

local function register_storm_volumes()
    -- Same public event the native flow_callback_register_environment_volume triggers. A sphere that
    -- covers the whole map keeps every camera inside the volume.
    local events = Managers.state.event
    local center = Vector3(0, 0, 0)
    events:trigger("register_environment_volume", STORM.volume, state.plaza_sky and STORM.environment or STORM.fallback,
        STORM.priority, 0, false, 1, center, VOLUME_RADIUS)
    for _, key in ipairs(FLASH_ORDER) do
        local flash = FLASHES[key]
        -- override_sun_snap must be false, as the game's own end_zone_extension passes it: with true, the volume's
        -- override list is just {environment} with no variable name, and the engine's ShadingEnvironment.blend stops
        -- the game ("You have not passed any variable names to override") on the first flash.
        events:trigger("register_environment_volume", flash.volume, state.plaza_sky and flash.environment or flash.fallback,
            flash.priority, flash.fade, false, 1, center, VOLUME_RADIUS)
        -- Flash volumes exist from the start but stay disabled until the lightning scheduler enables them.
        events:trigger("enable_environment_volume", flash.volume, false)
    end
    if state.plaza_sky and COVER_LIGHTING then
        events:trigger("register_environment_volume", INDOOR.volume, INDOOR.environment, INDOOR.priority, INDOOR.fade,
            false, 1, center, VOLUME_RADIUS)
        events:trigger("enable_environment_volume", INDOOR.volume, false)
    end
    -- The daybreak volume waits, disabled, above the storm and the flashes. Enabled, it blends in over its fade.
    local morning = state.plaza_sky and DAWN.environment or state.day_sky and DAWN.previous or DAWN.fallback
    events:trigger("register_environment_volume", DAWN.volume, morning, DAWN.priority, DAWN.fade, false, 1, center,
        VOLUME_RADIUS)
    events:trigger("enable_environment_volume", DAWN.volume, false)
end

-- Put up the Keep's sky dome, once, unless the level has one. It stands at the origin like the Keep's own.
function raise_sky_dome()
    if state.available.sky_dome and not state.sky_dome and #World.units_by_resource(state.world, SKY_DOME) == 0 then
        state.sky_dome = World.spawn_unit(state.world, SKY_DOME, Vector3(0, 0, 0), Quaternion.identity())
    end
end

-- How far the storm has given way to the morning, 0 to 1, on the same curve the game blends the daybreak volume.
local function daybreak()
    if not state.dawn_at then return 0 end
    local t = math.min(1, (state.t - state.dawn_at) / DAWN.fade)
    return t * t * (3 - 2 * t)
end

-- How hard it is still raining, 1 to 0.
local function rainfall()
    if not state.dawn_at then return 1 end
    return math.max(0, 1 - (state.t - state.dawn_at) / DAWN_RAIN_FADE)
end

-- End the storm. A flash would snap every enabled volume to full weight, the daybreak with it, so the flashes are
-- shut off first and none is started afterwards. A peer that arrives after the sky has turned gets the morning
-- at once instead of watching it break again.
local function start_daybreak(age)
    local events = Managers.state.event
    for _, key in ipairs(FLASH_ORDER) do
        events:trigger("enable_environment_volume", FLASHES[key].volume, false)
    end
    events:trigger("enable_environment_volume", DAWN.volume, true)
    state.lightning_intensity = 0
    raise_sky_dome()
    if age >= DAWN.fade then
        state.dawn_at = state.t - math.max(DAWN.fade, DAWN_RAIN_FADE)
        events:trigger("force_blend_environment_volume")
    else
        state.dawn_at = state.t
    end
end

local function set_flash(key, enabled)
    if enabled and (COVER_LIGHTING and state.covered or state.dawn_at) then
        return
    end
    local events = Managers.state.event
    events:trigger("enable_environment_volume", FLASHES[key].volume, enabled)
    if enabled then
        -- Native snap: an enabled volume jumps straight to full weight instead of blending in.
        events:trigger("force_blend_environment_volume")
    end
end

-- Read the weather blend from the retail strike's blue sun channel and the distant flash's sky intensity.
local function moonlight_weight(sun_blue, sky_intensity, old)
    local new_night, old_night = FLASH_LEVELS.plaza, FLASH_LEVELS.keep
    if not state.plaza_sky then new_night, old = old_night, 0 end
    local function level(i) return new_night[i] + (old_night[i] - new_night[i]) * old end
    local strike = (sun_blue - level(1)) / (level(2) - level(1))
    local distant = (sky_intensity - level(3)) / (level(4) - level(3))
    return 1 - math.min(1, math.max(0, strike, distant))
end

-- Invalidate a cached roof sample when the siege teleports the listener or a spectator changes targets.
local function left_sample_area(camera, sample)
    if not sample.sample_x then return true end
    local dx, dy, dz = camera.x - sample.sample_x, camera.y - sample.sample_y, camera.z - sample.sample_z
    return dx * dx + dy * dy + dz * dz > 64
end

-- Hold a view's inside/outside state against its latest sampled shelter (0 open sky .. 1 enclosed) and move its room
-- weight and exposure weight toward it. Returns inside, the room weight and the exposure weight, each 0 to 1.
local function room_state(record, target, t)
    if record.inside == nil then
        -- A view's first sample decides at once (a hero who spawns in a room starts with the room's light).
        record.inside = target >= INDOOR.enter
        record.weight = record.inside and 1 or 0
        record.eye, record.last = record.weight, t
    end
    local inside = record.inside
    local want = inside
    if inside and target < INDOOR.leave then want = false
    elseif not inside and target >= INDOOR.enter then want = true end
    if want ~= inside then
        record.pending = record.pending or t
        if t - record.pending >= (want and ROOM.dwell_in or ROOM.dwell_out) then
            inside, record.inside, record.pending = want, want, nil
        end
    else
        record.pending = nil
    end
    local goal = inside and 1 or 0
    local dt = record.last and math.max(0, t - record.last) or math.huge
    record.last = t
    local weight = record.weight or goal
    weight = weight + (goal - weight) * (1 - math.exp(-dt / (goal > weight and ROOM.fade_in or ROOM.fade_out)))
    local eye = record.eye or goal
    eye = eye + (goal - eye) * (1 - math.exp(-dt / (goal > eye and EXPOSURE.fade_in or EXPOSURE.fade_out)))
    record.weight, record.eye = weight, eye
    return inside, weight, eye
end

NightStorm.room_state = room_state

-- The local view's held state, from the shelter sampled around the listener.
local function local_room()
    state.room_record = state.room_record or {}
    return room_state(state.room_record, state.cover_sample and state.target_shelter or 0, state.t)
end

-- Return how sheltered the camera being rendered is: 0 under open sky, .5 beneath a roof with open sides or
-- hemmed in by tall walls, 1 in an enclosed room. The local view uses the smoothed value that drives the rain.
-- Also returns the view's held inside/outside record and its latest raw sample (room_state).
local function shelter_at(world,camera,viewport)
    local primary=state.cover_sample ~= nil and (state.ambience and state.ambience.shelter or state.target_shelter) or 0
    state.room_record = state.room_record or {}
    local primary_target = state.cover_sample and state.target_shelter or 0
    if not viewport or not state.listener_x then return primary, state.room_record, primary_target end
    local dx,dy,dz=camera.x-state.listener_x,camera.y-state.listener_y,camera.z-state.listener_z
    if dx*dx+dy*dy+dz*dz<.5625 then return primary, state.room_record, primary_target end
    local view=state.secondary_views[viewport]
    if not view then view={};state.secondary_views[viewport]=view end
    if not view.sample_time or state.t-view.sample_time>=COVER_CHECK_INTERVAL or left_sample_area(camera, view) then
        local physics=World.physics_world(world)
        local start=camera+Vector3(0,0,.15)
        local up=Vector3.up()
        local roof=PhysicsWorld.immediate_raycast(physics,start,up,COVER_RAY_LENGTH,"closest","collision_filter",COVER_FILTER)
        local blocked=roof and 4 or 0
        for _,offset in ipairs(OPEN_SKY_OFFSETS) do
            if PhysicsWorld.immediate_raycast(physics,start+Vector3(offset[1],offset[2],0),up,
                COVER_RAY_LENGTH,"closest","collision_filter",COVER_FILTER) then blocked=blocked+1 end
        end
        view.target=blocked/8
        view.sample_time=state.t
        view.sample_x, view.sample_y, view.sample_z = camera.x, camera.y, camera.z
    end
    local mix=view.time and 1-math.exp(-(state.t-view.time)/1.2) or 1
    view.shelter=(view.shelter or view.target)+(view.target-(view.shelter or view.target))*mix
    view.time=state.t
    view.room_record = view.room_record or {}
    return view.shelter, view.room_record, view.target
end

-- Fade the field mist across the main parapet, the western gate ramp and the outer edges of the valley.
local function battlefield_haze_weight(camera)
    local along_wall = math.max(0, math.min(1, (camera.x + 60) / 30))
    local inner_edge_y = -14 - 16 * along_wall
    local inside = math.min(camera.x + 76, 61 - camera.x, camera.y - inner_edge_y, 75 - camera.y, 28 - camera.z)
    local t = math.max(0, math.min(1, inside / 6))
    return t * t * (3 - 2 * t)
end

-- Apply the outdoor storm and the torch-lit castle settings after the game's weather blend.
--
-- One model covers every camera. Under open sky, beside a tall wall and beneath a roof with open sides the view
-- gets the full storm darkening, so walking under cover never brightens the light, the sky or the mist. Only as
-- the camera becomes enclosed does the light blend on to the room settings. The night sky and the colour of the
-- mist belong to the weather outside and stay the same through a doorway or a window; the Horn Tower gallery
-- alone keeps its own brighter moonlit sky and mist.
--
-- At daybreak the storm darkening is taken off in step with the game's blend into the morning sky, so open ground
-- ends up exactly as the game lights that sky, with the sun moved behind the Horn Tower. Rooms keep their torch
-- light and their thin air; the sun reaches them at the same low strength the moon did.
function NightStorm.shade(world, env, camera, viewport)
    if not state or state.world ~= world or not state.started then return end
    local _, record, target = shelter_at(world, camera, viewport)
    local _, room, eye = room_state(record, target, state.t)
    -- Under Fortunes of War's night the enclosed set lights a room by itself (NIGHT_ROOM_FORMULA); the room formula
    -- comes in with the daybreak.
    if state.plaza_sky and not INDOOR_OLD_NIGHT then
        local day_now = daybreak()
        room = room * (NIGHT_ROOM_FORMULA + (1 - NIGHT_ROOM_FORMULA) * day_now)
    end
    -- One light for the whole picture wherever the camera stands (COVER_LIGHTING).
    if not COVER_LIGHTING then room, eye = 0, 0 end
    local open = 1 - room
    local sun = ShadingEnvironment.vector3(env, "sun_color")
    local sky = ShadingEnvironment.scalar(env, "skydome_intensity")
    local day = daybreak()
    -- The eye's band (see EXPOSURE), under the night only: the morning keeps its own as the daybreak blends in.
    if state.plaza_sky then
        local o, r = EXPOSURE.open, EXPOSURE.room
        local band = Vector3(o[1] + (r[1] - o[1]) * eye, o[2] + (r[2] - o[2]) * eye, o[3] + (r[3] - o[3]) * eye)
        if day > 0 then band = band * (1 - day) + ShadingEnvironment.vector3(env, "eye_adaptation_speed_min_max") * day end
        ShadingEnvironment.set_vector3(env, "eye_adaptation_speed_min_max", band)
    end
    -- How much of the old night is blended into this view (the indoor volume): 1 in an enclosed room, 0 outside.
    local old = 0
    if state.plaza_sky and INDOOR_OLD_NIGHT then
        local tint = ShadingEnvironment.vector3(env, "ambient_tint").x
        old = math.max(0, math.min(1, (AMBIENT_NEW - tint) / (AMBIENT_NEW - AMBIENT_OLD)))
    end
    local moon = moonlight_weight(sun.z, sky, old) * (1 - day)
    -- How far a lightning flash has lifted the storm, 0 to 1 (never after daybreak), and the darkening the sky and
    -- the mist colour keep through it. (At the peak of a flash under open sky this function used to leave the
    -- game's values alone; it now runs through, because the flash itself is softened below.)
    local flash = state.dawn_at and 0 or 1 - moon
    local veil = state.dawn_at and moon or math.max(moon, 1 - FLASH_SKY)
    -- How much of the old storm's darkening is laid over the night (none over Fortunes of War's, by default).
    local dark = state.plaza_sky and NIGHT_VEIL + (1 - NIGHT_VEIL) * old or 1
    veil = veil * dark

    local gallery = 0
    if room > 0 then
        local dx, dy = camera.x + 30.76, camera.y + 56.90
        local radius_squared = dx * dx + dy * dy
        if camera.z > 68 and radius_squared < 100 then
            local height = math.min((camera.z - 68) / 4, 1)
            local radius = math.min((10 - math.sqrt(radius_squared)) / 4, 1)
            gallery = height * radius
        end
    end
    local tower = gallery * room

    -- The sky and the mist's colour: the weather outside.
    local dome = sky * (1 - veil * (.78 + (.38 - .78) * tower)) * (1 + (DAWN_SKY_SCALE - 1) * day)
    if not state.dawn_at then
        -- Remember the storm's own sky level while no lightning is blended in, and hold flashes to a multiple of
        -- the steady night sky seen from this spot.
        if moon >= .999 then state.storm_sky = sky end
        local steady = (state.storm_sky or sky) * (1 - dark * (.78 + (.38 - .78) * tower))
        dome = math.min(dome, steady * FLASH_DOME) * NIGHT_SKY_SCALE
    end
    ShadingEnvironment.set_scalar(env, "skydome_intensity", dome)
    local color = ShadingEnvironment.vector3(env, "fog_color")
    -- An enclosed room's light and haze stop rising at ceilings: the DAY_ROOM ones under the morning sky, and under
    -- Fortunes of War's night the NIGHT_ROOM ones, each reached in step with the daybreak.
    local capped = state.plaza_sky or state.day_sky and state.dawn_at
    -- The night's ceilings belong to the new night alone: they give way as the old night is blended in.
    local relax = state.plaza_sky and old * (1 - day) or 0
    local function ceiling(level, peak)
        local factor = peak > level and level / peak or 1
        return factor + (1 - factor) * relax
    end
    local function room_level(night_level, day_level)
        return state.plaza_sky and night_level + (day_level - night_level) * day or day_level
    end
    local night = 1 - .77 * veil
    local room_night = 1 - .77 * veil * (1 - gallery)
    local haze = gallery * moon
    local room_color = Vector3(color.x * (.74 - .40 * gallery),
        color.y * (.85 - .43 * gallery), color.z * (.96 - .45 * gallery)) * (1 - .30 * haze)
    if capped then
        room_night = room_night * ceiling(room_level(NIGHT_ROOM_HAZE, DAY_ROOM_HAZE),
            math.max(room_color.x, room_color.y, room_color.z) * room_night)
    end
    ShadingEnvironment.set_vector3(env, "fog_color", color * (night * open) + room_color * (room_night * room))
    local mist = math.max(moon, (state.day_sky and DAY_MIST or DAWN_MIST) * day) * open * battlefield_haze_weight(camera)
    -- The storm and its flashes carry no second fog layer at all; the morning sky carries a trace (0.0001), which
    -- must not switch the field mist off the moment daybreak begins.
    if mist > 0 and ShadingEnvironment.vector3(env, "fog1_settings").x < .001 then
        ShadingEnvironment.set_vector3(env, "fog1_settings", Vector3(.012 * mist, 3, 8))
    end

    -- The light on surfaces: the storm outside, the dim moon key and torches in a room.
    local room_key = .07 * (.55 + .45 * math.min(1, .0265 / math.max(sun.z, .0265)))
    if capped then
        room_key = room_key * ceiling(room_level(NIGHT_ROOM_SUN, DAY_ROOM_SUN), math.max(sun.x, sun.y, sun.z) * room_key)
    end
    ShadingEnvironment.set_vector3(env, "sun_color",
        sun * (((1 - .64 * moon * dark) * open + room_key * room) * (1 + (DAWN_SUN_SCALE - 1) * day)
            * (1 - (1 - FLASH_LIGHT) * flash)))
    local ambient = ShadingEnvironment.vector3(env, "ambient_global_tint")
    -- Under cover at night the ambient light keeps at least NIGHT_INSIDE_SHARE of the open night's (ambient and
    -- reflections alike); it gives way as the daybreak comes in.
    local lift = 1
    if state.plaza_sky and not INDOOR_OLD_NIGHT and COVER_LIGHTING then
        local tint = ShadingEnvironment.vector3(env, "ambient_tint").x
        if tint > 0 then lift = 1 + (math.max(1, DIALS.inside_share * AMBIENT_NEW / tint) - 1) * (1 - day) end
    end
    local storm_ambient = (1 - .55 * moon * dark) * open
    local room_ambient = room
    if capped then
        local tint = ShadingEnvironment.vector3(env, "ambient_tint")
        room_ambient = room * ceiling(room_level(NIGHT_ROOM_AMBIENT, DAY_ROOM_AMBIENT),
            math.max(tint.x * .29, tint.y * .32, tint.z * .37))
    end
    ShadingEnvironment.set_vector3(env, "ambient_global_tint", Vector3(ambient.x * (storm_ambient + .29 * room_ambient),
        ambient.y * (storm_ambient + .32 * room_ambient), ambient.z * (storm_ambient + .37 * room_ambient)) * lift)
    local specular = ShadingEnvironment.scalar(env, "ambient_specular_intensity")
    ShadingEnvironment.set_scalar(env, "ambient_specular_intensity",
        specular * ((1 - .60 * moon * dark) * open + room_ambient) * lift)
    local ambient_fog = ShadingEnvironment.scalar(env, "volumetric_ambient_multiplier")
    ShadingEnvironment.set_scalar(env, "volumetric_ambient_multiplier",
        ambient_fog * ((1 - .35 * moon * dark) * open + (1 - .42 * haze) * room))
    local scattering = ShadingEnvironment.scalar(env, "volumetric_global_light_multiplier")
    ShadingEnvironment.set_scalar(env, "volumetric_global_light_multiplier",
        scattering * (1 - .45 * moon * dark) * open * (1 - (1 - FLASH_AIR) * flash))
    -- The morning sun's place. It is set from the first moment of daybreak, while the light is still at its
    -- dimmest, so no lit shadow is seen to swing.
    local native = ShadingEnvironment.vector3(env, "sun_direction")
    if day > 0 then
        local light = state.day_sky and DAWN_LIGHT or FALLBACK_LIGHT
        native = Vector3(light[1], light[2], light[3])
        ShadingEnvironment.set_vector3(env, "sun_direction", native)
    end
    -- The two missions' own fog layers, thinned or thickened by the dials (night to day in step with the daybreak).
    if state.plaza_sky then
        local near = (1 + (NIGHT_FOG_NEAR - 1) * (1 - day)) * (1 + (DAY_FOG_NEAR - 1) * day)
        local far = (1 + (NIGHT_FOG_FAR - 1) * (1 - day)) * (1 + (DAY_FOG_FAR - 1) * day)
        if near ~= 1 then
            local layer = ShadingEnvironment.vector3(env, "fog1_settings")
            ShadingEnvironment.set_vector3(env, "fog1_settings", Vector3(layer.x * near, layer.y, layer.z))
        end
        if far ~= 1 then
            local layer = ShadingEnvironment.vector3(env, "fog0_settings")
            ShadingEnvironment.set_vector3(env, "fog0_settings", Vector3(layer.x * far, layer.y, layer.z))
        end
    end
    if room <= .00001 then return end

    -- Enclosed rooms: the moon key's direction (the morning sun's, after daybreak), its shadow ranges and the thin
    -- indoor air.
    local key = day > 0 and native or Vector3(.14, .76, MOON_DIRECTION_Z)
    ShadingEnvironment.set_vector3(env, "sun_direction", Vector3.normalize(native * open + key * room))
    local phase = ShadingEnvironment.scalar(env, "volumetric_phase")
    ShadingEnvironment.set_scalar(env, "volumetric_phase", .40 * room + phase * open)
    local ranges = "sun_shadow_slice_depth_ranges"
    if ShadingEnvironment.array_elements(env, ranges) == #MOON_SHADOW_RANGES then
        for i, far in ipairs(MOON_SHADOW_RANGES) do
            local slice = ShadingEnvironment.array_vector2(env, ranges, i - 1)
            if slice.x > 0 then slice.x = slice.x * open + (MOON_SHADOW_RANGES[i - 1] or 0) * room end
            slice.y = slice.y * open + far * room
            ShadingEnvironment.set_array_vector2(env, ranges, i - 1, slice)
        end
    end
    local room_fog = .09 + 1.23 * gallery^2
    local fog = ShadingEnvironment.vector3(env, "fog0_settings")
    ShadingEnvironment.set_vector3(env, "fog0_settings", Vector3(fog.x * (open + room * room_fog), fog.y, fog.z))
end

local function play(event_name)
    local wwise_world = Managers.world:wwise_world(state.world)
    return WwiseWorld.trigger_event(wwise_world, event_name)
end

local function schedule(delay, action, ...)
    local timeline = state.timeline
    timeline[#timeline + 1] = { t = state.t + delay, action = action, args = { ... } }
end

-- Schedule the original strike pulses independently of the sheltered room's steady fill.
local function lightning_level(intensity)
    state.lightning_intensity = state.dawn_at and 0 or intensity
end

local function start_lightning()
    if COVER_LIGHTING and state.covered then
        play(THUNDER_DISTANT_EVENT)
    elseif math.random() < 0.35 then
        local key = math.random() < 0.5 and "strike_a" or "strike_b"
        local hold = 0.06 + math.random() * 0.06
        set_flash(key, true)
        lightning_level(MOON_FLASH_INTENSITY)
        schedule(hold, set_flash, key, false)
        schedule(hold, lightning_level, 0)
        if math.random() < 0.5 then
            local gap = hold + 0.1 + math.random() * 0.1
            schedule(gap, set_flash, key, true)
            schedule(gap, lightning_level, MOON_FLASH_INTENSITY * .7)
            schedule(gap + 0.08, set_flash, key, false)
            schedule(gap+.08, lightning_level, 0)
        end
        schedule(0.25 + math.random() * 0.6, play, math.random() < 0.7 and THUNDER_STRIKE_EVENT or THUNDER_CRACK_EVENT)
    else
        set_flash("distant", true)
        schedule(0.15 + math.random() * 0.15, set_flash, "distant", false)
        schedule(1.2 + math.random() * 2.3, play, THUNDER_DISTANT_EVENT)
    end
    state.next_lightning_t = state.t + 9 + math.random() * 13
end

-- Seat the native flame for this fixture at the lip of its iron bowl.
local function light_fixture(world, fire)
    local kind = fire.kind or "fire"
    if not state.available[kind] then kind = "fire" end
    if state.available[kind] then
        local p = fire.position
        return World.create_particles(world, RESOURCES[kind][2], Vector3(p[1], p[2], p[3]))
    end
end

-- Start one fog patch. Each kind is skipped by itself if its package is not loaded.
local function start_fog(world, patch)
    if state.available[patch[4]] then
        return World.create_particles(world, RESOURCES[patch[4]][2], Vector3(patch[1], patch[2], patch[3]),
            Quaternion.axis_angle(Vector3.up(), math.rad(patch[5])))
    end
end

-- Give a spawned fire light the game's own flicker, as PropsSystem.on_add_extension does, and return the light.
local function flickering_light(unit)
    if Unit.num_lights(unit) == 0 then return end
    local light = nil
    if Unit.has_data(unit, "perlin_light_node_name") then
        local node = Unit.get_data(unit, "perlin_light_node_name")
        if Unit.has_light(unit, node) then
            light = Unit.light(unit, node)
        end
    end
    light = light or Unit.light(unit, 0)
    if Unit.has_data(unit, "flicker_config") then
        Light.set_flicker_type(light, Unit.get_data(unit, "flicker_config"))
    end
    return light
end

-- Seat one field fire on the ground below it and keep it burning. Its light is spawned once.
local function tend_field_fire(world, index, fire)
    local record = state.field_fires[index]
    if not record then
        local hit, ground = PhysicsWorld.immediate_raycast(World.physics_world(world), Vector3(fire[1], fire[2], 6),
            Vector3(0, 0, -1), 20, "closest", "collision_filter", COVER_FILTER)
        if not hit then return end
        record = { z = ground.z }
        state.field_fires[index] = record
        if state.available.warm_light then
            local unit = World.spawn_unit(world, WARM_LIGHT_UNIT,
                Vector3(fire[1], fire[2], record.z + FIELD_FIRE_LIGHT_HEIGHT), Quaternion.identity())
            state.light_units[#state.light_units + 1] = unit
            local light = flickering_light(unit)
            if light then
                Light.set_casts_shadows(light, false)
                Light.set_intensity(light, Light.intensity(light) * FIELD_FIRE_LIGHT_SCALE)
            end
        end
    end
    if state.available[fire[3]] and (not record.id or not World.are_particles_playing(world, record.id)) then
        record.id = World.create_particles(world, RESOURCES[fire[3]][2], Vector3(fire[1], fire[2], record.z))
    end
end

-- Whether the passage should be burning: the host's fortress stage for this visit, and where the heroes are.
local function passage_should_burn(world)
    local mod = get_mod("the_last_stronghold")
    local visit = mod and mod:persistent_table("helms_siege_visit")
    local stage = visit and visit.world == world and visit.fort_stage
    if not stage or PASSAGE_AHEAD[stage] then return false end
    if stage ~= "gate_approach" then return true end
    local players = Managers.player and Managers.player:players()
    if not players then return false end
    for _, player in pairs(players) do
        local unit = player.player_unit
        if unit and Unit.alive(unit) and behind_passage(Unit.world_position(unit, 0)) then return false end
    end
    return true
end
NightStorm.passage_should_burn = passage_should_burn
NightStorm.passage_seals = PASSAGE_SEALS
NightStorm.passage_behind = PASSAGE_BEHIND
NightStorm.dials = DIALS

-- Light the passage once, then keep every flame and smoke column alive.
local function tend_passage(world)
    if state.t < (state.next_passage_check_t or 0) then return end
    state.next_passage_check_t = state.t + PASSAGE_CHECK_INTERVAL
    local passage = state.passage
    if not passage then
        if not passage_should_burn(world) then return end
        passage = { ids = {}, lights = {}, sounds = {} }
        state.passage = passage
        passage.flame = Application.can_get("particles", PASSAGE_FLAME) and PASSAGE_FLAME
            or state.available.camp_fire and CAMP_FIRE or nil
        passage.smoke = Application.can_get("particles", PASSAGE_SMOKE_EFFECT) and PASSAGE_SMOKE_EFFECT or nil
        if state.available.warm_light then
            for _, index in ipairs(PASSAGE_LIGHTS) do
                local fire = PASSAGE_FIRES[index]
                local unit = World.spawn_unit(world, WARM_LIGHT_UNIT,
                    Vector3(fire[1], fire[2], PASSAGE_FLOOR + PASSAGE_LIGHT_HEIGHT), Quaternion.identity())
                passage.lights[#passage.lights + 1] = unit
                local light = flickering_light(unit)
                if light then
                    Light.set_casts_shadows(light, false)
                    Light.set_intensity(light, Light.intensity(light) * PASSAGE_LIGHT_SCALE)
                end
            end
        end
        local audio = Managers.world:wwise_world(world)
        for _, index in ipairs({1, #PASSAGE_FIRES}) do
            local fire = PASSAGE_FIRES[index]
            local source = WwiseWorld.make_manual_source(audio, Vector3(fire[1], fire[2], PASSAGE_FLOOR + 1))
            passage.sounds[#passage.sounds + 1] = { source = source,
                playing = WwiseWorld.trigger_event(audio, PASSAGE_SOUND, false, source) }
        end
    end
    local ids = passage.ids
    local function burn(key, effect, x, y, z)
        if effect and (not ids[key] or not World.are_particles_playing(world, ids[key])) then
            ids[key] = World.create_particles(world, effect, Vector3(x, y, z), Quaternion.identity())
        end
    end
    for i, fire in ipairs(PASSAGE_FIRES) do
        burn("flame" .. i, passage.flame, fire[1], fire[2], PASSAGE_FLOOR)
    end
    for i, fire in ipairs(PASSAGE_EMBERS) do
        burn("ground" .. i, state.available.ground_fire and GROUND_FIRE, fire[1], fire[2], PASSAGE_FLOOR)
    end
    for i, smoke in ipairs(PASSAGE_SMOKE) do
        burn("smoke" .. i, passage.smoke, smoke[1], smoke[2], PASSAGE_FLOOR + smoke[3])
    end
    -- Close it behind the party, once this player's hero has come through it (alive, and not behind it).
    if not passage.seals and Application.can_get("unit", PASSAGE_SEAL_UNIT) then
        local player = Managers.player and Managers.player:local_player()
        local unit = player and player.player_unit
        local through = unit and Unit.alive(unit) and not behind_passage(Unit.world_position(unit, 0))
        if through then
            passage.seals = {}
            for _, seal in ipairs(PASSAGE_SEALS) do
                local half = math.rad(seal[3]) / 2
                local rotation = Quaternion.from_elements(0, 0, math.sin(half), math.cos(half))
                for level = 0, PASSAGE_SEAL_LEVELS - 1 do
                    passage.seals[#passage.seals + 1] = World.spawn_unit(world, PASSAGE_SEAL_UNIT,
                        Vector3(seal[1], seal[2], PASSAGE_FLOOR + .5 + level), rotation)
                end
            end
        end
    end
end

-- Put out the passage fire and take its lights and sounds away (the world still exists).
local function clear_passage(world)
    local passage = state.passage
    if not passage then return end
    for _, id in pairs(passage.ids) do
        if World.are_particles_playing(world, id) then World.destroy_particles(world, id) end
    end
    for _, unit in ipairs(passage.lights) do
        if Unit.alive(unit) then World.destroy_unit(world, unit) end
    end
    for _, unit in ipairs(passage.seals or {}) do
        if Unit.alive(unit) then World.destroy_unit(world, unit) end
    end
    local audio = Managers.world:wwise_world(world)
    for _, sound in ipairs(passage.sounds) do
        if sound.playing and WwiseWorld.is_playing(audio, sound.playing) then WwiseWorld.stop_event(audio, sound.playing) end
        WwiseWorld.destroy_manual_source(audio, sound.source)
    end
    state.passage = nil
end

-- Stand the boulders that close gaps in the cliff.
local function plug_gaps(world)
    state.rock_plugs = {}
    for _, rock in ipairs(ROCK_PLUGS) do
        if Application.can_get("unit", rock.unit) then
            local p, q = rock.position, rock.rotation
            local unit = World.spawn_unit(world, rock.unit, Vector3(p[1], p[2], p[3]), Quaternion.from_elements(q[1], q[2], q[3], q[4]))
            Unit.set_local_scale(unit, 0, Vector3(rock.scale, rock.scale, rock.scale))
            state.rock_plugs[#state.rock_plugs + 1] = unit
        end
    end
end

-- Stand the ridge rocks (once per level world; a map package without them leaves the ridge as it was).
local function raise_ridge_rocks(world)
    state.ridge_rocks = {}
    for _, rock in ipairs(RIDGE_ROCKS) do
        local name = RIDGE_ROCK_UNITS[rock[1]]
        if Application.can_get("unit", name) then
            local unit = World.spawn_unit(world, name, Vector3(rock[2], rock[3], rock[4]),
                Quaternion.from_elements(rock[5], rock[6], rock[7], rock[8]))
            Unit.set_local_scale(unit, 0, Vector3(rock[9], rock[9], rock[9]))
            state.ridge_rocks[#state.ridge_rocks + 1] = unit
        end
    end
end

local function spawn_layout(world, layout)
    local available = state.available
    plug_gaps(world)
    raise_ridge_rocks(world)
    for i, patch in ipairs(FIELD_FOG) do
        state.fog_ids[i] = start_fog(world, patch)
    end
    for i, fire in ipairs(FIELD_FIRES) do
        tend_field_fire(world, i, fire)
    end
    for i, fire in ipairs(layout.fires) do
        state.fire_ids[i] = light_fixture(world, fire)
    end
    -- Native flickering fire lights at the original warm light positions.
    for _, entry in ipairs(layout.lights) do
        if entry.warm and available[entry.torch and "torch_light" or "warm_light"] then
            local p = entry.position
            local unit_name = entry.torch and TORCH_LIGHT_UNIT or WARM_LIGHT_UNIT
            local unit = World.spawn_unit(world, unit_name, Vector3(p[1], p[2], p[3]), Quaternion.identity())
            state.light_units[#state.light_units + 1] = unit
            if Unit.num_lights(unit) > 0 then
                -- Same light selection and flicker call as PropsSystem.on_add_extension.
                local light = nil
                if Unit.has_data(unit, "perlin_light_node_name") then
                    local node = Unit.get_data(unit, "perlin_light_node_name")
                    if Unit.has_light(unit, node) then
                        light = Unit.light(unit, node)
                    end
                end
                light = light or Unit.light(unit, 0)
                if Unit.has_data(unit, "flicker_config") then
                    Light.set_flicker_type(light, Unit.get_data(unit, "flicker_config"))
                end
                local hall_sconce = DINING_HALL_SCONCES[entry.hammerid] == true
                Light.set_casts_shadows(light, hall_sconce)
                if hall_sconce then Light.set_falloff_end(light, 6.4) end
                local scale = math.min(math.max(entry.brightness / FIRE_LIGHT_REFERENCE_BRIGHTNESS, 0.4), 1.5)
                if INNER_HALL_FILL[entry.hammerid] then scale = scale * .55 end
                Light.set_intensity(light, Light.intensity(light) * scale)
            end
        end
    end
    for _, unit in ipairs(World.units_by_resource(world, MOONLIGHT_UNIT)) do
        if Unit.num_lights(unit) > 0 then
            local light=Unit.light(unit,0)
            state.moon_lights[#state.moon_lights+1]={unit=unit,light=light,original=Light.intensity(light)}
            Light.set_intensity(light,0)
        end
    end
end

-- Sample the surrounding roof for the rain ambience and the outdoor lighting at an open doorway.
local function sample_acoustics(physics, camera, covered, roof_point)
    local side_hits = 0
    for _, offset in ipairs(OPEN_SKY_OFFSETS) do
        local start = camera + Vector3(offset[1], offset[2], 0.15)
        if PhysicsWorld.immediate_raycast(physics, start, Vector3.up(), COVER_RAY_LENGTH,
            "closest", "collision_filter", COVER_FILTER) then
            side_hits = side_hits + 1
        end
    end
    state.open_sky_weight = 1 - side_hits / 8
    state.target_shelter = ((covered and 4 or 0) + side_hits) / 8
    if roof_point then
        local height = math.max(0.3, Vector3.z(roof_point) - Vector3.z(camera))
        state.target_roof_height = height
        state.target_roof = math.clamp((18 - height) / 12, 0, 1) * state.target_shelter
    elseif not covered then
        state.target_roof = 0
    end
end

-- Set gain before posting each retail loop so a sheltered spawn starts at the indoor level.
local function start_loop(audio, event, position, gain)
    local source = WwiseWorld.make_manual_source(audio, position)
    WwiseWorld.set_dry_environment_for_source(audio, source, gain)
    return { event = event, source = source, playing = WwiseWorld.trigger_event(audio, event, false, source), gain = gain }
end

-- Move a playing source with the listener and apply only audible gain changes.
local function mix_loop(audio, layer, position, gain)
    WwiseWorld.set_source_position(audio, layer.source, position)
    if math.abs(layer.gain - gain) > 0.001 then
        WwiseWorld.set_dry_environment_for_source(audio, layer.source, gain)
        layer.gain = gain
    end
end

-- Resume an audible layer if the native voice manager disposed of it while it was out of range.
local function keep_voice(audio, layer)
    if layer.gain > 0.10 and (not layer.playing or not WwiseWorld.is_playing(audio, layer.playing)) then
        layer.playing = WwiseWorld.trigger_event(audio, layer.event, false, layer.source)
    end
end

-- Keep the three sources alive through the level and blend their direct signal without restarting their media.
local function update_ambience(world, camera)
    local a = state.ambience
    if a and state.t - a.last < AUDIO_UPDATE_INTERVAL then
        return
    end
    local shelter, roof, height = state.target_shelter, state.target_roof or 0, state.target_roof_height or 4
    if a then
        local blend = 1 - math.exp(-(state.t - a.last) / 1.2)
        shelter = a.shelter + (shelter - a.shelter) * blend
        roof = a.roof + (roof - a.roof) * blend
        height = a.height + (height - a.height) * blend
    end
    local audio = Managers.world:wwise_world(world)
    local overhead = camera + Vector3(0, 0, height)
    local rain_gain, wind_gain, roof_gain = 1 - 0.59 * shelter, 0.85 - 0.77 * shelter, 0.82 * roof
    -- At daybreak the rain and its drumming die away and the wind drops to a morning breeze.
    local wet = rainfall()
    rain_gain, roof_gain, wind_gain = rain_gain * wet, roof_gain * wet, wind_gain * (DAWN_WIND + (1 - DAWN_WIND) * wet)
    if not a then
        a = {
            rain = start_loop(audio, RAIN_EVENT, camera, rain_gain),
            wind = start_loop(audio, WIND_EVENT, camera, wind_gain),
            drumming = start_loop(audio, ROOF_EVENT, overhead, roof_gain),
            next_voice_check = state.t + 1,
        }
        state.ambience = a
    else
        mix_loop(audio, a.rain, camera, rain_gain)
        mix_loop(audio, a.wind, camera, wind_gain)
        mix_loop(audio, a.drumming, overhead, roof_gain)
        if state.t >= a.next_voice_check then
            keep_voice(audio, a.rain)
            keep_voice(audio, a.wind)
            keep_voice(audio, a.drumming)
            a.next_voice_check = state.t + 1
        end
    end
    if not a.occlusion_mix or math.abs(a.occlusion_mix - shelter) > 0.003 then
        WwiseWorld.set_obstruction_and_occlusion(audio, Wwise.LISTENER_0, a.rain.source, 0, 0.18 * shelter)
        WwiseWorld.set_obstruction_and_occlusion(audio, Wwise.LISTENER_0, a.wind.source, 0, 0.30 * shelter)
        a.occlusion_mix = shelter
    end
    a.shelter, a.roof, a.height, a.last = shelter, roof, height, state.t
end

-- Check the line from a sheltered viewer through an opening to an outdoor rain column.
local function visible_from_shelter(physics, camera, p, height)
    local delta = Vector3(p[1], p[2], p[3] + height) - camera
    local distance = Vector3.length(delta)
    if distance < 0.1 then return false end
    return not PhysicsWorld.immediate_raycast(physics, camera, Vector3.normalize(delta),
        distance, "closest", "collision_filter", COVER_FILTER)
end

-- Retain fixed outdoor emitters through archway crossings and keep their spray clear of a sheltered camera.
local function refresh_rain_cells(world, layout, camera, covered, physics)
    local x, y, z = Vector3.x(camera), Vector3.y(camera), Vector3.z(camera)
    local bx, by = math.floor(x / 12), math.floor(y / 12)
    local wanted, hits, near = {}, {}, {}
    -- The rain stops falling part-way through its fade; the last drops in the air finish their fall.
    local raining = rainfall() > .4
    for ix = bx - 2, bx + 2 do
        for iy = by - 2, by + 2 do
            local key = ix * 256 + iy
            local cell = layout.rain_cells[key]
            if cell then
                local p = cell.center
                local square_distance = (p[1] - x)^2 + (p[2] - y)^2
                local plaza = state.available.plaza_rain
                local emitter = plaza and ix % RAIN_CELL_STEP == 0 and iy % RAIN_CELL_STEP == 0 or not plaza and state.available.rain
                if raining and emitter and square_distance < 28^2 and math.abs(p[3] - z) < 18 and
                        (not covered or (square_distance >= 10^2 and
                        (visible_from_shelter(physics, camera, p, 1.6) or visible_from_shelter(physics, camera, p, 4)))) then
                    wanted[key] = true
                    local id = state.rain_cells[key]
                    if not id or not World.are_particles_playing(world, id) then
                        state.rain_cells[key] = plaza and World.create_particles(world, PLAZA_RAIN,
                                Vector3(p[1], p[2], p[3] + RAIN_HEIGHT), Quaternion.identity())
                            or World.create_particles(world, RAIN_EFFECT,
                                Vector3(p[1], p[2], p[3] + 4), Quaternion.identity(), Vector3(0.82, 0.82, 0.75))
                    end
                end
                for _, site in ipairs(cell.hits) do
                    local range = (site[1] - x)^2 + (site[2] - y)^2
                    if raining and range > 1 and range < 12^2 and math.abs(site[3] - z) < 5 then
                        hits[#hits + 1] = site
                        if range < 7^2 then near[#near + 1] = site end
                    end
                end
            end
        end
    end
    for key, id in pairs(state.rain_cells) do
        if not wanted[key] then
            if World.are_particles_playing(world, id) then
                World.stop_spawning_particles(world, id)
            end
            state.rain_cells[key] = nil
        end
    end
    state.impact_sites, state.near_impact_sites = hits, near
end

local water_basins = {
    { 13.0048, 13.0048, 4.2, 2.3, -6.57670 },
    { 13.0048, -12.8016, 2.7, 1.6, -7.16326 },
    { -13.0048, 13.0048, 3.5, 2.6, -6.72614 },
    { -39.0144, 13.0048, 4.5, 2.1, -6.92921 },
}

-- Place ripples on the visible surface when the terrain ray hits a submerged basin floor.
local function rain_contact(surface, normal, soil)
    if soil then
        local x, y, z = Vector3.x(surface), Vector3.y(surface), Vector3.z(surface)
        for i, b in ipairs(water_basins) do
            local dx, dy = (x - b[1]) / b[3], (y - b[2]) / b[4]
            if math.abs(dx) < 1.15 and math.abs(dy) < 1.15 and z < b[5] then
                local a = math.atan2(dy, dx)
                local rim = 1 + 0.09 * math.sin(3 * a + i - 1) + 0.05 * math.cos(5 * a)
                if dx * dx + dy * dy < rim * rim then
                    return Vector3(x, y, b[5] + 0.008)
                end
            end
        end
    end
    return surface + normal * 0.008
end

-- Two a pulse is about 36 splashes a second around the viewer (it was three, about 55, with the heavier rain).
local SPLASHES_PER_PULSE = 2
local splash_at

-- Pulse scaled native splashes at sky-exposed material contacts.
local function update_splashes(world, current_camera)
    for i = #state.splashes, 1, -1 do
        local splash = state.splashes[i]
        if splash.stop_time <= state.t then
            if World.are_particles_playing(world, splash.id) then
                World.stop_spawning_particles(world, splash.id)
            end
            table.remove(state.splashes, i)
        end
    end
    local count = #state.impact_sites
    if count == 0 or state.t < state.next_impact_t then
        return
    end
    -- About sixty splashes a second around the viewer, two in three of them within seven metres.
    state.next_impact_t = state.t + 0.04 + math.random() * 0.03
    for _ = 1, SPLASHES_PER_PULSE do
        local near = state.near_impact_sites
        local p = near and #near > 0 and math.random() < .66 and near[math.random(#near)]
            or state.impact_sites[math.random(count)]
        splash_at(world, current_camera, p)
    end
end

-- Land one raindrop beside a surveyed site if the spot lies under open sky and, from shelter, in view.
splash_at = function(world, current_camera, p)
    local physics = World.physics_world(world)
    local soil = p[4] == 1
    if not state.available[soil and "mud_splash" or "splash"] then
        return
    end
    if state.covered and not visible_from_shelter(physics, current_camera, p, 0.15) then return end
    local sample = Vector3(p[1] + (math.random() - 0.5) * 3, p[2] + (math.random() - 0.5) * 3, p[3] + 0.8)
    local hit, surface, _, normal = PhysicsWorld.immediate_raycast(physics, sample, Vector3(0, 0, -1),
        1.6, "closest", "collision_filter", COVER_FILTER)
    if not hit or normal.z < 0.65 then
        return
    end
    local position = rain_contact(surface, normal, soil)
    local under_cover = PhysicsWorld.immediate_raycast(physics, position + Vector3(0, 0, 0.09),
        Vector3.up(), COVER_RAY_LENGTH, "closest", "collision_filter", COVER_FILTER)
    if under_cover then
        return
    end
    local id = World.create_particles(world, soil and MUD_SPLASH or SPLASH_EFFECT, position, Quaternion.identity())
    state.splashes[#state.splashes + 1] = { id = id, stop_time = state.t + 0.14 }
end

-- Clear the airborne flecks when the local view goes under cover or jumps to a new location.
local function clear_embers(world)
    if state.ember_id then
        if World.are_particles_playing(world, state.ember_id) then
            World.destroy_particles(world, state.ember_id)
        end
        state.ember_id = nil
    end
end

-- Move only the emission point with the outdoor observer. Existing sparks finish their fall in world space.
local function update_embers(world, camera, covered, relocated)
    if not state.available.embers then return end
    if covered or state.open_sky_weight < 1 then
        clear_embers(world)
        return
    end
    if relocated then clear_embers(world) end
    local position = camera + Vector3(0, 0, EMBER_HEIGHT)
    if not state.ember_id or not World.are_particles_playing(world, state.ember_id) then
        state.ember_id = World.create_particles(world, EMBER_EFFECT, position)
    elseif camera.x ~= state.sample_x or camera.y ~= state.sample_y or camera.z ~= state.sample_z then
        World.move_particles(world, state.ember_id, position)
    end
end

-- Sample shelter before enabling rain so the enclosed starting room is dry on its first frame.
local function update_rain(world, layout, camera)
    local relocated = left_sample_area(camera, state)
    if state.t >= state.next_cover_check_t or relocated then
        state.next_cover_check_t = state.t + COVER_CHECK_INTERVAL
        local physics = World.physics_world(world)
        local hit, roof_point = PhysicsWorld.immediate_raycast(physics, camera + Vector3(0, 0, 0.15),
            Vector3.up(), COVER_RAY_LENGTH, "closest", "collision_filter", COVER_FILTER)
        local covered = hit and true or false
        if covered ~= state.cover_sample then
            state.cover_sample = covered
            state.cover_streak = 0
        end
        state.cover_streak = state.cover_streak + 1
        if state.covered == nil or state.cover_streak >= 2 then
            state.covered = covered
        end
        sample_acoustics(physics, camera, state.covered, roof_point)
        update_embers(world, camera, covered, relocated)
        state.sample_x, state.sample_y, state.sample_z = camera.x, camera.y, camera.z
        refresh_rain_cells(world, layout, camera, state.covered, physics)
    end
    update_ambience(world, camera)
    update_splashes(world, camera)
end

local function keep_fires_burning(world, layout)
    -- Re-light any original fire whose effect the engine has finished.
    if state.t < state.next_fire_check_t then
        return
    end
    state.next_fire_check_t = state.t + FIRE_CHECK_INTERVAL
    for i, fire in ipairs(layout.fires) do
        local id = state.fire_ids[i]
        if not id or not World.are_particles_playing(world, id) then
            state.fire_ids[i] = light_fixture(world, fire)
        end
    end
    if state.day_sky and state.dawn_at then
        -- Under Athel Yenlui's sun and ambient light (nine times the old sunrise's) the night's fog banks would
        -- glare white across the field. They stop being fed at daybreak and thin out on their own.
        for i in ipairs(FIELD_FOG) do
            local id = state.fog_ids[i]
            if id and World.are_particles_playing(world, id) then World.stop_spawning_particles(world, id) end
            state.fog_ids[i] = nil
        end
    else
        for i, patch in ipairs(FIELD_FOG) do
            local id = state.fog_ids[i]
            if not id or not World.are_particles_playing(world, id) then
                state.fog_ids[i] = start_fog(world, patch)
            end
        end
    end
    for i, fire in ipairs(FIELD_FIRES) do
        tend_field_fire(world, i, fire)
    end
end

local function current_camera_position()
    local player = Managers.player and Managers.player:local_player()
    local camera_manager = Managers.state.camera
    if not player or not camera_manager or not player.viewport_name then
        return nil
    end
    if not camera_manager:has_viewport(player.viewport_name) then
        return nil
    end
    return camera_manager:camera_position(player.viewport_name)
end

function NightStorm.reset()
    -- Stop local loops while their world exists. The engine has already released its sources after world destruction.
    local manager = Managers.world
    if state and manager and manager:has_world("level_world") and
        manager:world("level_world") == state.world then
        clear_embers(state.world)
        for _, id in pairs(state.fog_ids) do
            if World.are_particles_playing(state.world, id) then World.destroy_particles(state.world, id) end
        end
        for _, record in pairs(state.field_fires) do
            if record.id and World.are_particles_playing(state.world, record.id) then
                World.destroy_particles(state.world, record.id)
            end
        end
        for _,moon in ipairs(state.moon_lights) do
            if Unit.alive(moon.unit) then Light.set_intensity(moon.light,moon.original) end
        end
        if state.sky_dome and Unit.alive(state.sky_dome) then World.destroy_unit(state.world, state.sky_dome) end
        clear_passage(state.world)
        for _, unit in ipairs(state.rock_plugs or {}) do
            if Unit.alive(unit) then World.destroy_unit(state.world, unit) end
        end
        for _, unit in ipairs(state.ridge_rocks or {}) do
            if Unit.alive(unit) then World.destroy_unit(state.world, unit) end
        end
        for _, id in pairs(state.rain_cells) do
            if World.are_particles_playing(state.world, id) then World.stop_spawning_particles(state.world, id) end
        end
        if state.ambience then
            local audio = manager:wwise_world(state.world)
            for _, layer in ipairs({state.ambience.rain, state.ambience.wind, state.ambience.drumming}) do
                if layer.playing and WwiseWorld.is_playing(audio, layer.playing) then
                    WwiseWorld.stop_event(audio, layer.playing)
                end
                WwiseWorld.destroy_manual_source(audio, layer.source)
            end
        end
    end
    state = nil
end

-- Called only while this level's own StateIngame runs (the_last_stronghold.lua checks that). Returns the resources
-- it had to skip, once per level world, so the caller can report them.
function NightStorm.update(dt, layout, daybreak_age)
    local world_manager = Managers.world
    if not world_manager or not world_manager:has_world("level_world") or not Managers.state.event then
        NightStorm.reset()
        return nil
    end
    local world = world_manager:world("level_world")
    if not state or state.world ~= world then
        state = new_state(world)
    end
    local camera_position = current_camera_position()
    if not camera_position then
        clear_embers(world)
        state.sample_x = nil
        return nil
    end
    state.listener_x,state.listener_y,state.listener_z=camera_position.x,camera_position.y,camera_position.z
    state.t = state.t + dt
    local missing = nil
    if not state.started then
        -- The local viewport exists, so its EnvironmentBlender is already listening for volume events.
        state.available, missing = check_resources()
        -- The level runs on the map's own environment when the mod has it, and only that environment has Athel
        -- Yenlui's set.
        state.day_sky = Application.can_get("shading_environment", MAP_ENVIRONMENT)
        -- The package that carries Fortunes of War's rain also carries its night and Empire in Flames' day.
        state.plaza_sky = state.day_sky and Application.can_get("particles", PLAZA_RAIN) and true or false
        register_storm_volumes()
        spawn_layout(world, layout)
        raise_sky_dome()
        state.started = true
    end
    if daybreak_age and not state.dawn_at then
        start_daybreak(daybreak_age)
    end
    update_rain(world, layout, camera_position)
    if state.plaza_sky and COVER_LIGHTING then
        -- The old night for an enclosed view, the new one otherwise, on the held inside/outside state (ROOM).
        local indoors = local_room()
        if indoors ~= (state.indoors or false) then
            state.indoors = indoors
            Managers.state.event:trigger("enable_environment_volume", INDOOR.volume, indoors)
        end
    end
    local timeline = state.timeline
    local i = 1
    while i <= #timeline do
        local entry = timeline[i]
        if entry.t <= state.t then
            table.remove(timeline, i)
            entry.action(unpack(entry.args))
        else
            i = i + 1
        end
    end
    if state.t >= state.next_lightning_t and not state.dawn_at then
        start_lightning()
    end
    local intensity = state.lightning_intensity
    if state.cover_sample and COVER_LIGHTING then
        local shelter = state.ambience and state.ambience.shelter or state.target_shelter or 0
        intensity = math.max(intensity, MOON_INTENSITY) * (1 - shelter)
    end
    if intensity~=state.last_moon_intensity then
        for _,moon in ipairs(state.moon_lights) do
            if Unit.alive(moon.unit) then Light.set_intensity(moon.light,intensity) end
        end
        state.last_moon_intensity=intensity
    end
    keep_fires_burning(world, layout)
    tend_passage(world)
    return missing
end

function NightStorm.debug_state()
    return state
end

return NightStorm
