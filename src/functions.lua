function fill_alphabet()
  for i = 0, 25 do
    add(alphabet, chr(97 + i))
  end
  del(alphabet, 'q')
end

function fill_grid()
  while #grid < (grid_columns ^ 2) do
    local char = rnd(alphabet)

    if not (complication == 'no_e' and char == 'e') then
      add(grid, char)
    end
  end

  check_for_vowels()
end

function load_words()
  for word in all(split(words_raw, '\n')) do
    words[word] = true
  end
end

function damage_player()
  if complication == 'instakill' then
    player_hp = 0
  else
    player_hp -= 1
  end

  if player_hp <= 0 then
    scene = create_game_over_scene()
  end
end

function check_for_matches()
  local matches = get_matches()
  handle_matches(matches)
  fill_empty_grid_spots()

  if #matches > 0 and upgrades.combos then
    combo_meter_current = combo_meter_max
    current_combo += 1
  end

  if #matches > 0 and complication == 'shuffle' then
    grid = {}
    fill_grid()
  end

  check_for_vowels()

  return #matches > 0
end

function get_target_indexes_horz()
  local start = cursor_y * grid_columns
  local indexes = {}
  for i = 1, grid_columns do
    add(indexes, start + i)
  end
  return indexes
end

function get_target_indexes_vert()
  local start = cursor_x + 1
  local indexes = {}
  for i = 0, grid_columns - 1 do
    add(indexes, start + (grid_columns * i))
  end
  return indexes
end

function compute_highlighted_letters()
  highlighted_letters = {}

  for i in all(get_target_indexes_horz()) do
    highlighted_letters[i] = true
  end

  for i in all(get_target_indexes_vert()) do
    highlighted_letters[i] = true
  end
end

function get_matches()
  local matches = {}

  if complication ~= 'vert_only' then
    for idx in all(get_target_indexes_horz()) do
      local str, idxs = get_grid_word(idx, 'horz')
      if words[str] then
        add(matches, { idxs, str })
      end
    end
  end

  if complication ~= 'horz_only' then
    for idx in all(get_target_indexes_vert()) do
      local str, idxs = get_grid_word(idx, 'vert')
      if words[str] then
        add(matches, { idxs, str })
      end
    end
  end

  return matches
end

function get_grid_word(idx, dir)
  local reverse = complication == 'reverse'
  local word = ''
  local idxs = {}
  local offset = dir == 'horz' and 1 or grid_columns
  if reverse then offset *= -1 end

  for i=0, word_length - 1 do
    local grid_index = idx + (offset * i)
    add(idxs, grid_index)
    word = word .. (grid[grid_index] or '')
  end

  return word, idxs
end

function handle_matches(matches)
  local damage = 0
  local in_combo = upgrades.combos and combo_meter_current > 0

  for match in all(matches) do
    local idxs, str = unpack(match)
    add(match_log, str, 1)
    damage += in_combo and 2 or 1

    for idx in all(idxs) do
      if grid[idx] == weakness then
        found_weakness = true
        damage += 1
      end
      grid[idx] = ' '
    end
  end

  enemy_hp -= damage
  meter_current += damage * 20
  meter_current = min(meter_current, meter_max)
end

function fill_empty_grid_spots()
  for i, cell in pairs(grid) do
    local cell_below = grid[i + grid_columns]

    if cell ~= ' ' and cell_below ~= nil and cell_below == ' ' then
      printh('Move ' .. i .. ' down to ' .. (i + grid_columns))
      grid[i] = ' '
      grid[i + grid_columns] = cell
    end

    if cell == ' ' and i <= grid_columns then
      grid[i] = rnd(alphabet)
    end
  end

  if not is_grid_filled() then
    fill_empty_grid_spots()
  end
end

function is_grid_filled()
  for cell in all(grid) do
    if cell == ' ' then return false end
  end
  return true
end

function get_grid_idx_from_xy(x, y)
  return (y * grid_columns) + x + 1
end

function clone_table(tbl)
  local out = {}
  for k, v in pairs(tbl) do out[k] = v end
  return out
end

function check_for_vowels()
  if grid_has_vowels() then return end

  local get_idx = create_pool(nums_to_array(1, #grid))

  for _ = 1, 5 do
    grid[get_idx()] = rnd(complication == 'no_e' and vowels_no_e or vowels)
  end
end

function grid_has_vowels()
  for letter in all(grid) do
    if letter == 'a' or letter == 'e' or letter == 'i' or letter == 'o' or letter == 'u' then
      return true
    end
  end

  return false
end

function create_pool(tbl)
  local pool = clone_table(tbl)

  return function()
    local idx = flr(rnd(#pool)) + 1
    return deli(pool, idx)
  end
end

function nums_to_array(from, to)
  local out = {}

  for i = from, to do
    add(out, i)
  end

  return out
end

function format_time(time, fps)
  local seconds = ceil(time / fps)

  return flr(seconds / 60) .. ':' .. leading_zero(seconds % 60)
end

function leading_zero(num)
  return num < 10 and ('0'..num) or tostr(num)
end

function draw_wavy_text(text, x, y, color, size)
  for i = 1, #text do
    offset = i * 1.05
    ci = cos(anim_frame + offset)
    si = sin(anim_frame + offset)
    dxi = ci * size
    dyi = si * size
    col = color == 'rainbow' and (7 + abs(flr(si * 5))) or color

    print(text[i], x + i * 5, y + dyi, col)
  end
end

function flash(period)
  return flr(game_frame / period) % 2 == 0
end

function create_timeout_effect(frames, cb)
  local frames_left = frames

  return function()
    frames_left -= 1

    if frames_left <= 0 then
      cb()
      return false
    end

    return true
  end
end

function add_effect(cb)
  add(effects, cb)
end

function tick_effects()
  for cb in all(effects) do
    if not cb() then
      del(effects, cb)
    end
  end
end
