title_text =[[w   w
w   wᶜcthe
ᶜ7w w ᶜcword
ᶜ7ww ᶜcwarrior
ᶜ7w   w
]]

title_text = [[w   w
w   wᶜcthe
ᶜ7w w ᶜcword
ᶜ7ww wwᶜcsmith
ᶜ7w   w
]]

function create_title_scene()
  local menu_index = 1
  local items = { 'instructions', 'rogue play', 'free play' }
  local desc = { '', 'clear 10 stages\nwithout failing', 'match words for\ntwo minutes' }
  local actions = { show_instructions, start_rogue_game, start_free_game }
  local lock_input = false

  return {
    update = function()
      if lock_input then return end

      if btnp(4) then
        lock_input = true
        sfx(0, 0)
        add_effect(create_timeout_effect(30, actions[menu_index]))
      elseif btnp(2) and menu_index > 1 then
        menu_index -= 1
      elseif btnp(3) and menu_index < #items then
        menu_index += 1
      end
    end,
    draw = function()
      print(title_text, 30, 30, 7)
      -- draw_wavy_text('wordlike', 30, 45, 'rainbow', 6)

      for i, item in pairs(items) do
        local selected = menu_index == i
        local dont_draw = lock_input and selected and not flash(1)

        if not dont_draw then
          print(item, 30, 60 + (i * 8), selected and 10 or 7)
        end

        if selected then
          print(desc[i], 30, 70 + #items * 8, 5)
        end
      end
    end,
  }
end

function show_instructions()
  scene = create_instructions_scene()
end

function start_rogue_game()
  local get_enemy = create_pool(enemies)
  local get_generic = create_pool(generic_enemies)

  for i = 1, 10 do
    if i % 2 == 0 then
      add(progression, get_enemy())
    else
      local props = clone_table(get_generic())
      props.complication = nil
      props.description = 'no special ability'

      add(progression, props)
    end
  end

  if debug_flags.start_on_level then
    level = debug_flags.start_on_level - 1
  end

  scene = create_enemy_scene()
end

function start_free_game()
  mode = 'free'
  grid_columns += 1
  cursor_max += 1
  scene = create_field_scene()
end
