# Autoloads are registered, and EventBus declares every signal in architecture.md.
extends GdUnitTestSuite

const AUTOLOADS: PackedStringArray = [
	"EventBus", "GameFlow", "Profile", "Economy", "Audio", "Debug"
]
const EXPECTED_SIGNALS: PackedStringArray = [
	"run_started",
	"wave_started",
	"wave_cleared",
	"biome_changed",
	"run_paused",
	"run_ended",
	"player_damaged",
	"player_healed",
	"player_died",
	"enemy_killed",
	"xp_gained",
	"level_up",
	"upgrade_chosen",
	"pickup_collected",
	"item_dropped",
	"currency_changed",
	"settlement_completed",
	"purchase_completed",
	"app_backgrounded",
	"app_resumed",
	"debug_skip_wave",
	"debug_add_currency",
]


func test_autoloads_are_in_the_tree() -> void:
	var root: Window = Engine.get_main_loop().root
	for autoload_name: String in AUTOLOADS:
		(
			assert_object(root.get_node_or_null(autoload_name))
			. override_failure_message("missing autoload %s" % autoload_name)
			. is_not_null()
		)


func test_event_bus_declares_all_signals() -> void:
	for signal_name: String in EXPECTED_SIGNALS:
		(
			assert_bool(EventBus.has_signal(signal_name))
			. override_failure_message("EventBus is missing %s" % signal_name)
			. is_true()
		)


func test_event_bus_has_no_state() -> void:
	var variables: Array[String] = []
	for prop: Dictionary in EventBus.get_script().get_script_property_list():
		var usage: int = prop["usage"]
		if usage & PROPERTY_USAGE_SCRIPT_VARIABLE:
			variables.append(prop["name"])
	assert_array(variables).is_empty()


func test_debug_is_enabled_in_debug_builds() -> void:
	assert_bool(Debug.is_enabled()).is_equal(OS.is_debug_build())


func test_profile_schema_version() -> void:
	assert_int(Profile.SCHEMA_VERSION).is_equal(1)
