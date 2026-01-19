function create_game_over_scene()
  local input_lock = 60

  return {
    update = function()
      input_lock -= 1

      if btnp(4) and input_lock <= 0 then
        run()
      end
    end,

    draw = function()
      if input_lock >= 30 then
        print('🐱', 58, 50, 5)
      elseif input_lock >= 0 and not flash(1) then
        print('🐱', 58, 50, 5)
      end
      print('game over', 45, 60, 5)
      if input_lock <= 0 then print('🅾️ restart', 44, 100, 10) end
    end,
  }
end
