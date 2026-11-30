extends SceneTree

const TEST_TIMEOUT_SECONDS := 30.0

func _initialize() -> void:
	call_deferred("_run")
	call_deferred("_watchdog")

func _watchdog() -> void:
	await create_timer(TEST_TIMEOUT_SECONDS).timeout
	push_error("Main scene smoke test exceeded %d seconds." % TEST_TIMEOUT_SECONDS)
	quit(1)

func _run() -> void:
	var packed := load("res://main.tscn") as PackedScene
	if packed == null:
		push_error("Main scene failed to load.")
		quit(1)
		return

	var game := packed.instantiate()
	if game == null:
		push_error("Main scene failed to instantiate.")
		quit(1)
		return

	root.add_child(game)
	for _frame in range(3):
		await process_frame

	if not is_instance_valid(game) or game.get_parent() != root:
		push_error("Main scene did not remain active after startup.")
		quit(1)
		return

	print("PASS: main scene loads, instantiates and remains active for 3 frames.")
	game.queue_free()
	await process_frame
	quit(0)
