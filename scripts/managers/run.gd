class_name Run
extends Node2D
## Run scene root (roadmap 3.2-3.4). Owns the run's state and nodes, and is the only place that
## connects UI (joystick) to gameplay (player), so gameplay never references UI (S7).
## Level-up cards and HUD join in 3.8-3.9.

const BALANCE: BalanceConfig = preload("res://resources/balance_config.tres")
const PICKUP_ART: PickupArt = preload("res://resources/pickups/pickup_art.tres")
const VFX_ART: VfxArt = preload("res://resources/vfx/vfx_art.tres")
## The ring art is drawn a little wider than the danger radius so its edge sits on it.
const WARN_RING_SCALE: float = 1.15
## The lantern sits this far ahead of the hero's centre.
const MUZZLE_OFFSET_PX: float = 24.0
## The hero's feet sit this far below his centre (level-up ring placement).
const HERO_FEET_PX: float = 34.0
const CONTROLS: ControlsConfig = preload("res://resources/controls_config.tres")
const WAVES: WaveTable = preload("res://resources/waves/wave_table.tres")
const PAUSE_SCENE: PackedScene = preload("res://scenes/pause_overlay.tscn")
const FEEL: FeelConfig = preload("res://resources/feel_config.tres")
const REWARDS: RewardTable = preload("res://resources/rewards/reward_table.tres")

var machine: RunStateMachine
var stats: StatAggregator
var health: PlayerHealth
var progress: LevelProgress
var drops: DropRoller
var biomes: BiomeSchedule
var banner: WaveBannerModel
var toasts: ToastQueue
var catalog: GameCatalog
var upgrades: RunUpgrades
var level_up: LevelUpModel
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var arena: Arena
var biome_view: BiomeManager
var player: PlayerController
var spawner: EnemySpawner
var weapon: WeaponSystem
var pickups: PickupSystem
var joystick: TouchJoystick
var hud: HudModel = HudModel.new()
## Test hook (3.10): when set, replaces the joystick as the move input. func() -> Vector2.
var input_source: Callable
var pause: PauseModel
var pause_view: PauseOverlay
var tutorial: TutorialModel
var hit_stop: HitStop = HitStop.new()
var shake: ScreenShake
var hero_squash: Squash
var damage_numbers: DamageNumbers
var haptics: Haptics
var camera: Camera2D
## Reduced motion (7.4): no shake, hit-stop or squash, and a softer hit flash.
var reduced_motion: bool = false
var tutorial_view: TutorialOverlay
## Combat effects (A-030): ground warning rings under enemies, bursts above them, screen wipe.
var vfx_ground: VfxPlayer
var vfx: VfxPlayer
var vfx_screen: VfxPlayer

var _stress: PerfStress
var _was_moving: bool = false
var _exit_left_s: float = -1.0
var _final_summary: RunSummary
var _final_result: Settlement.Result


