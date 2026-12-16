"""Makes the briefings bank, tools/briefings/GeneratedSoundBanks/Windows/mini_missions_v1_port_briefings.bnk, from
Lohner's briefings on Vermintide 1's loading screens. Add it to the mod with vmb add soundbank afterwards.

Vermintide 1 has the lines in its wwise/English(US)/npc_innkeeper bank. They play on the game's npc_vo bus, unplaced.
"""
import argparse, os

import vt1_audio, wwise_bank

HERE = os.path.dirname(os.path.abspath(__file__))
PROJECT = os.path.join(HERE, 'briefings', 'briefings.wproj')
BANK = 'mini_missions_v1_port_briefings'
VT1_BANK = 'wwise/English(US)/npc_innkeeper'
BUS = 'npc_vo'

# The lines Vermintide 1's level settings list for the five levels
LINES = [
    'nik_loading_screen_courtyard_01',
    'nik_loading_screen_docks_01',
    'nik_loading_screen_docks_02',
    'nik_loading_screen_farm_01',
    'nik_loading_screen_farm_02',
    'nik_loading_screen_bridge_01',
    'nik_loading_screen_bridge_02',
    'nik_loading_screen_bridge_03',
    'nik_loading_screen_bridge_04',
    'nik_loading_screen_city_wall_01',
    'nik_loading_screen_city_wall_02',
]


def main():
    parser = argparse.ArgumentParser(description='Makes the briefings bank from Vermintide 1\'s loading screen lines.')
    parser.add_argument('vt1', help='Vermintide 1\'s folder (the one with bundle)')
    parser.add_argument('wwise', help='Wwise 2018.1\'s folder (the one with Authoring)')
    args = parser.parse_args()

    files = vt1_audio.event_files(os.path.join(args.vt1, 'bundle'), VT1_BANK, LINES)
    sounds = [wwise_bank.Sound(line, files[line], BUS) for line in LINES]
    path = wwise_bank.build(PROJECT, BANK, sounds, args.wwise)
    print('wrote', path, os.path.getsize(path), 'bytes')


if __name__ == '__main__':
    main()
