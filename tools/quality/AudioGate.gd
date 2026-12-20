extends Node

const DIR := "res://.godot/quality_audio/"
var tree: SceneTree


func _ready() -> void:
	tree = get_tree()
	if not OS.get_cmdline_user_args().has("--uji-audio"):
		tree.quit(2)
		return
	tree.current_scene = null
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	GameManager._checkpoint_path = DIR + "scratch.dat"
	run.call_deferred()


func _wait_frames(count: int = 3) -> void:
	for _i in range(count):
		await tree.process_frame


func _assert_near(actual: float, expected: float, tol: float, label: String) -> void:
	assert(absf(actual - expected) < tol, "%s: expected %.3f +/- %.3f, got %.3f" % [label, expected, tol, actual])


func _run_stage1() -> void:
	GameManager.go_to_stage(1)
	await tree.scene_changed
	await _wait_frames(4)
	var sim: Node = tree.current_scene.get_node("Simulasi2D")
	var audio: Node = sim.get_node("AudioGirah")
	var st: Dictionary = audio.get_active_bgm_state()
	assert(not bool(st.is_boss_mode), "Stage 1 must not be in boss mode")
	assert(bool(st.primary_playing) and bool(st.alt_playing), "Stage 1 both BGM streams must play")
	assert(bool(st.primary_loop) and bool(st.alt_loop), "Stage 1 both BGM streams must loop")
	assert(str(st.primary_path).ends_with("zona_aman.ogg"), "Stage 1 primary should be zona_aman.ogg")
	assert(str(st.alt_path).ends_with("zona_hutan.ogg"), "Stage 1 alt should be zona_hutan.ogg")
	_assert_near(float(st.blend), 0.0, 0.001, "Stage 1 initial blend")
	_assert_near(float(st.primary_db), -6.0, 0.25, "Stage 1 opening dialogue ducking")
	assert(float(st.alt_db) <= -79.0, "Stage 1 forest track must be silent initially")

	sim.dialogue.finish_lines()
	await _wait_frames(3)
	st = audio.get_active_bgm_state()
	_assert_near(float(st.primary_db), -2.0, 0.25, "Stage 1 safe zone after dialogue")
	assert(float(st.alt_db) <= -79.0, "Stage 1 alt stays silent in village")

	EventBus.lontar_toggled.emit(true)
	await _wait_frames(2)
	st = audio.get_active_bgm_state()
	_assert_near(float(st.primary_db), -6.0, 0.25, "Stage 1 lontar duck on")
	EventBus.lontar_toggled.emit(false)
	await _wait_frames(2)
	st = audio.get_active_bgm_state()
	_assert_near(float(st.primary_db), -2.0, 0.25, "Stage 1 lontar duck off")

	EventBus.pause_toggled.emit(true)
	await _wait_frames(2)
	st = audio.get_active_bgm_state()
	assert(bool(st.primary_paused) and bool(st.alt_paused), "Stage 1 pause must pause both tracks")
	EventBus.pause_toggled.emit(false)
	await _wait_frames(2)
	st = audio.get_active_bgm_state()
	assert(not bool(st.primary_paused) and not bool(st.alt_paused), "Stage 1 resume must unpause both tracks")

	sim.player_bahula.global_position = Vector2(1600.0, 1500.0)
	assert(not GameManager.is_position_in_safe_zone(Vector2(1600.0, 1500.0)), "Stage 1 forest coord must be danger zone")
	GameManager.complete_switch_character(GameManager.ActiveCharacter.BAHULA)
	await _wait_frames(3)
	if not sim.dialogue.mode.is_empty():
		sim.dialogue.finish_lines()
	await tree.create_timer(1.45).timeout
	st = audio.get_active_bgm_state()
	assert(float(st.blend) >= 0.98, "Stage 1 should fade to forest BGM, got %.3f" % float(st.blend))
	assert(float(st.primary_db) <= -79.0, "Stage 1 safe track should be muted in forest")
	_assert_near(float(st.alt_db), 2.5, 0.25, "Stage 1 forest track level")

	GameManager.complete_switch_character(GameManager.ActiveCharacter.TABIB)
	await _wait_frames(3)
	if not sim.dialogue.mode.is_empty():
		sim.dialogue.finish_lines()
	await tree.create_timer(1.45).timeout
	st = audio.get_active_bgm_state()
	assert(float(st.blend) <= 0.02, "Stage 1 should fade back to safe BGM, got %.3f" % float(st.blend))
	_assert_near(float(st.primary_db), -2.0, 0.25, "Stage 1 safe track level after switch")
	assert(float(st.alt_db) <= -79.0, "Stage 1 forest track muted back in village")
	print("AUDIO_STAGE1_OK")


