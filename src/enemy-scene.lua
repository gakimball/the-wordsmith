function create_enemy_scene()
  level += 1
  local enemy = progression[level]
  local input_lock = 30

  return {
    update = function()
      input_lock -= 1

      if btnp(4) and input_lock <= 0 then
        scene = create_field_scene()
      end
    end,

    draw = function()
      local excl = (enemy.complication and 'ᶜ9!ᶜ7' or '')

      print('lv.' .. level .. '/' .. level_count, 20, 20, 7)
      print(chr(enemy.char), 20, 30, 9)
      print('ᶜ9'..enemy.name .. ' ᶜ7approaches', 20, 40, 7)
      print(excl .. enemy.description .. excl, 20, 50, 5)
      if input_lock <= 0 then print('🅾️ continue', 20, 70, 10) end
    end,
  }
end
