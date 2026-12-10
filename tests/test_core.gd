extends Node
## Headless smoke tests. godot --headless --path . -s tests/test_core.gd

func _ready() -> void:
	var failed := 0
	failed += _test_economy()
	failed += _test_missions()
	failed += _test_save_roundtrip()
	failed += _test_game_state()
	if failed == 0:
		print("ALL TESTS PASSED")
		quit(0)
	else:
		print("FAILED: %d test groups" % failed)
		quit(1)

func _test_economy() -> int:
	print("--- Economy ---")
	GameState.reset_to_new_game()
	var start_money := GameState.money
	if not Economy.buy_fuel(5.0):
		print("FAIL: buy_fuel")
		return 1
	if GameState.money >= start_money:
		print("FAIL: money not reduced")
		return 1
	var reward := Economy.calculate_delivery_reward(30.0, 0.5, 0.0)
	if reward <= 0.0:
		print("FAIL: reward")
		return 1
	print("OK Economy")
	return 0

func _test_missions() -> int:
	print("--- Missions ---")
	GameState.reset_to_new_game()
	var available := MissionManager.get_available_missions()
	if available.size() < 5:
		print("FAIL: expected >=5 missions, got %d" % available.size())
		return 1
	var mid: String = available[0].id
	if not MissionManager.accept_mission(mid):
		print("FAIL: accept")
		return 1
	if MissionManager.get_active_mission().is_empty():
		print("FAIL: active empty")
		return 1
	var dest: Vector3 = MissionManager.get_destination_position()
	GameState.player_position = dest
	var reward := MissionManager.complete_active_mission()
	if reward <= 0.0:
		print("FAIL: complete reward")
		return 1
	if not GameState.has_completed(mid):
		print("FAIL: not marked complete")
		return 1
	print("OK Missions")
	return 0

func _test_save_roundtrip() -> int:
	print("--- Save ---")
	GameState.reset_to_new_game()
	GameState.money = 250.0
	GameState.fuel = 33.0
	GameState.condition = 77.0
	GameState.current_mission_id = "m01_depot_to_cafe"
	if not SaveManager.save_game():
		print("FAIL: save")
		return 1
	GameState.reset_to_new_game()
	if not SaveManager.load_game():
		print("FAIL: load")
		return 1
	if absf(GameState.money - 250.0) > 0.01 or absf(GameState.fuel - 33.0) > 0.01:
		print("FAIL: values mismatch")
		return 1
	print("OK Save")
	return 0

func _test_game_state() -> int:
	print("--- GameState ---")
	GameState.reset_to_new_game()
	GameState.add_money(50)
	if GameState.money < 150.0:
		print("FAIL: add_money")
		return 1
	if not GameState.spend_money(20.0):
		print("FAIL: spend")
		return 1
	GameState.consume_fuel(10.0)
	if GameState.fuel > GameState.STARTING_FUEL - 9.0:
		print("FAIL: fuel")
		return 1
	print("OK GameState")
	return 0