func _run_stage2() -> void:
	GameManager.go_to_stage(2)
	await tree.scene_changed
	await _wait_frames(4)
	var sim: Node = tree.current_scene.get_node("Simulasi2D")
	var audio: Node = sim.get_node("AudioSendang")
	var st: Dictionary = audio.get_active_bgm_state()
	assert(not bool(st.is_boss_mode), "Stage 2 must not be in boss mode")
	assert(str(st.primary_path).ends_with("zona_aman.ogg"), "Stage 2 primary should be zona_aman.ogg")
	_assert_near(float(st.blend), 0.0, 0.001, "Stage 2 initial blend")

	sim.player_bahula.global_position = Vector2(1600.0, 1200.0)
	assert(not GameManager.is_position_in_safe_zone(Vector2(1600.0, 1200.0)), "Stage 2 forest coord must be danger zone")
	GameManager.complete_switch_character(GameManager.ActiveCharacter.BAHULA)
	await tree.create_timer(1.45).timeout
	st = audio.get_active_bgm_state()
	assert(float(st.blend) >= 0.98, "Stage 2 should fade to forest BGM, got %.3f" % float(st.blend))

	GameManager.north_gate_unlocked = true
	await tree.create_timer(1.65).timeout
	st = audio.get_active_bgm_state()
	assert(float(st.blend) <= 0.05, "Stage 2 should return calm after north gate unlocks, got %.3f" % float(st.blend))
	print("AUDIO_STAGE2_OK")


func _run_stage3() -> void:
	GameManager.go_to_stage(3)
	await tree.scene_changed
	await _wait_frames(4)
	var sim: Node = tree.current_scene.get_node("Simulasi2D")
	var audio: Node = sim.get_node("Stage01Audio")
	var st: Dictionary = audio.get_active_bgm_state()
	assert(not bool(st.is_boss_mode), "Stage 3 must not be in boss mode")
	assert(str(st.primary_path).ends_with("zona_aman.ogg"), "Stage 3 primary should be zona_aman.ogg")
	_assert_near(float(st.blend), 0.0, 0.001, "Stage 3 initial blend")

	sim.player_bahula.global_position = Vector2(1600.0, 1600.0)
	assert(not GameManager.is_position_in_safe_zone(Vector2(1600.0, 1600.0)), "Stage 3 pedepokan coord must be danger zone")
	GameManager.complete_switch_character(GameManager.ActiveCharacter.BAHULA)
	await tree.create_timer(1.45).timeout
	st = audio.get_active_bgm_state()
	assert(float(st.blend) >= 0.98, "Stage 3 should fade to forest BGM, got %.3f" % float(st.blend))
	print("AUDIO_STAGE3_OK")