func _ready() -> void:
	catalog = GameCatalog.load_default()
	stats = HubStats.build(
		catalog.hero, catalog.weapon, Profile.data, catalog.permanent, catalog.equipment
	)
	health = PlayerHealth.new(
		int(stats.get_stat(Stats.MAX_HP)), int(stats.get_stat(Stats.DEF)), catalog.hero.iframes_s
	)
	health.died.connect(_on_player_died)
	var settings: Dictionary = Profile.data.get("settings", {})
	reduced_motion = bool(settings.get("reduced_motion", false))
	shake = ScreenShake.new(FEEL, bool(settings.get("screen_shake", true)) and not reduced_motion)
	hero_squash = Squash.new(FEEL)
	damage_numbers = DamageNumbers.new(FEEL, bool(settings.get("damage_numbers", true)))
	haptics = Haptics.new(FEEL, bool(settings.get("vibration", true)))
	health.damaged.connect(_on_hero_hit.unbind(3))
	health.damaged.connect(EventBus.player_damaged.emit)
	health.healed.connect(EventBus.player_healed.emit)
	machine = RunStateMachine.new(BALANCE)
	rng.seed = Debug.forced_seed if Debug.forced_seed >= 0 else randi()
	progress = LevelProgress.new(BALANCE)
	var items: Array[EquipmentData] = []
	items.assign(catalog.equipment.values())
	drops = DropRoller.new(REWARDS, items, rng)
	biomes = BiomeSchedule.new(BALANCE.biome_order, BALANCE.waves_per_biome)
	upgrades = RunUpgrades.new(stats)
	level_up = LevelUpModel.new(progress, upgrades, catalog.upgrades, rng, machine)
	level_up.offer_size = BALANCE.level_up_offer_size
	hud.low_hp_ratio = BALANCE.low_hp_warning_ratio
	level_up.picked.connect(_on_upgrade_picked)
	level_up.opened.connect(_on_level_up_opened)
	tutorial = TutorialModel.new(BALANCE, bool(Profile.data.get("tutorial_done", true)))
	tutorial.finished.connect(_on_tutorial_finished)
	toasts = ToastQueue.new(BALANCE.toast_max_queued, BALANCE.toast_fade_s)
	EventBus.item_dropped.connect(_on_item_dropped)
	banner = WaveBannerModel.new(BALANCE.wave_banner_s, BALANCE.wave_banner_fade_s)
	machine.wave_completed.connect(_on_wave_completed)
	EventBus.debug_skip_wave.connect(machine.skip_wave)
	EventBus.debug_level_up.connect(_debug_level_up)
	EventBus.debug_stress.connect(_debug_stress)

	arena = Arena.new()
	arena.setup(BALANCE.arena_size, BALANCE.border_outside_px)
	add_child(arena)
	biome_view = BiomeManager.new()
	biome_view.setup(BALANCE, biomes, arena)
	add_child(biome_view)

	vfx_ground = VfxPlayer.new()
	vfx_ground.setup(VFX_ART)
	add_child(vfx_ground)

	pickups = PickupSystem.new()
	pickups.setup(BALANCE, PICKUP_ART)
	pickups.z_index = 1  # above enemies, below the hero (art bible §5 "Approved pickup set")
	pickups.collected.connect(_on_pickup_collected)
	pickups.item_collected.connect(Economy.add_item)
	add_child(pickups)

	spawner = EnemySpawner.new()
	spawner.setup(WAVES, BALANCE, rng, catalog.enemies)
	add_child(spawner)
	spawner.killed.connect(_on_enemy_killed)
	spawner.hit.connect(damage_numbers.add)
	spawner.slammed.connect(_on_boss_slam)
	spawner.hit_squash = 0.0 if reduced_motion else FEEL.squash_amount
	spawner.flash_strength = FEEL.reduced_flash_strength if reduced_motion else 1.0
	spawner.draw_warning_rings = false
	vfx = VfxPlayer.new()
	vfx.setup(VFX_ART)
	vfx.z_index = 1  # above enemies, below the hero, like pickups
	add_child(vfx)
	var numbers_view: DamageNumberView = DamageNumberView.new()
	numbers_view.setup(damage_numbers, FEEL)
	add_child(numbers_view)
	machine.wave_started.connect(_on_wave_started)

	weapon = WeaponSystem.new()
	weapon.setup(catalog.weapon, VFX_ART)
	weapon.z_index = 1
	add_child(weapon)
	weapon.shot.connect(_on_shot)
	weapon.bolt_hit.connect(_on_bolt_hit)

	player = PlayerController.new()
	player.name = "Player"
	player.z_index = 2
	player.setup(catalog.hero)
	player.position = BALANCE.arena_size / 2.0
	add_child(player)
	weapon.fired.connect(player.play.bind(HeroAnim.ATTACK))
	camera = Camera2D.new()
	# Physics interpolation is on, so the camera follows in physics frames.
	camera.process_callback = Camera2D.CAMERA2D_PROCESS_PHYSICS
	# The camera may show the biome border band outside the playable rect (art plan 8a).
	var view: Rect2 = arena.world_rect()
	camera.limit_left = int(view.position.x)
	camera.limit_top = int(view.position.y)
	camera.limit_right = int(view.end.x)
	camera.limit_bottom = int(view.end.y)
	player.add_child(camera)

	var ui: CanvasLayer = CanvasLayer.new()
	add_child(ui)
	joystick = TouchJoystick.new()
	joystick.setup(CONTROLS, Profile.data.get("settings", {}))
	ui.add_child(joystick)
	vfx_screen = VfxPlayer.new()
	vfx_screen.setup(VFX_ART)
	ui.add_child(vfx_screen)
	var banner_view: WaveBanner = WaveBanner.new()
	banner_view.setup(banner)
	ui.add_child(banner_view)
	var toast_view: ToastView = ToastView.new()
	toast_view.setup(toasts)
	ui.add_child(toast_view)
	var hud_view: Hud = Hud.new()
	hud_view.setup(hud, str(settings.get("joystick_side", "center")) == "left")
	hud_view.pause_pressed.connect(open_pause)
	ui.add_child(hud_view)
	var cards: LevelUpOverlay = LevelUpOverlay.new()
	cards.setup(level_up)
	ui.add_child(cards)
	tutorial_view = TutorialOverlay.new()
	tutorial_view.setup(tutorial, nearest_gem_on_screen, level_up.is_open)
	ui.add_child(tutorial_view)
	pause = PauseModel.new(machine, Economy.settle_run)
	pause.run_exit_confirmed.connect(_on_run_exit_confirmed)
	pause_view = PAUSE_SCENE.instantiate() as PauseOverlay
	pause_view.setup(pause)
	ui.add_child(pause_view)
	GameFlow.back_requested_in_run.connect(open_pause)
	# Leaving the app pauses the run; coming back stays paused until Resume (4.6).
	EventBus.app_backgrounded.connect(open_pause)

	var run_id: String = "run-%d" % rng.seed
	Economy.start_run(run_id)
	EventBus.run_started.emit(run_id, rng.seed)
	machine.start()


