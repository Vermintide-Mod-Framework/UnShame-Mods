# Converting the inn

`levels/red_moon_inn/red_moon_inn/world.level` was made from Vermintide 1's Red Moon Inn (`levels/inn/world`) by `convert_level.py`,
and is now worked on in the editor. `convert_level.py` writes the whole level again, so running it loses what was done in the editor.
`add_stand_ins.py` adds the stand-ins for the inn's missing pieces (`STAND_INS` in `convert_level.py`) to the level as it is.

Vermintide 1 only has the level compiled, in its bundles, and a compiled level keeps names as hashes. The converter reads it, and
names what it can by hashing the names Vermintide 2 has: the files of the Modding Tools Content and of the SDK's `core`. What
Vermintide 2 doesn't have is left out of the level and listed in `missing.txt`, under the names Vermintide 1's own strings give it.

1. Collect the strings of Vermintide 1's bundles (a few minutes; only needed once):

        python vt1_strings.py "<Vermintide 1>" vt1_strings.txt

2. Convert, which starts the level over:

        python convert_level.py "<Vermintide 1>" "<Modding Tools Content>/content" "<Vermintide 2 SDK>" vt1_strings.txt ../levels/red_moon_inn/red_moon_inn/world.level ../missing.txt

   Or add the stand-ins to the level as it is, with the same arguments:

        python add_stand_ins.py "<Vermintide 1>" "<Modding Tools Content>/content" "<Vermintide 2 SDK>" vt1_strings.txt ../levels/red_moon_inn/red_moon_inn/world.level ../missing.txt

   Reload the level in the editor afterwards: saving the copy the editor has open writes over the file.

The heroes' rooms are levels of their own in the inn's bundle, which Vermintide 1 loads behind the doorways upstairs, at the
inn's units with `room_id` script data. `convert_level.py` converts them with the level to read and the name to give it:

    python convert_level.py ... ../levels/red_moon_inn/rooms/<hero>/world.level ../missing_rooms/<hero>.txt --vt1-level levels/inn/rooms/<hero>/world --level-resource levels/red_moon_inn/rooms/<hero>/world

The inn's environment is converted the same way, to `levels/red_moon_inn/environment/red_moon_inn.shading_environment`. What
Vermintide 2's template doesn't have is listed in `environment_missing.txt`. The inn's baked global probes, which give its
ambient light, are taken from Vermintide 1's bundle into `levels/red_moon_inn/environment/textures`:

    python convert_environment.py "<Vermintide 1>" "<Modding Tools Content>/content" "<Vermintide 2 SDK>" vt1_strings.txt ../levels/red_moon_inn/environment/red_moon_inn.shading_environment ../environment_missing.txt

Other levels of Vermintide 1 are converted with the package that has them, and their environment the same way; the inn's
own stand-ins and fixes are only used for the inn. Vermintide 1's sky texture is decoded to 16 bit floats for Vermintide 2's
sky. For example, Well Watch:

    python convert_environment.py ... <mod>/levels/<mod>/well_watch/environment/well_watch.shading_environment <report> --mod-dir <mod> --package resource_packages/levels/courtyard_level --vt1-environment environment/courtyard_02 --texture-folder levels/<mod>/well_watch/environment/textures
    python convert_level.py ... <mod>/levels/<mod>/well_watch/world.level <report> --package resource_packages/levels/courtyard_level --vt1-level levels/courtyard_level/world --level-resource levels/<mod>/well_watch/world --shading-environment levels/<mod>/well_watch/environment/well_watch --nav-tag-volumes <world_nav_tag_volumes.lua>

A volume's type is what makes it an invisible wall (a mover blocker), a place enemies don't spawn (a nav tag volume) or a
damage volume. Vermintide 1's compiled level has no types in its volumes, so `volume_types.py` finds them: the walls from
the collision the level has for them, and the rest from the level's `world_nav_tag_volumes.lua`. Pass that file to
`--nav-tag-volumes`, decompiled from Vermintide 1's bundles (a Lua resource, `levels/<level>/world_nav_tag_volumes`), or
only the walls get their types. For a level that has been edited since it was converted, `volume_types.py` sets the
types in its `world.level` instead:

    python volume_types.py "<Vermintide 1>" "<Modding Tools Content>/content" resource_packages/levels/courtyard_level levels/courtyard_level/world <world_nav_tag_volumes.lua> <mod>/levels/<mod>/well_watch/world.level

The editor writes the level's own `world_nav_tag_volumes.lua` and bakes the nav tags into the nav mesh from these types,
so after they change, generate the nav mesh again.

