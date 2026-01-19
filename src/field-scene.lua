function create_field_scene()
  match_log = {}
  time_left = 30 * 120
  local enemy = progression[level]
  local handled_first_btn_press = false

  if mode == 'rogue' then
    complication = enemy.complication
    weakness = rnd(weakness_pool)
    meter_current = meter_max
    enemy_hp = flr(8 + (level * 1.5))
    found_weakness = false
    combo_meter_current = 0
    current_combo = 0

    if debug_flags.weak_enemy then
      enemy_hp = 1
    end
  end

  if mode == 'free' and debug_flags.short_free_timer then
    time_left = 30 * 5
  end

  fill_grid()
  compute_highlighted_letters()

  return {
    update = function()
      if mode == 'rogue' then
        tick_rogue_mode()
      else
        tick_free_mode()
      end

      if shuffle_meter > 0 then
        shuffle_meter -= shuffle_meter_rate
      end

      local found_matches = false

      if not cursor_holding and btnp(4) then
        found_matches = check_for_matches()
      end

      if not btn(4) then
        handled_first_btn_press = true
      end

      local prev_cursor_holding = cursor_holding
      cursor_holding = handled_first_btn_press and btn(4)

      if found_matches then
        sfx(0, 1)
      else
        if not prev_cursor_holding and cursor_holding then
          sfx(1, 0)
        end
      end

      if cursor_holding then
        handle_cursors_holding()
      else
        handle_cursors_default()
      end
    end,

    draw = function()
      local grid_draw_x = (screen_size - (grid_columns * grid_size)) / 2

      -- Letters
      for i = 1, #grid do
        local offset = i - 1
        local x = (offset % grid_columns) * grid_size
        local y = flr(offset / grid_columns) * grid_size
        local highlight_color = cursor_holding and 10 or 7
        local color = highlighted_letters[i] and highlight_color or 6
        local char = grid[i]
        if upgrades.highlight_vowels and vowels_map[char] then color = 12 end
        if upgrades.highlight_weakness and weakness == char then color = 9 end
        if not char then
          char = ' '
        elseif complication == 'small_font' then
          char = chr(ord(grid[i]) - 32)
        end
        print(char, grid_draw_x + x, grid_draw_y + y, color)
      end

      -- Arrows
      -- up, down, left, right
      local arrow_color = cursor_holding and 10 or 7
      print(chr(148), grid_draw_x + (cursor_x * grid_size) - 2, grid_draw_y - 8, arrow_color)
      print(chr(131), grid_draw_x + (cursor_x * grid_size) - 2, grid_draw_y + (grid_size * grid_columns), arrow_color)
      print(chr(139), grid_draw_x - 10, grid_draw_y + (cursor_y * grid_size), arrow_color)
      print(chr(145), grid_draw_x + (grid_columns * grid_size) - 2, grid_draw_y + (cursor_y * grid_size), arrow_color)

      local meter_draw_x = (screen_size - 62) / 2
      if mode == 'rogue' then
        if enemy_hp > 0 then
          -- Enemy meter
          local pct = flr(meter_current / 10)
          for i = 0, 9 do
            print(chr(pct >= i and 128 or 129), meter_draw_x + (i * 6), meter_draw_y, 8)
          end

          -- Combo meter
          if upgrades.combos then
            local pct = flr(combo_meter_current / 10)
            for i = 0, 9 do
              print(chr(pct > i and 128 or 129), meter_draw_x + (i * 6), meter_draw_y + 6, 12)
            end
          end

          -- Stats
          print(chr(135) .. player_hp, meter_draw_x - 3, meter_draw_y - 18, 8)
          print(chr(135) .. enemy_hp, meter_draw_x + 48, meter_draw_y - 18, 9)
          print(chr(130), meter_draw_x, meter_draw_y - 10, 7)
          print(chr(enemy.char), meter_draw_x + 53, meter_draw_y - 10, 7)
        else
          draw_wavy_text('victory!', meter_draw_x + 5, 22, 'rainbow', 7)
        end
      else
        local score_text = 'score:' .. #match_log
        local time_draw_x = meter_draw_x + 14
        local time_draw_y = 20

        if time_left > 0 then
          print(format_time(time_left, 30), time_draw_x + 5, time_draw_y, 7)
          print(score_text, time_draw_x, time_draw_y + 8, 7)
        else
          draw_wavy_text(score_text, time_draw_x - 5, time_draw_y, 'rainbow', 10)
        end
      end

      -- Logs
      local log = ''
      if found_weakness then
        log = log .. 'ᶜ9weak to ' .. weakness .. '! '
      end
      if upgrades.combos and current_combo > 1 then
        log = log .. 'ᶜc' .. current_combo .. 'x combo! '
      end
      if shuffle_meter > 0 then
        log = log .. 'ᶜ3❎ ' .. ceil(shuffle_meter / 30) .. 'S'
      end
      print(log, 3, screen_size - 16, 7)
      for i = 1, 10 do
        print(match_log[i] or '', -12 + (15 * i), screen_size - 8, 4)
      end
    end,
  }
end

function tick_rogue_mode()
  if player_hp > 0 and enemy_hp > 0 then
    meter_current -= meter_rate
    combo_meter_current = max(0, combo_meter_current - combo_meter_rate)

    if combo_meter_current == 0 then
      current_combo = 0
    end

    if meter_current <= 0 then
      damage_player()
      meter_current = meter_max
    end
  end

  if enemy_hp <= 0 and not cursor_holding and btnp(4) then
    if level == 10 then
      scene = create_ending_scene()
    elseif level % 3 == 0 then
      scene = create_upgrade_scene()
    else
      scene = create_enemy_scene()
    end
  end
end

function tick_free_mode()
  if time_left > 0 then
    time_left -= 1
  end

  if time_left <= 0 and not cursor_holding and btnp(4) then
    end_free_game()
  end
end

function handle_cursors_default()
  if btnp(0) then
    cursor_x -= 1
    if cursor_x < 0 then cursor_x = cursor_max end
    compute_highlighted_letters()
  elseif btnp(1) then
    cursor_x += 1
    if cursor_x > cursor_max then cursor_x = 0 end
    compute_highlighted_letters()
  end

  if btnp(2) then
    cursor_y -= 1
    if cursor_y < 0 then cursor_y = cursor_max end
    compute_highlighted_letters()
  elseif btnp(3) then
    cursor_y += 1
    if cursor_y > cursor_max then cursor_y = 0 end
    compute_highlighted_letters()
  end

  if btnp(5) and shuffle_meter == 0 then
    grid = {}
    fill_grid()
    shuffle_meter = shuffle_meter_max
  end
end

function handle_cursors_holding()
  local indexes = nil
  local dir = 0

  if btnp(0) then
    indexes = get_target_indexes_horz()
    dir = -1
  elseif btnp(1) then
    indexes = get_target_indexes_horz()
    dir = 1
  end

  if btnp(2) then
    indexes = get_target_indexes_vert()
    dir = -1
  elseif btnp(3) then
    indexes = get_target_indexes_vert()
    dir = 1
  end

  if indexes then
    local letters = {}
    for i in all(indexes) do add(letters, grid[i]) end
    if dir > 0 then
      add(letters, deli(letters, #letters), 1)
    else
      add(letters, deli(letters, 1))
    end
    for tbl_index, grid_index in pairs(indexes) do grid[grid_index] = letters[tbl_index] end
    sfx(3, 0)
    check_for_matches()
  end
end

function end_free_game()
  run()
end