func _physics_process(delta: float) -> void:
	if _exit_left_s >= 0.0:
		_exit_left_s -= delta
		if _exit_left_s < 0.0:
			GameFlow.show_results(_final_summary, _final_result)
		return
	camera.offset = shake.tick(delta)
	if hit_stop.tick(delta):
		return
	machine.hold_wave = spawner.boss_active()
	machine.tick(delta)
	_fill_hud()
	var frozen: bool = machine.is_simulation_frozen()
	var input: Vector2 = move_input()
	player.move(input, stats.get_stat(Stats.MOVE_SPEED), delta, arena.rect, frozen)
	biome_view.update_hero_occlusion(player.global_position, player.body_radius)
	spawner.set_frozen(frozen)
	if frozen:
		return
	tutorial.tick_move(delta, input != Vector2.ZERO)
	var moving: bool = input != Vector2.ZERO
	if moving != _was_moving and not reduced_motion:
		hero_squash.kick()
		_was_moving = moving
	hero_squash.tick(delta)
	player.squash = hero_squash.scale()
	damage_numbers.tick(delta)
	spawner.spawn_time_scale = tutorial.spawn_time_scale()
	banner.tick(delta)
	biome_view.tick(delta)
	toasts.tick(delta)
	spawner.step(
		delta,
		machine.wave,
		machine.can_spawn(),
		player.global_position,
		get_viewport_rect().size / 2.0,
		arena.rect
	)
	weapon.step(delta, player.global_position, spawner.live_positions(), stats)
	_step_vfx(delta)
	pickups.step(
		delta,
		player.global_position,
		stats.get_stat(Stats.PICKUP_RADIUS),
		player.body_radius,
		health.hp < health.max_hp
	)
	health.tick(delta, stats.get_stat(Stats.HP_REGEN))
	var contact: float = player.contact_damage()
	if contact > 0.0 and not Debug.god_mode:
		health.take_hit(contact)
	player.hurt = not health.can_be_hit() and not health.dead
	if _stress != null and Debug.stress_left_s >= 0.0:
		_stress.fill(spawner, pickups, machine.wave, player.global_position)
	Debug.enemy_count = spawner.live.size()
	Debug.projectile_count = weapon.live.size()
	Debug.pickup_count = pickups.count()
	Debug.player_hp = health.hp
	Debug.player_max_hp = health.max_hp
	Debug.run_line = (
		"Wave %d  %ds left\nLv %d  XP %d/%d  Coins %d"
		% [
			machine.wave,
			ceili(machine.wave_time_left_s()),
			progress.level,
			progress.xp,
			progress.xp_required(),
			Economy.wallet.coins,
		]
	)


