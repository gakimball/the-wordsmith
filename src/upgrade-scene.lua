function create_upgrade_scene()
  local get_upgrade = create_pool(upgrade_pool)
  local options = {
    get_upgrade(),
    get_upgrade(),
    { name = '+1 health', description = 'heal thyself', use = function() player_hp += 1 end, },
  }
  local cursor = 1
  local input_lock = false

  return {
    update = function()
      if input_lock then return end

      if btnp(2) then
        cursor = cursor == 1 and #options or cursor - 1
      elseif btnp(3) then
        cursor = cursor == #options and 1 or cursor + 1
      elseif btnp(4) then
        input_lock = true
        sfx(0, 0)
        add_effect(create_timeout_effect(30, function() select_upgrade(options[cursor]) end))
      end
    end,

    draw = function()
      local draw_y = 15
      local draw_x = 10

      print(chr(130) .. ' choose an upgrade ▒▒▒▒▒', draw_x, draw_y, 7)
      draw_y += 20;

      for i, option in pairs(options) do
        local highlighted = i == cursor
        local dont_draw = input_lock and highlighted and not flash(1)

        if not dont_draw then
          print(option.name, draw_x, draw_y, highlighted and 10 or 7)
        end
        draw_y += 8
        print(option.description, draw_x, draw_y, 5)
        draw_y += 18
      end
    end,
  }
end

function select_upgrade(upgrade)
  upgrade.use()
  del(upgrade_pool, upgrade)
  scene = create_enemy_scene()
end
