function _init()
	scene = create_title_scene()
	fill_alphabet()
	load_words()
end

function _update()
	game_frame += 1
	anim_frame += 0.01
	tick_effects()
	scene.update()
end

function _draw()
	cls()
	scene.draw()
end