## Joystick output; in debug builds the arrow keys also work (emulator and desktop testing).
func move_input() -> Vector2:
	if input_source.is_valid():
		return input_source.call()
	if joystick.logic.active or not OS.is_debug_build():
		return joystick.logic.output
	return Input.get_vector(&"ui_left", &"ui_right", &"ui_up", &"ui_down")


func _exit_tree() -> void:
	EventBus.debug_skip_wave.disconnect(machine.skip_wave)
	EventBus.debug_level_up.disconnect(_debug_level_up)
	EventBus.debug_stress.disconnect(_debug_stress)
	Debug.stress_left_s = -1.0
	GameFlow.back_requested_in_run.disconnect(open_pause)
	EventBus.app_backgrounded.disconnect(open_pause)
	EventBus.item_dropped.disconnect(_on_item_dropped)
	# The debug overlay outlives the run; clear what only a run can show.
	Debug.enemy_count = 0
	Debug.player_hp = 0
	Debug.player_max_hp = 0
	Debug.run_line = ""


func _fill_hud() -> void:
	hud.hp = health.hp
	hud.max_hp = health.max_hp
	hud.wave = machine.wave
	hud.time_left_s = machine.wave_time_left_s()
	hud.level = progress.level
	hud.xp = progress.xp
	hud.xp_required = progress.xp_required()
	hud.coins = Economy.wallet.coins
	hud.diamonds = Economy.wallet.diamonds
	var boss: EnemyController = spawner.boss
	hud.boss_ratio = boss.hp / maxf(1.0, boss.stats.hp) if boss != null else -1.0
	hud.boss_name_key = catalog.enemies[boss.stats.id].name_key if boss != null else ""


## Final or current numbers of this run (pause menu now, Results in 4.5).
func build_summary() -> RunSummary:
	var s: RunSummary = RunSummary.new()
	s.run_id = Economy.wallet.run_id
	s.run_seed = rng.seed
	s.wave_reached = machine.wave
	s.waves_completed = machine.waves_completed
	s.survival_s = int(machine.survival_time_s)
	s.kills = spawner.kills
	s.coins = Economy.wallet.coins
	s.diamonds = Economy.wallet.diamonds
	for item: Dictionary in Economy.wallet.items:
		s.item_ids.append(StringName(str(item.get("id", ""))))
	s.upgrade_ids = upgrades.chosen_ids()
	s.compute_score(BALANCE)
	return s


func open_pause() -> void:
	if machine.state == RunStateMachine.State.PLAYER_DEAD:
		return
	if pause.view == PauseModel.View.CLOSED:
		pause_view.show_pause(build_summary())


func _on_run_exit_confirmed(choice: PauseModel.View) -> void:
	if choice == PauseModel.View.CONFIRM_RESTART:
		GameFlow.start_run()
	else:
		GameFlow.return_to_hub()


func _on_wave_started(wave: int) -> void:
	spawner.on_wave_started(wave)
	banner.on_wave_started(wave)
	biome_view.on_wave_started(wave, rng.seed, player.global_position)
	if wave > 1 and biomes.is_biome_change(wave) and not reduced_motion:
		var view: Vector2 = get_viewport_rect().size
		var art: Vector2 = VFX_ART.size_of(&"biome_wipe")
		vfx_screen.play(&"biome_wipe", view / 2.0, maxf(view.x / art.x, view.y / art.y) * 1.1)
	EventBus.wave_started.emit(wave, biomes.biome_for_wave(wave).id, biomes.variant_for_wave(wave))


