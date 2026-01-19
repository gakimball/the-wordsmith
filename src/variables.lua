-- Constants
screen_size = 128
alphabet = {}
vowels = {'a', 'e', 'i', 'o', 'u'}
vowels_no_e = {'a', 'i', 'o', 'u'}
vowels_map = { a = true, e = true, i = true, o = true, u = true }
words = {}
word_length = 3
grid_size = 8
grid_columns = 5
cursor_max = grid_columns - 1
meter_max = 100
combo_meter_max = 100
shuffle_meter = 0
shuffle_meter_max = 30 * 5
shuffle_meter_rate = 1
--- @type 'rogue' | 'free'
mode = 'rogue'
level_count = 10
enemies = {
  { name = 'micron',      char = 137, complication = 'small_font', description = 'grid uses LOWERCASE\nletters' },
  { name = 'beefsteak',   char = 140, complication = 'instakill',  description = 'instant kill when\nmeter empties' },
  { name = 'rowrow',      char = 152, complication = 'horz_only',  description = 'must form words\nhorizontally' },
  { name = 'colcol',      char = 153, complication = 'vert_only',  description = 'must form words\nvertically' },
  { name = 'vowel thief', char = 143, complication = 'no_e',       description = 'no letter e in\nthe grid' },
  { name = 'verso',       char = 147, complication = 'reverse',    description = 'must form words\nbackwards' },
  { name = 'spintron',    char = 133, complication = 'shuffle',    description = 'grid scrambles after\neach word made' }
}
generic_enemies = {
  { name = 'lots of bees', char = 132 },
  { name = 'orboid', char = 134 },
  { name = 'the eye', char = 136 },
  { name = 'evil house', char = 138 },
  { name = 'sawtooth', char = 150 },
}
upgrade_pool = {
  { name = 'increase enemy meter', description = 'get more time between\nenemy attacks', use = function() meter_max = 125 end, },
  { name = 'bigger grid', description = 'add an extra row and\ncolumn of letters', use = function() grid_columns += 1; cursor_max += 1 end, },
  { name = 'highlight vowels', description = 'vowels appear in blue', use = function() upgrades.highlight_vowels = true end, },
  { name = 'highlight enemy weakness', description = 'enemy weakness appears\nin orange', use = function() upgrades.highlight_weakness = true end, },
  { name = 'combo meter', description = 'do more damage when you\nfind words quickly', use = function() upgrades.combos = true end, },
}
weakness_pool = { 'b', 'c', 'd', 'f', 'g', 'h', 'j', 'k', 'l', 'm', 'n', 'p', 'r', 's', 't', 'v', 'w', 'z' }

-- Game state
level = 0
progression = {}
grid = {}
cursor_x = 0
cursor_y = 0
match_log = {}
meter_current = meter_max
meter_rate = 0.1
combo_meter_current = 0
combo_meter_rate = 0.5
player_hp = 3
enemy_hp = 10
--- TODO: no_upgrades
--- @type nil | 'small_font' | 'instakill' | 'horz_only' | 'vert_only' | 'no_e' | 'reverse' | 'shuffle'
complication = nil
--- @type string | nil
weakness = nil
found_weakness = false
upgrades = {
  highlight_vowels = false,
  highlight_weakness = false,
  combos = false,
}
current_combo = 0

-- UI constants
highlighted_letters = {}
meter_draw_y = 26
grid_draw_y = 55
cursor_holding = true
game_frame = 0
anim_frame = 0
effects = {}

-- Debugging
debug_flags = {
  weak_enemy = false,
  short_free_timer = false,
  start_on_level = nil,
}

-- Current scene
scene = nil