A level's terrain is a unit of its own in Vermintide 1. `port_terrain.py` makes it a Vermintide 2 terrain unit, with its
heightmap, a blend map of its layers and its material, and `convert_level.py` places it with `--substitute`:

    python port_terrain.py "<Vermintide 1>" "<Modding Tools Content>/content" resource_packages/levels/courtyard_level <terrain unit hash> <mod> levels/<mod>/well_watch/terrain well_watch_terrain
    python convert_level.py ... --substitute <terrain unit hash>=levels/<mod>/well_watch/terrain/well_watch_terrain

A unit of the inn that Vermintide 2 doesn't have can be ported from Vermintide 1's bundle with `port_unit.py`, by the hash of
its name. It writes the unit's source files to a folder of the mod: its mesh, material and textures. Add the unit to
`SUBSTITUTES` in `convert_level.py` so that converting the level again places it:

    python port_unit.py "<Vermintide 1>" "<Modding Tools Content>/content" <unit hash> .. levels/red_moon_inn/units <name>

A unit of another level is ported from its package, with `--package`; `--solid` makes players collide with its convex
hull, as with a wall, and `--mesh-solid` with its meshes as they are, for a bridge or a building players walk on or in.
`--vt1-collision` gives it the hulls, capsules, boxes and blocking meshes it has in Vermintide 1, as for a tree whose trunk blocks and whose leaves
don't. Materials Vermintide 2 has are used as they are, and those it doesn't are ported or, when made with Vermintide 1's own
shaders, given a Vermintide 2 material in `MATERIAL_SUBSTITUTES` or a Vermintide 2 parent in `MATERIAL_PARENTS`. With `--vt1-materials`, Vermintide 1's materials and textures are ported even
where Vermintide 2 has ones of the same names, for a unit whose look Vermintide 2 changed. They're named after the material's
hash, so units that share a material share one copy. A DXT3 texture is made DXT5. One in another format
is Vermintide 2's of the same name.

A unit with shadow meshes casts its shadow from them. One without casts it from the meshes it shows.

Some units Vermintide 2 has only have its red placeholder material (`units/materials/d/default_red`), such as Vermintide 1's
tunnel rocks. `--materials-only` ports just a unit's Vermintide 1 materials and prints each slot's, for the level's placements
of the unit to use instead (the placement's `materials`, and `MaterialSlots` in the editor's metadata). A material whose parent
Vermintide 2 doesn't have is not ported, and has to be made by hand. `set_materials.py` gives every placement of a unit
in a level a material for one of its slots:

    python set_materials.py <world.level> <unit> <slot> <material>

Vermintide 1's levels play sounds from banks of their own, which Vermintide 2's Wwise can't load. `port_sounds.py list`
shows each event a level's emitters, flow and sound environments play, with its bank, whether Vermintide 2 ships that
bank, and its positioning; `search` finds events in banks that ship; `apply` replaces events from a JSON map of old to
new and prints the banks the level's package needs. An emitter plays its event where it is, so it needs a 3D event; an
event the flow plays with no unit or position needs a 2D one.

    python port_sounds.py list "<Modding Tools Content>/content" <world.level>
    python port_sounds.py apply "<Modding Tools Content>/content" <world.level> <replacements.json>

`compiled_flow.py` prints a level's flow: its events, the script functions it calls with their values, its level units with
their flow events and inputs, and what each node connects to:

    python compiled_flow.py "<Vermintide 1>" "<Modding Tools Content>/content" vt1_strings.txt <package> <level>

`port_flow.py` writes it into a converted level as the editor's flow graph, with the level's triggers and the stories the
flow plays. The editor keeps the graph in the level's editor metadata and writes the flow the game runs from it, so the level
has to be saved in the editor afterwards. Script nodes become Vermintide 2's nodes with the same function, and what Vermintide
2 doesn't have is left out and listed. The graph is laid out in a row for each event that starts something, in a group titled
after it. Each part is only written into a level that doesn't have it yet; `--layout-only` lays out the graph a level already
has, and changes nothing else. `--story-events` gives a level's stories and story nodes their timed events and connections,
and each story node's story id link to its networked story node, for a level converted before the port wrote them:

    python port_flow.py "<Vermintide 1>" "<Modding Tools Content>/content" "<Vermintide 2 SDK>" vt1_strings.txt <package> <level> <world.level> --level-resource levels/<mod>/<name>/world

The numbers of the kinds of flow node come from `flow_node_types.json`, which `flow_node_types.py` makes by compiling a test
level with the Vermintide 2 SDK (a few minutes):

    python flow_node_types.py "<Vermintide 2 SDK>" <work folder>

`compiled_level.py` says how the compiled level was read. Its fields were found by comparing Vermintide 2's keep, which is
compiled in Vermintide 2's bundles and in source in the Content: both games' compiled levels are laid out the same way, with a few
differences.