func _on_wave_completed(wave: int) -> void:
	var reward: DropRoller.Drop = drops.roll_wave(wave)
	Economy.add_coins(reward.coins)
	Economy.add_diamonds(reward.diamonds)
	if reward.item_id != &"":
		Economy.add_item(reward.item_id, reward.item_rarity)
	banner.on_wave_cleared(wave)
	var text: String = tr("UI_TOAST_WAVE_COINS") % reward.coins
	if reward.diamonds > 0:
		text = tr("UI_TOAST_WAVE_DIAMONDS") % [reward.coins, reward.diamonds]
	toasts.push("wave:%d" % wave, text, BALANCE.toast_s)
	(
		EventBus
		. wave_cleared
		. emit(
			wave,
			{
				"coins": reward.coins,
				"diamonds": reward.diamonds,
				"item_id": reward.item_id,
				"item_rarity": reward.item_rarity,
			}
		)
	)
	Economy.snapshot_pending()


## Rare and epic items get their own toast (common ones are only counted).
func _on_item_dropped(item_id: StringName, rarity: int) -> void:
	if rarity < 1 or not catalog.equipment.has(item_id):
		return
	var text: String = (
		tr("UI_TOAST_RARE_DROP")
		% [
			tr("UI_RARITY_ICON_%d" % rarity),
			tr("UI_RARITY_%d" % rarity),
			tr(catalog.equipment[item_id].name_key),
		]
	)
	var key: String = "item:%d:%s" % [Economy.wallet.items.size(), item_id]
	toasts.push(key, text, BALANCE.rare_toast_s, true)


func _on_enemy_killed(enemy: EnemyStats, at: Vector2) -> void:
	if (enemy.is_elite or enemy.boss != null) and not reduced_motion:
		hit_stop.request(FEEL.hitstop_s)
		shake.add(FEEL.shake_elite_kill)
	var drop: DropRoller.Drop = drops.roll_enemy(enemy)
	pickups.drop(PickupSystem.XP, drop.xp, at)
	pickups.drop(PickupSystem.COIN, drop.coins, at)
	# Diamonds have no pickup in the MVP; they go straight to the run wallet.
	Economy.add_diamonds(drop.diamonds)
	if drop.item_id != &"":
		pickups.drop_item(drop.item_id, drop.item_rarity, at)
		if drop.item_rarity >= 1:
			vfx.play(&"rare_sparkle", at)
	vfx.play(&"death_dust", at, 2.0 if enemy.boss != null else 1.0)
	var hp_ratio: float = float(health.hp) / float(maxi(health.max_hp, 1))
	if drops.roll_heal(enemy, BALANCE, hp_ratio, pickups.heal_count()):
		pickups.drop(PickupSystem.HEAL, BALANCE.heal_amount, at)


## The Boss's chain lands (D-079): hits the hero if the ring reaches the body.
func _on_boss_slam(at: Vector2, radius_px: float, damage: float) -> void:
	if not reduced_motion:
		shake.add(FEEL.shake_elite_kill)
	if Debug.god_mode or at.distance_to(player.global_position) > radius_px + player.body_radius:
		return
	health.take_hit(damage)


## Debug cheat: fills the current level as if XP were collected.
## Debug stress capture (roadmap 7.2): god mode on, pools kept full for Debug.STRESS_S.
func _debug_stress() -> void:
	Debug.god_mode = true
	var ids: Array[StringName] = []
	ids.assign(catalog.enemies.keys())
	_stress = PerfStress.new(rng, ids)
	Debug.begin_stress()


func _debug_level_up() -> void:
	if machine.is_simulation_frozen():
		return
	progress.add_xp(progress.xp_required())
	level_up.check()


