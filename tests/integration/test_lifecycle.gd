# App lifecycle (roadmap 4.6): leaving the app pauses the run and saves the wallet; a run killed
# before settling is banked once on the next launch and the Hub says so once.
extends GdUnitTestSuite

const RUN_SCENE: PackedScene = preload("res://scenes/run/run.tscn")
const HUB_SCENE: PackedScene = preload("res://scenes/hub.tscn")


func before() -> void:
	GameFlow.switch_scenes = false


func after() -> void:
	GameFlow.switch_scenes = true
	AudioServer.set_bus_mute(0, false)


func test_background_pauses_run_and_snapshots() -> void:
	var run: Run = auto_free(RUN_SCENE.instantiate()) as Run
	add_child(run)
	run.set_physics_process(false)
	Profile.data.erase("pending_run")
	Economy.add_coins(4)
	GameFlow._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	assert_int(run.pause.view).is_equal(PauseModel.View.MENU)
	assert_bool(run.machine.is_simulation_frozen()).is_true()
	assert_int(int(Profile.data["pending_run"]["coins"])).is_equal(4)
	assert_bool(AudioServer.is_bus_mute(0)).is_true()
	GameFlow._notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	assert_int(run.pause.view).is_equal(PauseModel.View.MENU)
	assert_bool(AudioServer.is_bus_mute(0)).is_false()
	Profile.data.erase("pending_run")


func test_killed_run_is_banked_once_on_launch() -> void:
	var coins_before: int = int(Profile.data["wallet"]["coins"])
	var wallet: RunWallet = RunWallet.new("killed-run-1")
	wallet.add_coins(9)
	Profile.data["pending_run"] = wallet.to_snapshot()
	assert_bool(Economy.recover_on_launch().settled).is_true()
	assert_bool(Economy.recover_on_launch().settled).is_false()
	assert_int(int(Profile.data["wallet"]["coins"])).is_equal(coins_before + 9)


func test_already_settled_run_is_not_banked_again() -> void:
	var wallet: RunWallet = RunWallet.new("settled-run-1")
	wallet.add_coins(5)
	Economy.wallet = wallet
	Economy.settle_run()
	var coins: int = int(Profile.data["wallet"]["coins"])
	Profile.data["pending_run"] = wallet.to_snapshot()
	Economy.recover_on_launch()
	assert_int(int(Profile.data["wallet"]["coins"])).is_equal(coins)


func test_hub_shows_recovery_note_once() -> void:
	GameFlow.boot()  # boot once first: the hub's boot() must not reset the flag (test order safe)
	GameFlow.recovered_on_launch = true
	var hub: Node = auto_free(HUB_SCENE.instantiate())
	add_child(hub)
	assert_object(hub.find_child("RecoveredNote", true, false)).is_not_null()
	assert_bool(GameFlow.recovered_on_launch).is_false()
