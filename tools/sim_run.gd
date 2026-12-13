extends SceneTree
## Runs the balance simulator from the command line and prints a summary against the targets in
## balance_data.md. Writes one CSV row per run.
##
##   godot --headless --path . -s res://tools/sim_run.gd -- --runs 200 --seed 1
##       [--out res://reports/sim.csv]
##   make sim RUNS=200

const DEFAULT_RUNS: int = 200
const DEFAULT_SEED: int = 1
const DEFAULT_OUT: String = "res://reports/sim.csv"


func _initialize() -> void:
	var args: Dictionary[String, String] = _parse_args(OS.get_cmdline_user_args())
	var runs: int = int(args.get("runs", str(DEFAULT_RUNS)))
	var first_seed: int = int(args.get("seed", str(DEFAULT_SEED)))
	var out_path: String = args.get("out", DEFAULT_OUT)

	var sim: RunSimulator = RunSimulator.new()
	var results: Array[RunSimulator.Result] = []
	for i: int in runs:
		results.append(sim.simulate(first_seed + i))
	_write_csv(out_path, results)
	_print_summary(results, runs)
	quit(0)


func _parse_args(raw: PackedStringArray) -> Dictionary[String, String]:
	var out: Dictionary[String, String] = {}
	var i: int = 0
	while i < raw.size() - 1:
		if raw[i].begins_with("--"):
			out[raw[i].trim_prefix("--")] = raw[i + 1]
			i += 2
		else:
			i += 1
	return out


func _write_csv(path: String, results: Array[RunSimulator.Result]) -> void:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		push_error("sim_run: cannot write %s" % path)
		return
	f.store_line(
		"seed,death_wave,waves_completed,survival_s,first_level_up_s,level,kills,coins,diamonds"
	)
	for r: RunSimulator.Result in results:
		f.store_line(
			(
				"%d,%d,%d,%.1f,%.1f,%d,%d,%d,%d"
				% [
					r.run_seed,
					r.death_wave,
					r.waves_completed,
					r.survival_s,
					r.first_level_up_s,
					r.level,
					r.kills,
					r.coins,
					r.diamonds
				]
			)
		)
	f.close()


func _print_summary(results: Array[RunSimulator.Result], runs: int) -> void:
	var waves: Array[float] = []
	var first_lu: Array[float] = []
	var coins: Array[float] = []
	var picks: Dictionary[StringName, int] = {}
	var total_picks: int = 0
	for r: RunSimulator.Result in results:
		waves.append(r.death_wave)
		if r.first_level_up_s >= 0.0:
			first_lu.append(r.first_level_up_s)
		coins.append(r.coins)
		for id: StringName in r.picks:
			picks[id] = picks.get(id, 0) + r.picks[id]
			total_picks += r.picks[id]
	print("=== Balance simulator: %d runs (rough 1-D model, see tools/run_simulator.gd) ===" % runs)
	print(
		(
			"Death wave       median %.1f  (p10 %.0f, p90 %.0f)   target 4-6"
			% [_pct(waves, 0.5), _pct(waves, 0.1), _pct(waves, 0.9)]
		)
	)
	print("First level-up   median %.1f s                  target 15-20 s" % _pct(first_lu, 0.5))
	print("Coins per run    median %.0f                     target ~60-120" % _pct(coins, 0.5))
	print("Upgrade pick rate (target: none < 5% or > 30%; bot always takes the first card):")
	var ids: Array[StringName] = picks.keys()
	ids.sort()
	for id: StringName in ids:
		print("  %-18s %5.1f%%" % [id, 100.0 * picks[id] / maxi(1, total_picks)])


func _pct(values: Array[float], p: float) -> float:
	if values.is_empty():
		return -1.0
	var sorted: Array[float] = values.duplicate()
	sorted.sort()
	return sorted[clampi(floori(p * (sorted.size() - 1)), 0, sorted.size() - 1)]
