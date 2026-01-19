function create_ending_scene()
  local input_lock = 30

  return {
    update = function()
      input_lock -= 1

      if btnp(4) and input_lock <= 0 then
        run()
      end
    end,

    draw = function()
      draw_wavy_text("congrat's\nyour winner", 5, 45, 'rainbow', 6)

      -- for i, enemy in pairs(progression) do
      --   local offset_x = (i - 1) *
      --   print(chr(enemy.char), 49, 60)
      -- end

      if input_lock <= 0 then print('🅾️ continue', 40, 100, 10) end
    end,
  }
end
