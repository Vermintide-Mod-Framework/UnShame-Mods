-- The mini-missions' hordes, added to HordeCompositions.
-- The game loads this file as a horde composition file in editor test runs (the Modding Tools Content's mod_tools DLC
-- lists it), where conflict_settings.lua then sets up the hordes' weights. In the game the Custom Missions mod does.
-- The other levels' terror events use Vermintide 2's own hordes.

-- Well Watch and Black Powder: Vermintide 1's two courtyard hordes are Vermintide 2's extra spice hordes, which have the
-- same two variants with the same weights (clan rats, or fewer clan rats with stormvermin patrol leaders), sized for each
-- difficulty. The big one is the large extra spice horde, which also has Vermintide 1's variant names.
HordeCompositions.event_courtyard_extra_spice = table.clone(HordeCompositions.event_extra_spice_small)
HordeCompositions.event_courtyard_extra_big_spice = table.clone(HordeCompositions.event_extra_spice_large)
