function create_instructions_scene()
  local page = 1
  local instructions1 = {
    'highlight ᶜc'..word_length..'-letter words\nᶜ7and press 🅾️ to clear them',
    'hold 🅾️ and use arrows to\nᶜcrotate ᶜ7the grid',
    'find words ᶜcquickly ᶜ7to\navoid taking damage',
    'each enemy is ᶜcweak ᶜ7to\na random consonant',
    '🅾️ next',
  }
  local instructions2 = {
    'if you ᶜcrun out ᶜ7of vowels,\nmore will be added',
    "ᶜcpress ❎ ᶜ7to generate\na new grid",
    'use this when you\'re\nᶜctotally stuckᶜ7',
    '🅾️ done',
  }

  return {
    update = function()
      if btnp(4) then
        if page == 1 then
          page = 2
        else
          scene = create_title_scene()
        end
      end
    end,

    draw = function()
      instructions = page == 1 and instructions1 or instructions2
      for i, inst in pairs(instructions) do
        print(inst, 10, i * 20, i == #instructions and 10 or 7)
      end
    end
  }
end