func _on_upgrade_picked(_upgrade: UpgradeData, heal: float) -> void:
	# Health-related stats can change with any pick (Vitality, Armor); sync, then heal.
	health.set_max_hp(int(stats.get_stat(Stats.MAX_HP)))
	health.set_def(int(stats.get_stat(Stats.DEF)))
	if heal > 0.0:
		health.heal(heal)
	tutorial.on_upgrade_picked()
	var lift: float = VFX_ART.size_of(&"level_up").y * 0.5 - HERO_FEET_PX
	vfx.play(&"level_up", Vector2(0.0, -lift), 1.0, 0.0, true)


func _on_pickup_collected(kind: StringName, amount: int) -> void:
	if kind == PickupSystem.XP:
		var xp: int = PickupRules.scaled(amount, stats.get_stat(Stats.XP_GAIN))
		progress.add_xp(xp)
		EventBus.xp_gained.emit(xp, progress.xp, progress.xp_required())
		tutorial.on_xp_collected()
		level_up.check()
	elif kind == PickupSystem.HEAL:
		health.heal(amount)
		vfx.play(&"heal", Vector2.ZERO, 1.0, 0.0, true)
	else:
		var coins: int = PickupRules.scaled(amount, stats.get_stat(Stats.COIN_GAIN))
		Economy.add_coins(coins)
	EventBus.pickup_collected.emit(kind, amount)


func _on_player_died() -> void:
	player.play(HeroAnim.DEATH)
	machine.player_died()
	EventBus.player_died.emit()
	# Bank at once (D-026), so an app kill during the delay or on Results loses nothing.
	_final_summary = build_summary()
	_final_result = Economy.settle_run(_final_summary)
	EventBus.run_ended.emit(_final_summary)
	_exit_left_s = BALANCE.death_exit_delay_s


func _unhandled_input(event: InputEvent) -> void:
	# Esc opens the pause menu, like Android Back (desktop and emulator testing).
	if event.is_action_pressed(&"ui_cancel"):
		open_pause()


## Screen position of the XP gem nearest the hero, or Vector2.INF if there is none (6.5 hint).
func nearest_gem_on_screen() -> Vector2:
	var best: float = INF
	var at: Vector2 = Vector2.INF
	var hero: Vector2 = player.global_position
	for i: int in pickups.positions.size():
		if pickups.kinds[i] != PickupSystem.XP:
			continue
		var d: float = hero.distance_squared_to(pickups.positions[i])
		if d < best:
			best = d
			at = pickups.positions[i]
	if not at.is_finite():
		return at
	return get_viewport().get_canvas_transform() * at


func _on_tutorial_finished() -> void:
	Profile.data["tutorial_done"] = true
	Profile.save()


func _on_hero_hit() -> void:
	player.play(HeroAnim.HIT)
	shake.add(FEEL.shake_hero_hit)
	haptics.buzz()


func _on_level_up_opened(_offer: Array[UpgradeData]) -> void:
	haptics.buzz()


## Advances the effects and shows the current warning rings (presentation only).
func _step_vfx(delta: float) -> void:
	for w: Dictionary in spawner.warnings():
		var clip: StringName = &"boss_warn" if w["boss"] else &"elite_warn"
		vfx_ground.hold(clip, w["at"], w["ratio"], float(w["radius"]) * 2.0 * WARN_RING_SCALE)
	vfx_ground.step(delta, player.global_position)
	vfx.step(delta, player.global_position)
	vfx_screen.step(delta, Vector2.ZERO)


func _on_shot(at: Vector2, angle: float) -> void:
	var muzzle: Vector2 = at + Vector2.from_angle(angle) * MUZZLE_OFFSET_PX
	vfx.play(&"bolt_muzzle", muzzle, 1.0, angle)


func _on_bolt_hit(at: Vector2, angle: float, spent: bool) -> void:
	vfx.play(&"hit_spark", at)
	if spent:
		vfx.play(&"bolt_impact", at, 1.0, angle)