func _run_stage4() -> void:
	GameManager.go_to_stage(4)
	await tree.scene_changed
	await _wait_frames(4)
	var sim: Node = tree.current_scene.get_node("Simulasi2D")
	sim.dialogue.finish_lines()
	sim.game_hud.close_active_submodal()
	await _wait_frames(2)
	var audio: Node = sim.get_node("Stage01Audio")
	var st: Dictionary = audio.get_active_bgm_state()
	assert(bool(st.is_boss_mode), "Stage 4 must be in boss mode")
	assert(bool(st.primary_playing) and bool(st.alt_playing), "Stage 4 both boss streams must play")
	assert(bool(st.primary_loop) and bool(st.alt_loop), "Stage 4 both boss streams must loop")
	assert(str(st.primary_path).ends_with("boss_fase12.ogg"), "Stage 4 primary should be boss_fase12.ogg")
	assert(str(st.alt_path).ends_with("boss_fase3.ogg"), "Stage 4 alt should be boss_fase3.ogg")
	assert(int(st.boss_phase) == 1, "Stage 4 starts in phase 1")
	_assert_near(float(st.blend), 0.0, 0.001, "Stage 4 phase 1 blend")
	assert(not bool(st.gong_triggered), "Stage 4 gong must not trigger in phase 1")
	_assert_near(float(st.primary_db), -1.5, 0.25, "Stage 4 phase 1-2 level")
	assert(float(st.alt_db) <= -79.0, "Stage 4 phase 3 muted in phase 1")

	await tree.create_timer(0.4).timeout
	st = audio.get_active_bgm_state()
	assert(bool(st.is_boss_mode) and float(st.blend) == 0.0, "Stage 4 must stay on boss BGM in sanctuary")

	sim.simulate_break_boss_phase()
	await tree.create_timer(0.2).timeout
	st = audio.get_active_bgm_state()
	assert(int(st.boss_phase) == 2, "Stage 4 should be in phase 2")
	_assert_near(float(st.target_blend), 0.0, 0.001, "Stage 4 phase 2 stays on F12")
	assert(not bool(st.gong_triggered), "Stage 4 gong must not trigger in phase 2")

	sim.simulate_break_boss_phase()
	await _wait_frames(2)
	st = audio.get_active_bgm_state()
	assert(int(st.boss_phase) == 3, "Stage 4 should be in phase 3")
	_assert_near(float(st.target_blend), 1.0, 0.001, "Stage 4 phase 3 targets full escalation")
	assert(bool(st.gong_triggered), "Stage 4 gong must trigger on phase 3")

	await tree.create_timer(1.7).timeout
	st = audio.get_active_bgm_state()
	assert(float(st.blend) >= 0.98, "Stage 4 phase 3 blend should finish, got %.3f" % float(st.blend))
	assert(float(st.primary_db) <= -79.0, "Stage 4 F12 muted in phase 3")
	_assert_near(float(st.alt_db), -1.5, 0.25, "Stage 4 phase 3 level")

	EventBus.lontar_toggled.emit(true)
	await _wait_frames(2)
	st = audio.get_active_bgm_state()
	_assert_near(float(st.alt_db), -5.5, 0.25, "Stage 4 phase 3 lontar duck on")
	EventBus.lontar_toggled.emit(false)
	await _wait_frames(2)
	st = audio.get_active_bgm_state()
	_assert_near(float(st.alt_db), -1.5, 0.25, "Stage 4 phase 3 lontar duck off")

	sim.simulate_break_boss_phase()
	await tree.create_timer(0.8).timeout
	st = audio.get_active_bgm_state()
	assert(not bool(st.primary_playing) and not bool(st.alt_playing), "Stage 4 boss tracks must stop after finish")
	var ending := GameManager.cutscene
	assert(ending != null and ending.video.is_playing() and ending.video.bus == &"Master")
	ending.next_button.pressed.emit()
	await _wait_frames(3)
	assert(not is_instance_valid(ending) and not tree.paused)
	print("AUDIO_STAGE4_OK")


func _run_menu() -> void:
	GameManager.go_to_main_menu()
	await tree.scene_changed
	while GameManager.returning_to_menu:
		await tree.process_frame
	await tree.create_timer(0.4).timeout
	var menu: Node = tree.current_scene
	assert(menu._music.playing, "MainMenu music must still play")
	assert(menu._music.stream is AudioStreamOggVorbis, "MainMenu music must remain OggVorbis")
	assert(bool(menu._music.stream.loop), "MainMenu music must keep looping")
	var expected_menu_len: float = preload("res://assets/audio/stage01/desa_girah.ogg").get_length()
	_assert_near(float(menu._music.stream.get_length()), expected_menu_len, 0.01, "MainMenu music remains desa_girah.ogg")
	print("AUDIO_MENU_OK")
	print("AUDIO_GATE_PASSED")
	menu._quit_game()


func run() -> void:
	await _run_stage1()
	await _run_stage2()
	await _run_stage3()
	await _run_stage4()
	await _run_menu()
