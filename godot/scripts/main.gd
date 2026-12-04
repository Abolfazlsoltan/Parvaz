extends Node2D
# Parvaz 1.8 — portrait air-combat campaign.
# Weapon ranks, gold salvage, escort drones and heavier impacts, in the style of a store shooter.

const BG := Color("#080B18")
const GRID := Color("#141A32")
const CYAN := Color("#41E8FF")
const PINK := Color("#FF477E")
const GOLD := Color("#FFD166")
const PURPLE := Color("#B36BFF")
const GREEN := Color("#65F59A")
const SAVE_PATH := "user://neon_v3_save.json"
const CAMPAIGN_STAGE_COUNT := 12
const STAGE_TILE_COUNT := 12
const SOUND_BANK_SCRIPT = preload("res://scripts/sound_bank.gd")
const MISSIONS := [
 {"enemies":["scout"],"boss":false,"theme":0},
 {"enemies":["scout","interceptor"],"boss":false,"theme":1},
 {"enemies":["kamikaze","interceptor"],"boss":true,"theme":2},
 {"enemies":["splitter","swarmer"],"boss":true,"theme":3},
 {"enemies":["shielder","gunship"],"boss":true,"theme":0},
 {"enemies":["sniper","interceptor"],"boss":true,"theme":1},
 {"enemies":["swarmer","gunship"],"boss":true,"theme":2},
 {"enemies":["sniper","gunship"],"boss":true,"theme":3},
 {"enemies":["interceptor","swarmer"],"boss":true,"theme":0},
 {"enemies":["scout","sniper","gunship"],"boss":true,"theme":1},
 {"enemies":["swarmer","sniper","gunship"],"boss":true,"theme":2},
 {"enemies":["swarmer","interceptor","gunship"],"boss":true,"theme":3}
]
const MISSION_NAMES := [
 ["برخاست","FIRST LIFT"],
 ["کمین ابرها","CLOUD AMBUSH"],
 ["گذر تنگه","CANYON RUN"],
 ["طوفان شب","NIGHT SQUALL"],
 ["خط آتش","FIRE LINE"],
 ["شکارچی طلایی","GOLD HUNTER"],
 ["سپر شکسته","BROKEN SHIELD"],
 ["فرماندهٔ آسمان","SKY COMMAND"],
 ["ابر سرخ","RED OVERCAST"],
 ["تیغ سپیده","DAWN BLADE"],
 ["قلب طوفان","STORM HEART"],
 ["آخرین پرواز","FINAL FLIGHT"]
]

const SHIPS := [
 {"id":"viper","name":"VIPER MK-I","role":"Balanced Twin-Cannon","stage":1,"cost":0,"primary":Color8(100,240,255),"secondary":Color8(35,95,145),"bullet":Color8(140,250,255),"size":25,"hp":4,"rate":0.11,"speed":1020.0,"damage":1.0,"dash":0.95,"pattern":"twin","ability":"Fast Twin Plasma"},
 {"id":"interceptor","name":"SOLAR FALCON","role":"3-Way Spread & Quick Dash","stage":2,"cost":1500,"primary":Color8(255,215,70),"secondary":Color8(135,85,20),"bullet":Color8(255,235,110),"size":26,"hp":4,"rate":0.13,"speed":1060.0,"damage":0.95,"dash":0.65,"pattern":"spread3","ability":"35% Faster Dash Cooldown"},
 {"id":"valkyrie","name":"VALKYRIE X","role":"Homing Missiles + Laser","stage":4,"cost":4000,"primary":Color8(110,255,145),"secondary":Color8(25,115,65),"bullet":Color8(130,255,165),"size":28,"hp":5,"rate":0.14,"speed":980.0,"damage":1.15,"dash":0.90,"pattern":"homing","ability":"Auto-Homing Wing Missiles"},
 {"id":"phantom","name":"VOID PHANTOM","role":"Piercing Rail-Beams","stage":6,"cost":8000,"primary":Color8(140,180,255),"secondary":Color8(40,70,140),"bullet":Color8(180,210,255),"size":27,"hp":4,"rate":0.17,"speed":1280.0,"damage":1.85,"dash":0.75,"pattern":"pierce","ability":"Shots Pierce Through Enemies"},
 {"id":"titan","name":"AEGIS TITAN","role":"5-Cannon Heavy Cruiser","stage":8,"cost":14000,"primary":Color8(255,95,135),"secondary":Color8(135,28,55),"bullet":Color8(255,135,165),"size":31,"hp":6,"rate":0.16,"speed":960.0,"damage":1.35,"dash":1.05,"pattern":"heavy5","ability":"Heavy Armor + 5-Gun Barrage"},
 {"id":"raptor","name":"RAPTOR X","role":"Rapid Smart-Volley Fighter","stage":3,"cost":2600,"primary":Color8(255,150,75),"secondary":Color8(120,55,24),"bullet":Color8(255,185,110),"size":25,"hp":4,"rate":0.10,"speed":1180.0,"damage":1.08,"dash":0.72,"pattern":"volley","ability":"Three-Lane Burst Fire"},
 {"id":"nova","name":"NOVA WARDEN","role":"Armored Pulse Interceptor","stage":5,"cost":5600,"primary":Color8(220,125,255),"secondary":Color8(85,38,125),"bullet":Color8(235,170,255),"size":29,"hp":6,"rate":0.18,"speed":960.0,"damage":1.55,"dash":0.98,"pattern":"pierce","ability":"High-Damage Piercing Pulse"},
 {"id":"oracle","name":"ORACLE-7","role":"Autonomous Seeker Fighter","stage":7,"cost":10200,"primary":Color8(100,255,220),"secondary":Color8(20,105,100),"bullet":Color8(125,255,230),"size":27,"hp":5,"rate":0.13,"speed":1100.0,"damage":1.2,"dash":0.82,"pattern":"smart","ability":"Dual Homing Smart Missiles"}
]
const UPGRADE_BRANCHES := {
 "damage":{"fa":"آسیب","en":"DAMAGE","base_cost":400,"per_level":0.08,"max_level":5,"color":Color8(255,100,100)},
 "fire_rate":{"fa":"سرعت شلیک","en":"FIRE RATE","base_cost":500,"per_level":0.06,"max_level":5,"color":Color8(255,200,80)},
 "hp":{"fa":"جان","en":"MAX HP","base_cost":700,"per_level":1.0,"max_level":5,"color":Color8(100,255,150)},
 "move_speed":{"fa":"سرعت حرکت","en":"MOVE SPEED","base_cost":350,"per_level":0.05,"max_level":5,"color":Color8(100,200,255)},
 "magnet":{"fa":"مگنت","en":"MAGNET RANGE","base_cost":300,"per_level":0.15,"max_level":5,"color":Color8(200,150,255)},
 "credit_bonus":{"fa":"پاداش اعتبار","en":"CREDIT BONUS","base_cost":800,"per_level":0.10,"max_level":5,"color":Color8(255,215,80)}
}
const DIFFICULTIES := {"easy":{"hp":0.7,"speed":0.8,"reward":0.8,"label":"CADET"},"normal":{"hp":1.0,"speed":1.0,"reward":1.0,"label":"PILOT"},"hard":{"hp":1.4,"speed":1.2,"reward":1.3,"label":"ACE"},"nightmare":{"hp":2.0,"speed":1.4,"reward":1.8,"label":"NIGHTMARE"}}
const ENEMY_TYPES := {"scout":{"hp":2,"speed":135.0,"r":18.0,"color":Color8(255,65,110),"score":25},"interceptor":{"hp":2,"speed":210.0,"r":16.0,"color":Color8(255,215,60),"score":40},"gunship":{"hp":9,"speed":85.0,"r":29.0,"color":Color8(120,160,255),"score":110},"swarmer":{"hp":1,"speed":180.0,"r":14.0,"color":Color8(180,80,255),"score":20},"sniper":{"hp":3,"speed":60.0,"r":20.0,"color":Color8(80,200,130),"score":60},"kamikaze":{"hp":2,"speed":260.0,"r":16.0,"color":Color8(255,140,40),"score":45},"shielder":{"hp":5,"speed":90.0,"r":22.0,"color":Color8(80,220,255),"score":85},"splitter":{"hp":4,"speed":110.0,"r":24.0,"color":Color8(255,150,220),"score":70},"boss":{"hp":85,"speed":75.0,"r":60.0,"color":Color8(255,85,120),"score":800}}
const FORMATIONS := {
 "v_shape":{"offsets":[Vector2(0,0),Vector2(-50,40),Vector2(50,40),Vector2(-100,80),Vector2(100,80),Vector2(-150,120),Vector2(150,120)]},
 "line_h":{"offsets":[Vector2(0,0),Vector2(-70,0),Vector2(70,0),Vector2(-140,0),Vector2(140,0),Vector2(-210,0),Vector2(210,0),Vector2(-280,0),Vector2(280,0)]},
 "arc":{"offsets":[Vector2(0,0),Vector2(-60,25),Vector2(60,25),Vector2(-120,60),Vector2(120,60),Vector2(-175,105),Vector2(175,105)]},
 "pincer":{"offsets":[Vector2(0,0),Vector2(55,-15),Vector2(55,55),Vector2(110,30),Vector2(110,100)]},
 "column":{"offsets":[Vector2(0,0),Vector2(0,55),Vector2(0,110),Vector2(0,165),Vector2(-55,55),Vector2(55,55)]},
 "diamond":{"offsets":[Vector2(0,0),Vector2(0,-55),Vector2(0,55),Vector2(-60,0),Vector2(60,0),Vector2(-60,-55),Vector2(60,-55)]}
}
const ACHIEVEMENTS := [
 {"id":"first_blood","name":"First Blood","desc":"Destroy your first enemy"},
 {"id":"stage_5","name":"Veteran Pilot","desc":"Reach Stage 5"},
 {"id":"stage_10","name":"Elite Ace","desc":"Reach Stage 10"},
 {"id":"combo_10","name":"Combo Master","desc":"Achieve 10x combo"},
 {"id":"score_10k","name":"High Scorer","desc":"Score 10,000 points"},
 {"id":"score_50k","name":"Legend","desc":"Score 50,000 points"},
 {"id":"boss_slayer","name":"Boss Slayer","desc":"Defeat a Dreadnought"},
 {"id":"all_ships","name":"Fleet Commander","desc":"Unlock all ships"},
 {"id":"no_damage","name":"Untouchable","desc":"Complete a stage without damage"},
 {"id":"speed_demon","name":"Speed Demon","desc":"Use dash 50 times"},
 {"id":"survivor","name":"Survivor","desc":"Play for 30 minutes total"},
 {"id":"killer","name":"Destroyer","desc":"Destroy 500 enemies"},
 {"id":"collector","name":"Collector","desc":"Collect 50 powerups"},
 {"id":"perfectionist","name":"Perfectionist","desc":"Complete 5 stages with full HP"},
 {"id":"marathon","name":"Marathon","desc":"Play 20 runs"}
]
const POWERUPS := {"shield":{"color":Color8(65,230,255),"symbol":"S","label":"AEGIS SHIELD"},"overdrive":{"color":Color8(95,255,130),"symbol":"W","label":"WEAPON OVERDRIVE"},"morph":{"color":Color8(255,185,60),"symbol":"X","label":"SHIP MORPH CORE"},"repair":{"color":Color8(255,95,130),"symbol":"+","label":"HULL REPAIR"},"nuke":{"color":Color.WHITE,"symbol":"N","label":"EMP NOVA"},"magnet":{"color":Color8(255,255,100),"symbol":"M","label":"MAGNET PULSE"},"slow":{"color":Color8(180,200,255),"symbol":"T","label":"TIME DILATION"},"targeting":{"color":Color8(115,255,190),"symbol":"A","label":"SMART TARGETING"},"wingman":{"color":Color8(190,145,255),"symbol":"W","label":"WINGMAN ESCORT"},"rank":{"color":Color8(255,210,90),"symbol":"R","label":"WEAPON RANK"}}

var rng := RandomNumberGenerator.new()
var sound_bank: Node
var ui_layer: CanvasLayer
var ui_root: Control
var ui_theme: Theme
var ui_signature := ""
var dash_ui_button: Button
var language := "fa"
var settings_return_state := "menu"
var settings_return_paused := false
var viewport_size := Vector2(540,960)
var background_gradient: GradientTexture2D
var state := "menu"
var achievements_return_state := "menu"
var paused := false
var difficulty := "normal"
var selected_ship := "viper"
var unlocked_ships: Array[String] = ["viper"]
var credits := 0
var upgrades: Dictionary = {}
var upgrades_return_state: String = "menu"
var high_score := 0
var best_stage := 1
var max_unlocked_stage := 1
var selected_stage := 1
var campaign_complete := false
var best_per_stage: Dictionary = {}
var score := 0
var lives := 3
var stage := 1
var subwave := 1
var total_subwaves := 3
var wave_spawned := false
var wave_delay := 0.6
var banner_time := 0.0
var banner_title := ""
var banner_subtitle := ""
var elapsed := 0.0
var world_time := 0.0
var save_timer := 0.0
var player := Vector2.ZERO
var previous_player := Vector2.ZERO
var velocity := Vector2.ZERO
var aim_angle := -PI / 2
var bank := 0.0
var muzzle_flash_time := 0.0
var hp := 4
var max_hp := 4
var invulnerable := 0.0
var dash_time := 0.0
var dash_cooldown := 0.0
var dash_direction := Vector2.UP
var dash_count := 0
var shield := false
var overdrive_time := 0.0
var magnet_time := 0.0
var slow_time := 0.0
var targeting_time := 0.0
var wingman_time := 0.0
var wingman_fire_cd := 0.0
var victory_fly_time := 0.0
var fire_cooldown := 0.0
var combo := 1
var combo_time := 0.0
var damage_taken_stage := 0
var powerups_collected := 0
var total_kills := 0
var current_run_kills := 0
var current_run_powerups := 0
var current_run_damage := 0
var previous_run_stats: Dictionary = {}
var last_run_snapshot: Dictionary = {}
var total_runs := 0
var total_playtime := 0.0
var bosses_defeated := false
var perfect_stages := 0
var muted := false
var sfx_volume := 0.7
var music_volume := 0.5
var target_fps := 60
var tutorial_done := false
var tutorial_active := false
var achievements: Array[String] = []
var stars: Array[Dictionary] = []
var nebula_layers: Array[Dictionary] = []
var background_structures: Array[Dictionary] = []
var bullets: Array[Dictionary] = []
var enemy_bullets: Array[Dictionary] = []
var enemies: Array[Dictionary] = []
var particles: Array[Dictionary] = []
var trails: Array[Dictionary] = []
var shockwaves: Array[Dictionary] = []
var popups: Array[Dictionary] = []
var powerups: Array[Dictionary] = []
var drag_id := -1
var mouse_drag := false
var active_slider := ""
var slider_pointer_id := -1
var last_touch_ms := 0
var last_touch_pos := Vector2.ZERO
var touch_ripple_pos := Vector2.ZERO
var touch_ripple_time := 0.0
var last_drag := Vector2.ZERO
var drag_delta := Vector2.ZERO
var dash_requested := false
var flash_time := 0.0
var screen_shake := 0.0
var screen_shake_offset := Vector2.ZERO
var hitstop_time := 0.0
var time_punch := 0.0
var chromatic_aberration := 0.0
var screen_shake_dir := Vector2.ZERO
var uid := 0
var safe_top := 0.0
var safe_bottom := 0.0
var steer_sensitivity := 1.0
var steer_smoothed := Vector2.ZERO
var stage_theme := 0
var ground_scroll := 0.0
var total_powerups := 0
var clouds: Array[Dictionary] = []
var city_blocks: Array[Dictionary] = []
var nova_charge := 0.0
var nova_blast := 0.0
var nova_button: Button
var graze_lock := 0.0
var suppress_nova_gain := false
var weapon_rank := 1
var coins: Array[Dictionary] = []
var debris: Array[Dictionary] = []
var drone_spin := 0.0
var drone_fire_cd := 0.0
var rank_missile_cd := 0.0
var rank_flash := 0.0
var hud_font: Font

func _ready() -> void:
 rng.randomize()
 sound_bank=SOUND_BANK_SCRIPT.new()
 add_child(sound_bank)
 viewport_size = get_viewport_rect().size
 if viewport_size.x < 2.0 or viewport_size.y < 2.0:
  viewport_size = Vector2(540, 960)
 _update_safe_insets()
 _load_save()
 _setup_ui()
 Engine.max_fps = target_fps
 _sync_audio()
 _create_stars()
 _build_background_gradient()
 _reset_run()
 get_viewport().size_changed.connect(_resize)
 _refresh_ui(true)
 queue_redraw()

func _notification(what: int) -> void:
 # Flush progress when Android suspends the app or the window is closed.
 if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
  _save()

func _resize() -> void:
 var next_size := get_viewport_rect().size
 if next_size.x < 2.0 or next_size.y < 2.0:
  return
 var old_size := viewport_size
 viewport_size = next_size
 _update_safe_insets()
 if old_size.x > 2.0 and old_size.y > 2.0:
  var scale_factor := viewport_size / old_size
  for star in stars:
   star.pos *= scale_factor
  for layer in nebula_layers:
   layer.pos *= scale_factor
  for structure in background_structures:
   structure.pos *= scale_factor
  for cloud in clouds:
   cloud.pos *= scale_factor
  player *= scale_factor
  previous_player = player
  drag_delta *= scale_factor
  steer_smoothed *= scale_factor
 else:
  _create_stars()
 var margin := float(_ship().size + 6)
 player.x = clampf(player.x, margin, viewport_size.x - margin)
 player.y = clampf(player.y, margin + 40.0, viewport_size.y - margin)
 _refresh_ui(true)
 queue_redraw()

func _update_safe_insets() -> void:
 safe_top = 0.0
 safe_bottom = 0.0
 var window := Vector2(DisplayServer.window_get_size())
 if window.x < 2.0 or window.y < 2.0:
  return
 var safe := DisplayServer.get_display_safe_area()
 var vp := get_viewport_rect().size
 if vp.y < 2.0:
  vp = viewport_size
 var scale_y := vp.y / window.y
 safe_top = maxf(0.0, float(safe.position.y) * scale_y)
 safe_bottom = maxf(0.0, float(window.y - (safe.position.y + safe.size.y)) * scale_y)

func _mission_data(number: int) -> Dictionary:
 if number < 1 or number > MISSIONS.size():
  return {}
 return MISSIONS[number - 1]


func _mission_boss(number: int) -> bool:
 return bool(_mission_data(number).get("boss",false))


func _mission_enemies(number: int) -> Array:
 return _mission_data(number).get("enemies",[])


func _mission_reward(number: int) -> int:
 if number < 1 or number > CAMPAIGN_STAGE_COUNT:
  return 0
 var base: float = float(120 + number * 40) * float(DIFFICULTIES[difficulty].reward)
 var mult := float(_ship().get("_upgrade_credit",1.0))
 return int(round(float(base) * mult))


func _mission_theme_color(idx: int) -> Color:
 match idx:
  1: return Color("#C4784A")
  2: return Color("#8FB4D6")
  3: return Color("#16384A")
  _: return Color("#1A7A96")


func _enemy_icon(kind: String) -> String:
 match kind:
  "scout": return "▲"
  "interceptor": return "◆"
  "gunship": return "■"
  "swarmer": return "✦"
  "sniper": return "◎"
  "boss": return "☠"
  _: return "•"


func _theme_color() -> Color:
 match stage_theme:
  1:
   return Color("#C4784A")
  2:
   return Color("#8FB4D6")
  3:
   return Color("#16384A")
  _:
   return Color("#1A7A96")

func _mission_name(number: int) -> String:
 var index := clampi(number, 1, MISSION_NAMES.size()) - 1
 var pair: Array = MISSION_NAMES[index]
 return str(pair[0]) if language == "fa" else str(pair[1])

func _build_background_gradient() -> void:
 var top := Color(0.03, 0.05, 0.11)
 var bottom := Color(0.42, 0.24, 0.13)
 match stage_theme:
  1:
   top = Color(0.11, 0.24, 0.40)
   bottom = Color(0.62, 0.46, 0.30)
  2:
   top = Color(0.03, 0.045, 0.07)
   bottom = Color(0.14, 0.18, 0.24)
  3:
   top = Color(0.008, 0.012, 0.03)
   bottom = Color(0.04, 0.07, 0.14)
 var gradient := Gradient.new()
 gradient.colors = PackedColorArray([top, bottom])
 gradient.offsets = PackedFloat32Array([0.0, 1.0])
 background_gradient = GradientTexture2D.new()
 background_gradient.gradient = gradient
 background_gradient.width = 8
 background_gradient.height = 256
 background_gradient.fill_from = Vector2(0, 0)
 background_gradient.fill_to = Vector2(0, 1)

func _create_stars() -> void:
 stars.clear()
 nebula_layers.clear()
 background_structures.clear()
 clouds.clear()
 city_blocks.clear()
 for i in range(96):
  var star_size := rng.randf_range(0.35, 1.7)
  stars.append({"pos":Vector2(rng.randf_range(0, viewport_size.x), rng.randf_range(0, viewport_size.y)), "speed":rng.randf_range(0.25, 1.5), "size":star_size, "phase":rng.randf_range(0.0, TAU)})
 var nebula_colors: Array[Color] = [Color("#12304E"), Color("#1A3048"), Color("#102838"), Color("#243044")]
 for i in range(4):
  nebula_layers.append({"pos":Vector2(rng.randf_range(0, viewport_size.x), rng.randf_range(0, viewport_size.y)), "radius":rng.randf_range(120.0, 230.0), "color":nebula_colors[i], "speed":rng.randf_range(6.0, 16.0)})
 for i in range(8):
  clouds.append({"pos":Vector2(rng.randf_range(-30.0, viewport_size.x), rng.randf_range(0.0, viewport_size.y)), "w":rng.randf_range(110.0, 240.0), "h":rng.randf_range(16.0, 38.0), "speed":rng.randf_range(14.0, 40.0), "drift":rng.randf_range(-6.0, 6.0), "alpha":rng.randf_range(0.045, 0.12), "shade":rng.randf_range(0.72, 1.0)})
 for i in range(20):
  city_blocks.append({"x":rng.randf_range(0.0, maxf(1.0, viewport_size.x)), "w":rng.randf_range(14.0, 40.0), "h":rng.randf_range(28.0, 128.0), "windows":rng.randi_range(2, 5)})

func _ship() -> Dictionary:
 var base: Dictionary = SHIPS[0]
 for ship in SHIPS:
  if ship.id == selected_ship:
   base = ship
   break
 return _apply_upgrades(base.duplicate(true))


func _apply_upgrades(cfg: Dictionary) -> Dictionary:
 var lvl_dmg := int(upgrades.get("damage",0))
 var lvl_rate := int(upgrades.get("fire_rate",0))
 var lvl_hp := int(upgrades.get("hp",0))
 var lvl_spd := int(upgrades.get("move_speed",0))
 cfg.damage = float(cfg.damage) * (1.0 + 0.08 * lvl_dmg)
 cfg.rate = maxf(0.045,float(cfg.rate) * (1.0 - 0.06 * lvl_rate))
 cfg.hp = int(cfg.hp) + lvl_hp
 cfg.speed = float(cfg.speed) * (1.0 + 0.05 * lvl_spd)
 cfg["_upgrade_magnet"] = 1.0 + 0.15 * int(upgrades.get("magnet",0))
 cfg["_upgrade_credit"] = 1.0 + 0.10 * int(upgrades.get("credit_bonus",0))
 return cfg


func _gain_credits(amount: int) -> void:
 if amount <= 0:
  return
 var multiplier := float(_ship().get("_upgrade_credit",1.0))
 credits += maxi(0,roundi(float(amount)*multiplier))

func _ship_by_id(id: String) -> Variant:
 for ship in SHIPS:
  if ship.id == id:
   return ship
 return null

func _load_save() -> void:
 if not FileAccess.file_exists(SAVE_PATH):
  return
 var file := FileAccess.open(SAVE_PATH,FileAccess.READ)
 if file == null:
  return
 var data: Variant = JSON.parse_string(file.get_as_text())
 if not data is Dictionary:
  return
 high_score = maxi(0,int(data.get("hi",0)))
 best_stage = maxi(1,int(data.get("best_stage",1)))
 var saved_best_per_stage: Variant = data.get("best_per_stage",{})
 if saved_best_per_stage is Dictionary:
  best_per_stage = saved_best_per_stage.duplicate(true)
 language = str(data.get("language","fa"))
 if language not in ["fa","en"]:language="fa"
 max_unlocked_stage = clampi(int(data.get("max_unlocked_stage",mini(best_stage,CAMPAIGN_STAGE_COUNT))),1,CAMPAIGN_STAGE_COUNT)
 selected_stage = clampi(int(data.get("selected_stage",1)),1,max_unlocked_stage)
 campaign_complete = data.get("campaign_complete",false) == true
 var saved_campaign_version := int(data.get("campaign_version",1))
 if saved_campaign_version < 2 and campaign_complete:
  max_unlocked_stage = clampi(maxi(max_unlocked_stage,9),1,CAMPAIGN_STAGE_COUNT)
  campaign_complete = false
 credits = maxi(0,int(data.get("credits",0)))
 upgrades.clear()
 var saved_upgrades: Variant = data.get("upgrades",{})
 if saved_upgrades is Dictionary:
  for key in UPGRADE_BRANCHES.keys():
   upgrades[key] = clampi(int(saved_upgrades.get(key,0)),0,int(UPGRADE_BRANCHES[key].max_level))
 target_fps = 60 if int(data.get("target_fps",60)) >= 60 else 45
 steer_sensitivity = clampf(float(data.get("steer_sensitivity",1.0)),0.7,1.35)
 total_powerups = maxi(0,int(data.get("total_powerups",0)))
 perfect_stages = maxi(0,int(data.get("perfect_stages",0)))
 var saved_ships: Variant = data.get("unlocked_ships",["viper"])
 if saved_ships is Array:
  for ship_id in saved_ships:
   if ship_id is String and _ship_by_id(ship_id) != null and not unlocked_ships.has(ship_id):
    unlocked_ships.append(ship_id)
 if not unlocked_ships.has("viper"):
  unlocked_ships.push_front("viper")
 selected_ship = str(data.get("selected_ship","viper"))
 if not unlocked_ships.has(selected_ship):
  selected_ship = "viper"
 difficulty = str(data.get("difficulty","normal"))
 if not DIFFICULTIES.has(difficulty):
  difficulty = "normal"
 muted = data.get("muted",false) == true
 sfx_volume = clampf(float(data.get("sfx_volume",0.7)),0.0,1.0)
 music_volume = clampf(float(data.get("music_volume",0.5)),0.0,1.0)
 tutorial_done = data.get("tutorial_done",false) == true
 var saved_achievements: Variant = data.get("achievements",[])
 if saved_achievements is Array:
  achievements.assign(saved_achievements)
 total_kills = maxi(0,int(data.get("total_kills",0)))
 total_playtime = maxf(0.0,float(data.get("total_playtime",0.0)))
 total_runs = maxi(0,int(data.get("total_runs",0)))
 bosses_defeated = data.get("bosses_defeated",false) == true

func _save() -> void:
 _sync_audio()
 var data := {"hi":high_score,"best_stage":best_stage,"language":language,"max_unlocked_stage":max_unlocked_stage,"selected_stage":selected_stage,"campaign_complete":campaign_complete,"campaign_version":2,"target_fps":target_fps,"steer_sensitivity":steer_sensitivity,"credits":credits,"upgrades":upgrades,"unlocked_ships":unlocked_ships,"selected_ship":selected_ship,"muted":muted,"sfx_volume":sfx_volume,"music_volume":music_volume,"difficulty":difficulty,"tutorial_done":tutorial_done,"achievements":achievements,"total_kills":total_kills,"total_runs":total_runs,"total_playtime":total_playtime,"total_powerups":total_powerups,"perfect_stages":perfect_stages,"bosses_defeated":bosses_defeated,"best_per_stage":best_per_stage}
 # Atomic-style temp save, mirroring the Python game's write-then-replace persistence.
 var temp_path:=SAVE_PATH+".tmp"
 var file:=FileAccess.open(temp_path,FileAccess.WRITE)
 if file==null:return
 file.store_string(JSON.stringify(data))
 file.flush()
 file.close()
 var temp_absolute:=ProjectSettings.globalize_path(temp_path)
 var save_absolute:=ProjectSettings.globalize_path(SAVE_PATH)
 var err:=DirAccess.rename_absolute(temp_absolute,save_absolute)
 if err!=OK:
  if FileAccess.file_exists(SAVE_PATH):DirAccess.remove_absolute(save_absolute)
  DirAccess.rename_absolute(temp_absolute,save_absolute)

func _sync_audio() -> void:
 if sound_bank==null:return
 sound_bank.sfx_volume=sfx_volume
 sound_bank.music_volume=music_volume
 sound_bank.set_muted(muted)
 if sound_bank.music_player!=null:sound_bank.music_player.volume_db=linear_to_db(clampf(music_volume,0.0,1.0))

func _reset_run() -> void:
 var cfg := _ship()
 player = Vector2(viewport_size.x*0.5,viewport_size.y*0.78)
 previous_player = player
 velocity = Vector2.ZERO
 aim_angle = -PI/2
 bank = 0.0
 muzzle_flash_time = 0.0
 hp = int(cfg.hp)
 max_hp = hp
 invulnerable = 0.0
 dash_time = 0.0
 dash_cooldown = 0.0
 dash_direction = Vector2.UP
 dash_count = 0
 shield = false
 overdrive_time = 0.0
 magnet_time = 0.0
 slow_time = 0.0
 targeting_time = 0.0
 wingman_time = 0.0
 wingman_fire_cd = 0.0
 victory_fly_time = 0.0
 fire_cooldown = 0.0
 combo = 1
 combo_time = 0.0
 score = 0
 elapsed = 0.0
 world_time = 0.0
 damage_taken_stage = 0
 powerups_collected = 0
 current_run_kills = 0
 current_run_powerups = 0
 current_run_damage = 0
 flash_time = 0.0
 screen_shake = 0.0
 screen_shake_offset = Vector2.ZERO
 screen_shake_dir = Vector2.ZERO
 hitstop_time = 0.0
 time_punch = 0.0
 chromatic_aberration = 0.0
 bullets.clear()
 enemy_bullets.clear()
 enemies.clear()
 particles.clear()
 trails.clear()
 shockwaves.clear()
 popups.clear()
 powerups.clear()
 nova_charge = 0.0
 nova_blast = 0.0
 graze_lock = 0.0
 suppress_nova_gain = false
 weapon_rank = 1
 coins.clear()
 debris.clear()
 drone_spin = 0.0
 drone_fire_cd = 0.0
 rank_missile_cd = 0.0
 rank_flash = 0.0
 stage = 1
 subwave = 1
 total_subwaves = 3
 wave_spawned = false
 wave_delay = 0.6
 banner_time = 0.0
 paused = false

func _start_run(requested_stage: int = -1) -> void:
 if not last_run_snapshot.is_empty():
  previous_run_stats = last_run_snapshot.duplicate(true)
  last_run_snapshot.clear()
 _reset_run()
 selected_stage = clampi(requested_stage if requested_stage > 0 else selected_stage,1,max_unlocked_stage)
 state = "play"
 total_runs += 1
 tutorial_active = not tutorial_done
 _start_stage(selected_stage)
 if sound_bank!=null:
  sound_bank.play_sfx("subwave")
  sound_bank.start_music()
 _save()

func _start_stage(number: int) -> void:
 stage = number
 stage_theme = int(_mission_data(number).get("theme",(number - 1) % 4))
 _build_background_gradient()
 subwave = 1
 total_subwaves = 4 if _mission_boss(number) else 3
 wave_spawned = false
 wave_delay = 0.6
 damage_taken_stage = 0
 _announce("STAGE %d" % stage,"SUB-WAVE 1 / %d" % total_subwaves)

func _announce(title: String, subtitle: String) -> void:
 banner_title = title
 banner_subtitle = subtitle
 if language=="fa":
  if title=="WARNING":banner_title="هشدار"
  elif title.begins_with("STAGE "):banner_title="مرحلهٔ "+_fa_number(int(title.trim_prefix("STAGE ")))
  if subtitle.begins_with("SUB-WAVE "):
   var wave_text:=subtitle.trim_prefix("SUB-WAVE ").split(" / ")
   banner_subtitle="موج "+_fa_number(int(wave_text[0]))+" از "+_fa_number(int(wave_text[1]))
  elif subtitle=="BOSS SQUADRON!":banner_subtitle="گروه فرماندهی دشمن"
 banner_time = 2.1

func _spawn_subwave() -> void:
 var hp_scale: float = (1.0 + (stage-1)*0.14) * DIFFICULTIES[difficulty].hp
 var w: float = viewport_size.x
 var h: float = viewport_size.y
 var mission_pool: Array = _mission_enemies(stage)
 var primary_kind: String = str(mission_pool[0]) if mission_pool.size() > 0 else "scout"
 var secondary_kind: String = str(mission_pool[1]) if mission_pool.size() > 1 else "interceptor"
 if subwave == 1:
  var count := mini(7,3+floori(float(stage)/2.0))
  _spawn_formation("v_shape",primary_kind,count,Vector2(w*0.5,-50.0),1,hp_scale)
 elif subwave == 2:
  var per_side := mini(5,2+floori(float(stage)/3.0))
  _spawn_formation("pincer",secondary_kind,per_side,Vector2(-60.0,h*0.18),1,hp_scale,"formation_leader_inward")
  _spawn_formation("pincer",secondary_kind,per_side,Vector2(w+60.0,h*0.18),-1,hp_scale,"formation_leader_inward")
 elif subwave == 3:
  var sniper_count := mini(5,2+floori(float(stage)/3.0))
  _spawn_formation("diamond","sniper",sniper_count,Vector2(w*0.5,-60.0),1,hp_scale)
  var gunships := mini(3,1+floori(float(stage)/3.0))
  for i in range(gunships):
   var x := w*(i+1.0)/(gunships+1.0)
   _create_enemy("gunship",Vector2(x,-110.0),"strafe_cruiser",Vector2(x,h*0.24),1,h*0.24,i*1.4,hp_scale,1.4)
  var escorts := mini(4,1+floori(float(stage)/4.0))
  _spawn_formation("arc","interceptor",escorts,Vector2(w*0.5,-180.0),1,hp_scale)
 else:
  _create_enemy("boss",Vector2(w*0.5,-90.0),"boss_cruiser",Vector2(w*0.5,h*0.22),1,h*0.22,0,(1.0+(stage-1)*0.22)*DIFFICULTIES[difficulty].hp,1.3)
  for side in [-1,1]:
   _create_enemy("interceptor",Vector2(w*0.5+side*160.0,-50.0),"formation_hover",Vector2(w*0.5+side*170.0,h*0.26),1,h*0.26,side,hp_scale,2.0)
 wave_spawned = true

func _update_stage_director(dt: float) -> void:
 banner_time = maxf(0.0,banner_time-dt)
 if not wave_spawned:
  wave_delay -= dt
  if wave_delay <= 0.0:
   _spawn_subwave()
  return
 if enemies.is_empty():
  if subwave < total_subwaves:
   subwave += 1
   if sound_bank!=null:sound_bank.play_sfx("subwave")
   wave_spawned = false
   wave_delay = 0.85
   if subwave==4:
    flash_time=maxf(flash_time,0.24)
    screen_shake=maxf(screen_shake,12.0)
    chromatic_aberration=maxf(chromatic_aberration,0.55)
    _announce("WARNING","BOSS SQUADRON!")
   else:
    _announce("STAGE %d" % stage,"SUB-WAVE %d / %d" % [subwave,total_subwaves])
  else:
   if damage_taken_stage == 0:
    perfect_stages += 1
   if sound_bank!=null:sound_bank.play_sfx("stage_clear")
   var bonus := int(350*stage*DIFFICULTIES[difficulty].reward)
   score += bonus
   _gain_credits(int((120+stage*40)*DIFFICULTIES[difficulty].reward))
   _popup(player+Vector2(0,-40),"STAGE %d CLEAR! +%d" % [stage,bonus],GOLD)
   _shockwave(player,GOLD,170)
   _check_ship_unlocks()
   _spawn_powerup(Vector2(viewport_size.x*0.5,viewport_size.y*0.35),"morph" if unlocked_ships.size()>1 else "overdrive")
   _check_achievements()
   var cleared_stage := stage
   max_unlocked_stage = clampi(maxi(max_unlocked_stage,cleared_stage+1),1,CAMPAIGN_STAGE_COUNT)
   if cleared_stage >= CAMPAIGN_STAGE_COUNT:
    campaign_complete = true
   best_stage = maxi(best_stage,cleared_stage)
   selected_stage = cleared_stage
   victory_fly_time = 0.0
   state = "stage_clear"
   _save()

func _create_enemy(kind: String,pos: Vector2,mode: String="formation_hover",anchor: Vector2=Vector2.ZERO,dir_x: int=1,base_y: float=150.0,phase: float=0.0,hp_multiplier: float=1.0,shoot_cd: float=2.0) -> int:
 if enemies.size() >= 22:
  return -1
 var spec: Dictionary = ENEMY_TYPES[kind]
 var max_hp := maxi(1,roundi(spec.hp*hp_multiplier))
 uid += 1
 var enemy: Dictionary = {"uid":uid,"kind":kind,"pos":pos,"vel":Vector2.ZERO,"hp":max_hp,"max_hp":max_hp,"r":spec.r,"speed":spec.speed*DIFFICULTIES[difficulty].speed,"score":spec.score,"mode":mode,"anchor":anchor if anchor != Vector2.ZERO else pos,"dir_x":dir_x,"base_y":base_y,"phase":phase,"rot":0.0,"aim":PI/2,"shoot_cd":shoot_cd,"flash":0.0,"dead":false}
 if kind == "boss":
  enemy.merge({"boss_phase":1,"boss_invuln":0.0,"boss_telegraph":0.0,"boss_attack_cd":2.2,"boss_attack_index":0,"boss_dying":false,"boss_death_timer":0.0,"boss_next_explosion":0.0},true)
 if kind == "shielder":
  enemy["shield_hp"] = 3.0
 enemies.append(enemy)
 return uid

func _find_enemy_by_uid(target_uid: int) -> Variant:
 for enemy in enemies:
  if int(enemy.get("uid",-1)) == target_uid and not enemy.dead:
   return enemy
 return null

func _spawn_formation(formation_id: String,kind: String,count: int,center: Vector2,dir_x: int,hp_scale: float,leader_mode: String="formation_leader_sweep") -> void:
 var formation: Dictionary = FORMATIONS.get(formation_id,{})
 var offsets: Array = formation.get("offsets",[])
 if offsets.is_empty():
  return
 count = clampi(count,1,offsets.size())
 var leader_anchor := Vector2(center.x,maxf(center.y,viewport_size.y*0.18))
 var actual_leader_mode: String = "kamikaze_dive" if kind == "kamikaze" else leader_mode
 var leader_uid := _create_enemy(kind,center,actual_leader_mode,leader_anchor,dir_x,leader_anchor.y,0.0,hp_scale,999.0 if kind == "kamikaze" else rng.randf_range(1.8,2.6))
 if leader_uid < 0:
  return
 var leader: Variant = _find_enemy_by_uid(leader_uid)
 if leader == null:
  return
 var group_id := "%d_%d_%d" % [stage,subwave,leader_uid]
 leader["formation_id"] = group_id
 leader["formation_leader_uid"] = leader_uid
 for i in range(1,count):
  var off: Vector2 = offsets[i]
  if dir_x < 0:
   off.x = -off.x
  var start: Vector2 = center+off-Vector2(0.0,90.0)
  var member_mode: String = "kamikaze_dive" if kind == "kamikaze" else "formation_member"
  var member_uid := _create_enemy(kind,start,member_mode,center,dir_x,center.y+off.y,0.0,hp_scale,999.0 if kind == "kamikaze" else rng.randf_range(1.9,3.0))
  if member_uid < 0:
   continue
  var member: Variant = _find_enemy_by_uid(member_uid)
  if member == null:
   continue
  member["formation_id"] = group_id
  member["formation_leader_uid"] = leader_uid
  member["formation_offset"] = off

func _spawn_powerup(pos: Vector2,kind: String="") -> void:
 if kind.is_empty():
  var roll := rng.randf()
  kind = "rank" if roll<0.28 else "shield" if roll<0.42 else "overdrive" if roll<0.54 else "targeting" if roll<0.64 else "wingman" if roll<0.74 else "repair" if roll<0.84 else "nuke" if roll<0.91 else "magnet" if roll<0.96 else "slow"
 if powerups.size() >= 5:
  powerups.pop_front()
 powerups.append({"pos":pos,"vel":Vector2(0,58),"kind":kind,"time":11.0})

func _popup(pos: Vector2,text: String,color: Color=GOLD) -> void:
 var shown_text:=text
 if language=="fa":
  if text.begins_with("UNLOCKED: "):shown_text="جنگندهٔ جدید: "+text.trim_prefix("UNLOCKED: ")
  elif text.begins_with("ACHIEVEMENT: "):shown_text="دستاورد: "+text.trim_prefix("ACHIEVEMENT: ")
 popups.append({"pos":pos,"text":shown_text,"color":color,"time":0.85,"max":0.85})

func _shockwave(pos: Vector2,color: Color,max_radius: float=95.0) -> void:
 shockwaves.append({"pos":pos,"radius":10.0,"max_radius":max_radius,"color":color,"time":0.36,"max":0.36})

func _burst(pos: Vector2,color: Color,count: int=18,speed: float=300.0,life: float=0.6,size: float=3.2) -> void:
 count = mini(count, 36)
 for i in range(count):
  var angle := rng.randf_range(0.0, TAU)
  var spd := rng.randf_range(0.25, 1.0) * speed
  var hot := Color.WHITE if i % 5 == 0 else color
  particles.append({"pos":pos, "vel":Vector2(cos(angle), sin(angle)) * spd, "life":rng.randf_range(0.25, 0.85) * life, "max":life, "color":hot, "size":rng.randf_range(1.6, size)})
 var smoke := mini(6, maxi(2, count / 6))
 for i in range(smoke):
  var angle2 := rng.randf_range(0.0, TAU)
  particles.append({"pos":pos, "vel":Vector2(cos(angle2), sin(angle2)) * rng.randf_range(18.0, 70.0) + Vector2(0, -30), "life":rng.randf_range(0.45, 0.9), "max":0.9, "color":Color(0.25, 0.27, 0.32, 0.85), "size":rng.randf_range(4.5, 8.5)})
 if particles.size() > 300:
  particles = particles.slice(particles.size() - 300)

func _trigger_dash() -> void:
 if dash_cooldown>0.0 or dash_time>0.0:
  return
 var move := player-previous_player
 dash_direction = move.normalized() if move.length()>1.5 else Vector2(cos(aim_angle),sin(aim_angle))
 dash_time = 0.17
 dash_cooldown = _ship().dash
 invulnerable = maxf(invulnerable,0.25)
 dash_count += 1
 if sound_bank!=null:sound_bank.play_sfx("dash")
 _shockwave(player,_ship().primary,80)
 _burst(player,_ship().primary,26,410,0.42)
 _check_achievements()

func _hurt_player() -> void:
 hp -= 1
 invulnerable = 1.55
 if weapon_rank>1:
  weapon_rank-=1
  _popup(player+Vector2(0,-50),_loc("رتبهٔ سلاح کم شد","WEAPON DOWN"),PINK)
 screen_shake = 22.0
 flash_time = 0.35
 chromatic_aberration = 1.0
 _impact(Vector2.DOWN,26.0,0.05)
 combo = 1
 damage_taken_stage += 1
 current_run_damage += 1
 if sound_bank!=null:sound_bank.play_sfx("hurt")
 _shockwave(player,PINK,115)
 _burst(player,PINK,42,460,0.85,4.2)
 if hp <= 0:
  var stage_key := str(stage)
  var previous_stage_best := int(best_per_stage.get(stage_key,0))
  if score > previous_stage_best:
   best_per_stage[stage_key] = score
  state = "over"
  tutorial_active = false
  var high_score_before_run := high_score
  last_run_snapshot = {
   "score":score,
   "stage":stage,
   "subwave":subwave,
   "kills":current_run_kills,
   "powerups":current_run_powerups,
   "damage":current_run_damage,
   "elapsed":elapsed,
   "high_score_before":high_score_before_run,
   "new_record":score > high_score_before_run
  }
  high_score = maxi(high_score,score)
  _gain_credits(floori(float(score)/15.0))
  _check_achievements()
  _save()
  if sound_bank!=null:sound_bank.stop_music()

func _kill_enemy(enemy: Dictionary,allow_drop: bool=true) -> void:
 if enemy.dead:
  return
 enemy.dead = true
 if enemy.kind == "splitter":
  for side in [-1,1]:
   var child_pos: Vector2 = enemy.pos+Vector2(float(side)*22.0,0.0)
   _create_enemy("swarmer",child_pos,"kamikaze_dive",child_pos,side,child_pos.y,0.0,1.0,999.0)
 var formation_id := str(enemy.get("formation_id",""))
 if not formation_id.is_empty():
  for other in enemies:
   if not other.dead and str(other.get("formation_id","")) == formation_id:
    other["formation_rage"] = minf(1.0,float(other.get("formation_rage",0.0))+0.25)
 total_kills += 1
 current_run_kills += 1
 if sound_bank!=null:sound_bank.play_sfx("big_explode" if enemy.kind in ["gunship","boss"] else "explode")
 if enemy.kind == "boss":
  bosses_defeated = true
 var color: Color = ENEMY_TYPES[enemy.kind].color
 var big: bool = enemy.kind in ["gunship","boss"]
 _burst(enemy.pos,color,48 if big else 22,400,0.72,4.2)
 _shockwave(enemy.pos,color,125 if big else 58)
 screen_shake = maxf(screen_shake,14.0 if big else 6.0)
 var heavy_impact: bool = enemy.kind in ["gunship","sniper","boss"]
 _impact(Vector2.DOWN,18.0 if heavy_impact else 6.0,0.08 if heavy_impact else 0.03)
 combo = mini(12,combo+1) if combo_time>0 else 1
 combo_time = 2.4
 var points := int(enemy.score*combo*DIFFICULTIES[difficulty].reward)
 score += points
 _gain_credits(maxi(2,floori(float(points)/25.0)))
 _popup(enemy.pos,"+%d" % points,color)
 if not suppress_nova_gain:
  nova_charge = minf(100.0, nova_charge + (18.0 if enemy.kind == "boss" else 7.0) + float(mini(combo, 8)) * 0.5)
 _spawn_salvage(enemy.pos, 8 if big else 4, color)
 _shockwave(enemy.pos, Color.WHITE, 34.0 if big else 22.0)
 if big:
  flash_time = maxf(flash_time, 0.08)
 if allow_drop:
  if current_run_kills==1 and weapon_rank<5:
   _spawn_powerup(enemy.pos,"rank")
  elif rng.randf() < (0.48 if enemy.kind=="gunship" else 0.2):
   _spawn_powerup(enemy.pos)
 if enemy.kind == "boss":
  flash_time = 0.35
  for offset in [Vector2(-50,0),Vector2.ZERO,Vector2(50,0)]:
   _spawn_powerup(enemy.pos+offset)
 _check_achievements()


func _boss_update(enemy: Dictionary,dt: float) -> void:
 if enemy.boss_dying:
  _boss_death_sequence(enemy,dt)
  return
 enemy.boss_invuln = maxf(0.0,enemy.boss_invuln-dt)
 if enemy.boss_telegraph > 0.0:
  enemy.boss_telegraph = maxf(0.0,enemy.boss_telegraph-dt)
  if enemy.boss_telegraph <= 0.0:
   _boss_heavy_attack(enemy)
 var gy := minf(155.0,viewport_size.y*0.23)
 if enemy.pos.y < gy:
  enemy.pos.y = minf(gy,enemy.pos.y+100.0*dt)
  return
 var phase_speed := 0.9+float(enemy.boss_phase-1)*0.3
 var amplitude := viewport_size.x*(0.30-float(enemy.boss_phase-1)*0.06)
 enemy.pos.x = viewport_size.x*0.5+sin(world_time*phase_speed)*amplitude
 enemy.pos.y = gy+sin(world_time*1.3)*16.0

func _boss_attack(enemy: Dictionary,dt: float) -> void:
 if enemy.boss_dying or enemy.boss_invuln > 0.0 or enemy.pos.y < 120.0 or enemy.boss_telegraph > 0.0:
  return
 enemy.boss_attack_cd -= dt
 if enemy.boss_attack_cd > 0.0:
  return
 var aim_direction: Vector2 = (player-enemy.pos).normalized()
 var phase_number: int = enemy.boss_phase
 if phase_number == 1:
  for offset in [-0.15,0.0,0.15]:
   _enemy_shoot(enemy,aim_direction.angle()+offset,320.0,6.0,3.0)
  enemy.boss_attack_cd = 1.65
 elif phase_number == 2:
  for i in range(7):
   _enemy_shoot(enemy,aim_direction.angle()-0.6+float(i)*0.2,340.0,5.5,3.0)
  enemy.boss_attack_cd = 1.2
 else:
  var base_angle := world_time*2.5
  for i in range(10):
   _enemy_shoot(enemy,base_angle+float(i)*TAU/10.0,300.0,5.0,3.5)
  _enemy_shoot(enemy,aim_direction.angle(),390.0,6.0,2.8)
  enemy.boss_attack_cd = 0.95
 enemy.boss_attack_index += 1
 if enemy.boss_attack_index % 3 == 0:
  enemy.boss_telegraph = 0.9
  if sound_bank != null:
   sound_bank.play_sfx("shoot_heavy")

func _boss_heavy_attack(enemy: Dictionary) -> void:
 if enemy.boss_dying:
  return
 for i in range(16):
  _enemy_shoot(enemy,float(i)*TAU/16.0,260.0,6.5,4.0)
 var aim_direction: Vector2 = (player-enemy.pos).normalized()
 for offset in [-0.3,0.0,0.3]:
  _enemy_shoot(enemy,aim_direction.angle()+offset,390.0,6.0,3.0)
 screen_shake = maxf(screen_shake,9.0)
 _shockwave(enemy.pos,Color8(255,85,120),200.0)
 if sound_bank != null:
  sound_bank.play_sfx("big_explode")

func _boss_check_phase(enemy: Dictionary) -> void:
 if enemy.boss_dying or enemy.boss_invuln > 0.0:
  return
 var hp_fraction := float(enemy.hp)/float(maxi(1,enemy.max_hp))
 var next_phase := 1
 if hp_fraction < 0.33:
  next_phase = 3
 elif hp_fraction < 0.66:
  next_phase = 2
 if next_phase <= enemy.boss_phase:
  return
 enemy.boss_phase = next_phase
 enemy.boss_invuln = 1.5
 enemy.boss_telegraph = 0.0
 enemy.boss_attack_cd = 2.0
 for i in range(14):
  var offset := Vector2(rng.randf_range(-enemy.r,enemy.r),rng.randf_range(-enemy.r,enemy.r))
  _burst(enemy.pos+offset,Color8(255,100,130),10,380.0,0.65,3.8)
 _shockwave(enemy.pos,Color8(255,85,120),210.0)
 screen_shake = maxf(screen_shake,18.0)
 _spawn_powerup(enemy.pos,"repair" if hp < max_hp else "shield")
 _popup(enemy.pos,_loc("فاز جدید: %s" % _fa_number(next_phase),"PHASE %d" % next_phase),GOLD)
 if sound_bank != null:
  sound_bank.play_sfx("big_explode")

func _boss_start_death(enemy: Dictionary) -> void:
 if enemy.boss_dying or enemy.dead:
  return
 enemy.boss_dying = true
 enemy.boss_death_timer = 2.5
 enemy.boss_next_explosion = 0.0
 enemy.hp = 0.0
 enemy.boss_telegraph = 0.0
 enemy.boss_invuln = 99.0
 combo = mini(12,combo+3)
 combo_time = 3.0
 enemy_bullets.clear()
 _shockwave(enemy.pos,Color8(255,85,120),150.0)
 time_punch = 0.5
 chromatic_aberration = 0.8

func _boss_death_sequence(enemy: Dictionary,dt: float) -> void:
 enemy.boss_death_timer -= dt
 enemy.boss_next_explosion -= dt
 enemy.rot += dt*5.0
 if enemy.boss_next_explosion <= 0.0:
  enemy.boss_next_explosion = 0.11
  var offset := Vector2(rng.randf_range(-enemy.r,enemy.r),rng.randf_range(-enemy.r,enemy.r))
  _burst(enemy.pos+offset,Color8(255,85,120),14,420.0,0.7,4.2)
  _shockwave(enemy.pos+offset,Color8(255,200,100),90.0)
  screen_shake = maxf(screen_shake,10.0)
 if enemy.boss_death_timer <= 0.0:
  enemy.boss_dying = false
  _kill_enemy(enemy,false)

func _draw_boss_hp_bar() -> void:
 var boss: Dictionary = {}
 for candidate in enemies:
  if candidate.kind == "boss" and not candidate.dead:
   boss = candidate
   break
 if boss.is_empty():
  return
 var bar_width := viewport_size.x*0.76
 var bar_height := 10.0
 var bar_x := (viewport_size.x-bar_width)*0.5
 var bar_y := maxf(safe_top+112.0,90.0)
 var fraction := clampf(float(boss.hp)/float(maxi(1,boss.max_hp)),0.0,1.0)
 draw_rect(Rect2(bar_x-3.0,bar_y-3.0,bar_width+6.0,bar_height+6.0),Color(0.0,0.0,0.0,0.78))
 var bar_color := Color8(255,85,120)
 if boss.boss_invuln > 0.0:
  bar_color = Color8(255,255,255)
 if boss.boss_phase == 2:
  bar_color = Color8(255,170,75) if boss.boss_invuln <= 0.0 else Color.WHITE
 elif boss.boss_phase == 3:
  bar_color = Color8(190,95,255) if boss.boss_invuln <= 0.0 else Color.WHITE
 draw_rect(Rect2(bar_x,bar_y,bar_width*fraction,bar_height),bar_color)
 for marker in [0.33,0.66]:
  var marker_x: float = bar_x+bar_width*marker
  draw_line(Vector2(marker_x,bar_y-4.0),Vector2(marker_x,bar_y+bar_height+4.0),Color.WHITE,2.0)
 var font: Font = hud_font if hud_font != null else ThemeDB.fallback_font
 var phase_label := _loc("فرمانده • فاز %s/۳" % _fa_number(boss.boss_phase),"DREADNOUGHT • PHASE %d/3" % boss.boss_phase)
 draw_string(font,Vector2(bar_x,bar_y-9.0),phase_label,HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color(1.0,0.72,0.8))
 if boss.boss_telegraph > 0.0:
  var warning := _loc("حملهٔ سنگین در راه است","HEAVY ATTACK INCOMING")
  draw_string(font,Vector2(bar_x+bar_width,bar_y+30.0),warning,HORIZONTAL_ALIGNMENT_RIGHT,-1,13,Color(1.0,0.35,0.35))

func _nearest_enemy() -> Variant:
 var best: Variant = null
 var best_distance := INF
 for enemy in enemies:
  if not enemy.dead and not (enemy.kind=="boss" and enemy.boss_dying):
   var distance: float = (enemy.pos-player).length_squared()
   if distance < best_distance:
    best_distance = distance
    best = enemy
 return best

func _add_player_bullet(pos: Vector2,direction: Vector2,pierce: int=0,homing: bool=false,radius: float=4.0) -> void:
 var cfg := _ship()
 var dir := direction.normalized()
 var damage: float = cfg.damage*(1.35 if overdrive_time>0 else 1.0)
 bullets.append({"pos":pos,"vel":dir*cfg.speed,"dir":dir,"speed":cfg.speed,"life":1.35,"color":cfg.bullet,"damage":damage,"pierce":pierce,"homing":homing or targeting_time>0.0,"radius":radius,"hits":[]})

func _fire_weapons() -> void:
 var cfg := _ship()
 var sfx: String="shoot_light"
 var aim := Vector2(cos(aim_angle),sin(aim_angle))
 var perpendicular := Vector2(-aim.y,aim.x)
 var pattern: String = cfg.pattern
 if pattern == "twin":
  for offset in ([-10,10] if overdrive_time<=0 else [-16,0,16]):
   _add_player_bullet(player+aim*22+perpendicular*offset,aim)
 elif pattern == "spread3":
  for angle in ([-0.22,0.0,0.22] if overdrive_time<=0 else [-0.34,-0.17,0.0,0.17,0.34]):
   _add_player_bullet(player+aim*22,aim.rotated(angle))
 elif pattern == "homing":
  sfx="shoot_plasma"
  _add_player_bullet(player+aim*24,aim,0,false,5)
  for angle in ([-0.42,0.42] if overdrive_time<=0 else [-0.55,-0.25,0.25,0.55]):
   _add_player_bullet(player+perpendicular*(angle*32),aim.rotated(angle),0,true,4)
 elif pattern == "pierce":
  sfx="shoot_plasma"
  for offset in ([0] if overdrive_time<=0 else [-11,11]):
   _add_player_bullet(player+aim*24+perpendicular*offset,aim,3,false,5)
 elif pattern == "heavy5":
  sfx="shoot_heavy"
  for angle in ([-0.28,-0.14,0.0,0.14,0.28] if overdrive_time<=0 else [-0.36,-0.24,-0.12,0.0,0.12,0.24,0.36]):
   _add_player_bullet(player+aim*24,aim.rotated(angle),0,false,5)
 elif pattern == "volley":
  for angle in ([-0.20,0.0,0.20] if overdrive_time<=0 else [-0.34,-0.17,0.0,0.17,0.34]):
   _add_player_bullet(player+aim*23,aim.rotated(angle),0,false,4.5)
 elif pattern == "smart":
  sfx="shoot_plasma"
  _add_player_bullet(player+aim*25,aim,0,true,5.5)
  for angle in [-0.30,0.30]:
   _add_player_bullet(player+aim*18+perpendicular*angle*22,aim.rotated(angle),0,true,4)
 _fire_rank_support(aim, perpendicular)
 if sound_bank!=null:sound_bank.play_sfx(sfx)
 muzzle_flash_time=0.045*cfg.damage
 fire_cooldown = cfg.rate*(0.76 if overdrive_time>0 else 1.0)

func _fire_rank_support(aim: Vector2, perpendicular: Vector2) -> void:
 if weapon_rank >= 2:
  for side in [-1.0, 1.0]:
   _add_player_bullet(player+perpendicular*side*20.0+aim*8.0, aim, 0, false, 3.1)
 if weapon_rank >= 3:
  for ang in [-0.32, 0.32]:
   _add_player_bullet(player+aim*12.0, aim.rotated(ang), 0, false, 3.2)
 if weapon_rank >= 5:
  _add_player_bullet(player+aim*30.0, aim, 4, false, 4.4)

func _spawn_salvage(pos: Vector2, count: int, tint: Color) -> void:
 if coins.size() > 48:
  return
 for i in range(count):
  var a := rng.randf()*TAU
  var spd := rng.randf_range(90.0, 240.0)
  coins.append({"pos":pos,"vel":Vector2(cos(a),sin(a))*spd,"life":7.2,"spin":rng.randf()*TAU})
 for i in range(4 if count > 5 else 2):
  var a2 := rng.randf()*TAU
  debris.append({"pos":pos,"vel":Vector2(cos(a2),sin(a2))*rng.randf_range(70.0,200.0),"life":0.7,"max":0.7,"rot":rng.randf()*TAU,"spin":rng.randf_range(-9.0,9.0),"size":rng.randf_range(3.0,7.0),"color":tint})

func _enemy_shoot(enemy: Dictionary,angle: float,speed: float,radius: float,life: float,kind: String="straight",color: Color=Color(0,0,0,0)) -> void:
 if enemy_bullets.size() >= 90:
  return
 var col: Color = color if color.a > 0.0 else ENEMY_TYPES[enemy.kind].color
 var bullet: Dictionary = {
  "pos":enemy.pos,
  "vel":Vector2(cos(angle),sin(angle))*speed,
  "life":life,
  "radius":radius,
  "kind":kind,
  "color":col,
  "age":0.0,
  "steer_rate":0.0,
  "aim_player":false,
  "telegraph":0.0,
  "telegraph_dir":Vector2(cos(angle),sin(angle)),
  "exploded":false
 }
 if kind == "curved":
  bullet["steer_rate"] = 1.4
  bullet["aim_player"] = true
 elif kind == "homing_weak":
  bullet["steer_rate"] = 0.9
  bullet["aim_player"] = true
 elif kind == "laser":
  bullet["telegraph"] = 0.25
  bullet["vel"] = Vector2.ZERO
 elif kind == "bomb":
  bullet["vel"] = bullet["vel"] * 0.55
 enemy_bullets.append(bullet)


func _explode_bomb(bullet: Dictionary) -> void:
 var center: Vector2 = bullet.pos
 var color: Color = bullet.color
 _shockwave(center,color,130.0)
 _burst(center,color,20,320.0,0.5,3.8)
 screen_shake = maxf(screen_shake,8.0)
 if player.distance_to(center) < 130.0 and invulnerable <= 0.0:
  if shield:
   shield = false
   invulnerable = 0.7
   _shockwave(player,CYAN,85)
   _burst(player,CYAN,20,300.0,0.45)
  else:
   _hurt_player()

func _process(delta: float) -> void:
 _refresh_ui()
 if is_instance_valid(dash_ui_button):
  dash_ui_button.text=_loc("شتاب\nآماده" if dash_cooldown<=0.01 else "شارژ\n%s" % _fa_decimal(dash_cooldown),"DASH\nREADY" if dash_cooldown<=0.01 else "RECHARGE\n%.1fs" % dash_cooldown)
 if is_instance_valid(nova_button):
  var nova_ready := nova_charge>=99.5
  nova_button.disabled=not nova_ready
  nova_button.mouse_filter=Control.MOUSE_FILTER_STOP if nova_ready else Control.MOUSE_FILTER_IGNORE
  nova_button.text=_loc("نوا\nآماده" if nova_ready else "نوا\n%s" % _fa_number(int(nova_charge)),"NOVA\nREADY" if nova_ready else "NOVA\n%d" % int(nova_charge))
 var frame_dt := minf(delta,0.033)
 var dt := frame_dt
 # Hit-stop uses unscaled frame time so its timer can always expire.
 var hitstopped := hitstop_time > 0.0
 if hitstopped:
  hitstop_time = maxf(0.0,hitstop_time-frame_dt)
  dt = 0.0
 # Time punch scales the complete simulation clock, including effective_dt.
 if time_punch > 0.0:
  time_punch = maxf(0.0,time_punch-delta)
  dt *= 0.35
 chromatic_aberration = maxf(0.0,chromatic_aberration-delta*6.0)
 nova_blast = maxf(0.0, nova_blast-delta)
 touch_ripple_time=maxf(0.0,touch_ripple_time-dt)
 ground_scroll += (128.0 + velocity.length()*0.08) * dt
 for star in stars:
  star.pos.y = fposmod(star.pos.y+86.0*star.speed*dt,viewport_size.y)
 for layer in nebula_layers:
  layer.pos.y = fposmod(layer.pos.y+layer.speed*dt, viewport_size.y+layer.radius)
 for cloud in clouds:
  cloud.pos.y = fposmod(cloud.pos.y+float(cloud.speed)*1.85*dt, viewport_size.y+float(cloud.h))
  cloud.pos.x = fposmod(cloud.pos.x+float(cloud.drift)*dt, viewport_size.x+float(cloud.w))
 if state=="stage_clear":
  flash_time=maxf(0.0,flash_time-dt)
  screen_shake=maxf(0.0,screen_shake-44.0*dt)
  victory_fly_time += dt
  if victory_fly_time < 0.95:
   player.y -= maxf(760.0,viewport_size.y*1.8)*dt
   aim_angle = -PI/2
   if rng.randf()<0.35:_burst(player,_ship().primary,2,85,0.22,3.0)
  queue_redraw()
  return
 if state!="play" or paused or tutorial_active:
  flash_time=maxf(0.0,flash_time-dt)
  screen_shake=maxf(0.0,screen_shake-44.0*dt)
  queue_redraw()
  return
 elapsed+=dt
 total_playtime+=dt
 best_stage=maxi(best_stage,stage)
 save_timer+=dt
 if save_timer>=12.0:
  save_timer=0.0
  _save()
 var effective_dt:=dt*(0.5 if slow_time>0 else 1.0)
 world_time+=effective_dt
 _update_stage_director(effective_dt)
 previous_player=player
 var movement:=drag_delta*steer_sensitivity
 drag_delta=Vector2.ZERO
 if movement.length()<1.25:
  movement=Vector2.ZERO
 elif movement.length()>220.0:
  movement=movement.normalized()*220.0
 var follow := 22.0*dt if movement.length_squared()>1.0 else 12.0*dt
 steer_smoothed = steer_smoothed.lerp(movement, minf(1.0, follow))
 player += steer_smoothed
 var keyboard:=Vector2(int(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-int(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),int(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))-int(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)))
 if keyboard.length()>0:
  player+=keyboard.normalized()*480.0*dt
 if dash_requested:
  dash_requested=false
  _trigger_dash()
 if dash_time>0.0:
  player+=dash_direction*1080.0*dt
  dash_time-=dt
  if rng.randf()<0.18:
   _burst(player,_ship().primary,2,60,0.28,4.2)
 var margin:=float(_ship().size+6)
 player.x=clampf(player.x,margin,viewport_size.x-margin)
 player.y=clampf(player.y,margin+40.0,viewport_size.y-margin)
 velocity=(player-previous_player)/maxf(0.001,dt)
 var desired_angle: float=-PI/2
 var target_bank:=clampf(velocity.x/320.0,-1.0,1.0)
 bank+=(target_bank-bank)*minf(1.0,10.0*dt)
 muzzle_flash_time=maxf(0.0,muzzle_flash_time-dt)
 if rng.randf()<0.22:
  var exhaust := Vector2(cos(aim_angle),sin(aim_angle))
  particles.append({"pos":player-exhaust*float(_ship().size)*0.85,"vel":-exhaust*rng.randf_range(30.0,80.0),"life":0.22,"max":0.22,"color":_ship().primary,"size":rng.randf_range(2.0,3.6)})
 var target: Variant = _nearest_enemy()
 if target!=null:
  desired_angle=(target.pos-player).angle()
 aim_angle+=wrapf(desired_angle-aim_angle,-PI,PI)*minf(1.0,14.0*dt if target!=null else 8.0*dt)
 if velocity.length()>55.0 or dash_time>0:
  if trails.size()<28:trails.append({"pos":player,"time":0.18,"max":0.18,"dash":dash_time>0})
 for trail in trails:
  trail.time-=dt
 trails=trails.filter(func(item):return item.time>0)
 dash_cooldown=maxf(0.0,dash_cooldown-dt)
 graze_lock=maxf(0.0,graze_lock-dt)
 invulnerable=maxf(0.0,invulnerable-dt)
 overdrive_time=maxf(0.0,overdrive_time-dt)
 magnet_time=maxf(0.0,magnet_time-dt)
 slow_time=maxf(0.0,slow_time-dt)
 combo_time=maxf(0.0,combo_time-dt)
 flash_time=maxf(0.0,flash_time-dt)
 screen_shake=maxf(0.0,screen_shake-44.0*dt)
 fire_cooldown-=dt
 if fire_cooldown<=0.0:
  _fire_weapons()
 targeting_time=maxf(0.0,targeting_time-dt)
 wingman_time=maxf(0.0,wingman_time-dt)
 if wingman_time>0.0:
  wingman_fire_cd-=dt
  if wingman_fire_cd<=0.0:
   var escort_target: Variant = _nearest_enemy()
   if escort_target!=null:
    var escort_pos := player+Vector2(-46.0,20.0+sin(world_time*3.8)*10.0)
    var escort_direction: Vector2 = (escort_target.pos-escort_pos).normalized()
    _add_player_bullet(escort_pos+escort_direction*10.0,escort_direction,0,true,3.2)
    wingman_fire_cd=0.38
 rank_flash=maxf(0.0,rank_flash-dt)
 drone_spin+=dt*(2.1+float(weapon_rank)*0.12)
 if weapon_rank>=4:
  rank_missile_cd-=dt
  if rank_missile_cd<=0.0:
   rank_missile_cd=0.42
   var missile_target: Variant=_nearest_enemy()
   if missile_target!=null:
    var missile_side:=1.0 if int(world_time*2.0)%2==0 else -1.0
    var missile_pos:=player+Vector2(missile_side*30.0,10.0)
    var missile_dir:Vector2=(missile_target.pos-missile_pos).normalized()
    _add_player_bullet(missile_pos,missile_dir,0,true,3.6)
 if weapon_rank>=3:
  drone_fire_cd-=dt
  if drone_fire_cd<=0.0:
   drone_fire_cd=0.22 if weapon_rank>=5 else 0.34
   var drone_target: Variant=_nearest_enemy()
   if drone_target!=null:
    for drone_i in range(2):
     var drone_ang:=drone_spin+float(drone_i)*PI
     var drone_pos:=player+Vector2(cos(drone_ang)*18.0+(-36.0 if drone_i==0 else 36.0),16.0+sin(drone_ang)*8.0)
     var drone_dir:Vector2=(drone_target.pos-drone_pos).normalized()
     _add_player_bullet(drone_pos+drone_dir*6.0,drone_dir,0,weapon_rank>=4,2.8)
 if hp<=1 and rng.randf()<0.45:
  particles.append({"pos":player+Vector2(rng.randf_range(-6,6),-4),"vel":Vector2(rng.randf_range(-18,18),rng.randf_range(-50,-16)),"life":0.55,"max":0.55,"color":Color(0.35,0.36,0.4,0.8),"size":rng.randf_range(4.0,7.0)})
 for coin in coins:
  coin.life=float(coin.life)-dt
  coin.spin=float(coin.spin)+dt*6.0
  var pull:Vector2=player-coin.pos
  var coin_dist:=pull.length()
  var magnet_range:float=(250.0 if magnet_time>0.0 else 150.0)*float(_ship().get("_upgrade_magnet",1.0))
  if coin_dist<magnet_range and coin_dist>1.0:
   coin.vel=(coin.vel as Vector2).lerp(pull.normalized()*560.0,minf(1.0,7.0*dt))
  else:
   coin.vel=(coin.vel as Vector2).lerp(Vector2(0,80.0),minf(1.0,1.6*dt))
  coin.pos+=coin.vel*dt
  if player.distance_to(coin.pos)<26.0:
   coin.life=0.0
   score+=12*combo
   _gain_credits(2)
   if not suppress_nova_gain:
    nova_charge=minf(100.0,nova_charge+0.55)
 for chunk in debris:
  chunk.pos+=chunk.vel*dt
  chunk.vel=(chunk.vel as Vector2)*pow(0.18,dt)
  chunk.rot=float(chunk.rot)+float(chunk.spin)*dt
  chunk.life=float(chunk.life)-dt
 var living:=enemies.filter(func(enemy):return not enemy.dead and not (enemy.kind=="boss" and enemy.boss_dying))
 for bullet in bullets:
  if bullet.homing and not living.is_empty():
   var nearest: Dictionary=living[0]
   for enemy in living:
    if (enemy.pos-bullet.pos).length_squared()<(nearest.pos-bullet.pos).length_squared():
     nearest=enemy
   var desired: Vector2=(nearest.pos-bullet.pos).normalized()*bullet.speed
   bullet.vel+=(desired-bullet.vel)*minf(1.0,8.5*dt)
   if bullet.vel.length_squared()>0:
    bullet.vel=bullet.vel.normalized()*bullet.speed
    bullet.dir=bullet.vel.normalized()
  bullet.pos+=bullet.vel*dt
  bullet.life-=dt
 for enemy in enemies:
  enemy.rot+=effective_dt*2.2
  enemy.flash=maxf(0.0,enemy.flash-dt)
  enemy["formation_rage"] = maxf(0.0,float(enemy.get("formation_rage",0.0))-0.20*effective_dt)
  if enemy.kind=="gunship":enemy.hull_angle=PI/2+sin(world_time*1.1+enemy.phase)*0.22
  elif enemy.kind=="boss" and enemy.hp<enemy.max_hp*0.5 and rng.randf()<0.35:
   var side:=rng.randi_range(0,1)*2-1
   var smoke_pos:Vector2=enemy.pos+Vector2(side*enemy.r*0.85,-enemy.r*0.45)
   particles.append({"pos":smoke_pos,"vel":Vector2(rng.randf_range(-22,22),rng.randf_range(-65,-25)),"life":0.55,"max":0.55,"color":Color("#5F5569") if rng.randf()<0.7 else Color("#FF7841"),"size":rng.randf_range(3.2,5.5)})
  if enemy.kind == "boss":
   _boss_update(enemy,effective_dt)
   _boss_check_phase(enemy)
  else:
   match enemy.mode:
    "formation_hover":
     var goal: Vector2=enemy.anchor+Vector2(sin(world_time*1.6+enemy.phase)*75.0,cos(world_time*2.1+enemy.phase)*18.0)
     enemy.vel=(goal-enemy.pos)*2.4
     if enemy.vel.length()>enemy.speed*1.4:
      enemy.vel=enemy.vel.normalized()*enemy.speed*1.4
     enemy.pos+=enemy.vel*effective_dt
    "sine_patrol":
     enemy.pos.x+=enemy.dir_x*enemy.speed*0.72*effective_dt
     enemy.pos.y=enemy.base_y+sin(world_time*2.6+enemy.phase)*48.0
     if enemy.pos.x<55:enemy.dir_x=1
     elif enemy.pos.x>viewport_size.x-55:enemy.dir_x=-1
    "strafe_cruiser":
     var gx:=clampf(enemy.anchor.x+sin(world_time*1.1+enemy.phase)*viewport_size.x*0.24,70.0,viewport_size.x-70.0)
     enemy.pos+=(Vector2(gx,enemy.anchor.y)-enemy.pos)*minf(1.0,2.0*effective_dt)
    "swoop_arc":
     var ta: float = world_time*1.35+enemy.phase
     var goal2: Vector2=enemy.anchor+Vector2(sin(ta)*110.0,sin(ta*2.0)*55.0)
     enemy.pos+=(goal2-enemy.pos)*minf(1.0,2.2*effective_dt)
    "formation_leader_sweep":
     var target_y: float = enemy.anchor.y
     if enemy.pos.y < target_y-5.0:
      enemy.pos.y = minf(target_y,enemy.pos.y+enemy.speed*1.2*effective_dt)
     else:
      enemy.pos.y = target_y+sin(world_time*1.4+enemy.phase)*18.0
      enemy.pos.x = clampf(enemy.anchor.x+sin(world_time*0.7+enemy.phase)*viewport_size.x*0.32,enemy.r,viewport_size.x-enemy.r)
    "formation_leader_inward":
     var target_y2: float = enemy.anchor.y
     if enemy.pos.y < target_y2-5.0:
      enemy.pos.y = minf(target_y2,enemy.pos.y+enemy.speed*1.2*effective_dt)
     else:
      enemy.pos.y = target_y2+sin(world_time*1.4+enemy.phase)*18.0
      enemy.pos.x += float(enemy.dir_x)*enemy.speed*0.75*effective_dt
      if enemy.dir_x > 0 and enemy.pos.x > viewport_size.x*0.78:
       enemy.dir_x = -1
      elif enemy.dir_x < 0 and enemy.pos.x < viewport_size.x*0.22:
       enemy.dir_x = 1
    "formation_member":
     var leader: Variant = _find_enemy_by_uid(int(enemy.get("formation_leader_uid",-1)))
     if leader != null:
      var formation_offset: Vector2 = enemy.get("formation_offset",Vector2.ZERO)
      var formation_target: Vector2 = leader.pos+formation_offset
      enemy.pos += (formation_target-enemy.pos)*minf(1.0,6.0*effective_dt)
     else:
      enemy.mode = "formation_breakaway"
      var break_dir := Vector2(float(enemy.get("dir_x",1))*0.72,1.0).normalized()
      enemy.vel = break_dir*maxf(110.0,enemy.speed*0.9)
      enemy["formation_rage"] = maxf(float(enemy.get("formation_rage",0.0)),0.25)
    "formation_breakaway":
     enemy.pos += enemy.vel*effective_dt
     enemy.vel = enemy.vel.lerp(Vector2(enemy.vel.x*0.45,enemy.speed*0.65),minf(1.0,1.8*effective_dt))
    "boss_cruiser":
     var gy:=minf(155.0,viewport_size.y*0.23)
     if enemy.pos.y<gy:enemy.pos.y+=75.0*effective_dt
     else:enemy.pos.x=viewport_size.x*0.5+sin(world_time*0.9)*viewport_size.x*0.30
    "kamikaze_dive":
     var dive_direction: Vector2 = (player-enemy.pos).normalized()
     enemy.vel = enemy.vel.lerp(dive_direction*enemy.speed*1.4,minf(1.0,4.0*effective_dt))
     enemy.pos += enemy.vel*effective_dt
  var toward: Vector2 = player-enemy.pos
  if toward.length()>1.0:enemy.aim=toward.angle()
  if enemy.kind == "boss":
   _boss_attack(enemy,effective_dt)
  else:
   var rage_multiplier: float = 1.0+minf(1.0,float(enemy.get("formation_rage",0.0)))
   enemy.shoot_cd -= effective_dt*rage_multiplier
   if enemy.shoot_cd<=0.0 and enemy.pos.y>20.0:
    var muzzle:Vector2=enemy.pos+Vector2(cos(enemy.aim),sin(enemy.aim))*(enemy.r*0.95)
    _burst(muzzle,ENEMY_TYPES[enemy.kind].color,3,95,0.14,2.2)
    match enemy.kind:
     "gunship":
      enemy.shoot_cd=2.1
      for angle_offset in [-0.16,0.16]:
       _enemy_shoot(enemy,enemy.aim+angle_offset,205.0,6.0,4.0,"straight")
      if rng.randf() < 0.35:
       _enemy_shoot(enemy,enemy.aim,130.0,9.0,3.2,"bomb",Color("#FF7040"))
     "swarmer":
      enemy.shoot_cd=rng.randf_range(1.4,2.0)
      _enemy_shoot(enemy,enemy.aim,240.0,4.0,3.0,"curved",Color8(200,120,255))
     "sniper":
      enemy.shoot_cd=rng.randf_range(3.0,3.8)
      _enemy_shoot(enemy,enemy.aim,900.0,5.5,0.9,"laser",Color("#7DFF8E"))
     "interceptor":
      enemy.shoot_cd=rng.randf_range(1.8,2.6)
      _enemy_shoot(enemy,enemy.aim,220.0,4.5,3.5,"wave",Color8(255,215,60))
     "kamikaze":
      enemy.shoot_cd=999.0
     "shielder":
      enemy.shoot_cd=rng.randf_range(1.5,2.2)
      _enemy_shoot(enemy,enemy.aim,200.0,5.0,3.5,"homing_weak",Color8(80,220,255))
     "splitter":
      enemy.shoot_cd=rng.randf_range(2.0,2.8)
      _enemy_shoot(enemy,enemy.aim,210.0,5.0,3.0,"straight",Color8(255,150,220))
     _:
      enemy.shoot_cd=rng.randf_range(2.3,3.6)
      _enemy_shoot(enemy,enemy.aim,190.0,5.0,4.0,"straight")
 for bullet in enemy_bullets:
  bullet.age = float(bullet.get("age",0.0)) + effective_dt
  var bullet_kind: String = str(bullet.get("kind","straight"))
  if bullet_kind == "laser":
   if float(bullet.get("telegraph",0.0)) > 0.0:
    bullet.telegraph = maxf(0.0,float(bullet.telegraph)-effective_dt)
    if bullet.telegraph <= 0.0:
     bullet.vel = bullet.get("telegraph_dir",Vector2.DOWN).normalized()*900.0
   bullet.pos += bullet.vel*effective_dt
   bullet.life -= effective_dt
   if bullet.telegraph <= 0.0 and player.distance_to(bullet.pos) < bullet.radius+13.0:
    bullet.life = 0.0
    if invulnerable <= 0.0:
     if shield:
      shield = false
      invulnerable = 0.7
      _shockwave(player,CYAN,85)
      _burst(player,CYAN,28,380,0.6)
     else:
      _hurt_player()
   continue
  if bool(bullet.get("aim_player",false)) and float(bullet.get("steer_rate",0.0)) > 0.0:
   var current_speed: float = bullet.vel.length()
   var desired_velocity: Vector2 = (player-bullet.pos).normalized()*current_speed
   bullet.vel = bullet.vel.lerp(desired_velocity,minf(1.0,float(bullet.steer_rate)*effective_dt))
   if bullet.vel.length_squared() > 0.001:
    bullet.vel = bullet.vel.normalized()*current_speed
  if bullet_kind == "wave" and bullet.vel.length_squared() > 0.001:
   var perpendicular: Vector2 = Vector2(-bullet.vel.y,bullet.vel.x).normalized()
   bullet.pos += perpendicular*sin(bullet.age*10.0)*85.0*effective_dt
  bullet.pos += bullet.vel*effective_dt
  bullet.life -= effective_dt
  if bullet_kind == "bomb" and bullet.life <= 0.0 and not bool(bullet.get("exploded",false)):
   bullet.exploded = true
   _explode_bomb(bullet)
   continue
  if player.distance_to(bullet.pos) < bullet.radius+13.0:
   bullet.life = 0.0
   if invulnerable <= 0.0:
    if shield:
     shield = false
     invulnerable = 0.7
     _shockwave(player,CYAN,85)
     _burst(player,CYAN,28,380,0.6)
    else:
     _hurt_player()
 for bullet in bullets:
  if bullet.life<=0.0:continue
  for enemy in enemies:
   if enemy.dead or bullet.hits.has(enemy.uid):continue
   var hit_radius:float=enemy.r+bullet.radius+3.0
   if bullet.pos.distance_squared_to(enemy.pos)<hit_radius*hit_radius:
    bullet.hits.append(enemy.uid)
    if enemy.kind == "boss" and (enemy.boss_invuln > 0.0 or enemy.boss_dying):
     if bullet.pierce > 0:
      bullet.pierce -= 1
     else:
      bullet.life = 0.0
      break
     continue
    var damage_to_hull: float = bullet.damage
    if enemy.kind == "shielder" and float(enemy.get("shield_hp",0.0)) > 0.0:
     var absorbed: float = minf(float(enemy.shield_hp),damage_to_hull)
     enemy.shield_hp = maxf(0.0,float(enemy.shield_hp)-absorbed)
     damage_to_hull -= absorbed
     _shockwave(bullet.pos,Color8(80,220,255),40.0)
    if damage_to_hull > 0.001:
     enemy.hp -= damage_to_hull
    enemy.flash=0.08
    _burst(bullet.pos,bullet.color,4,190,0.25,2.2)
    _spawn_sparks(bullet.pos,bullet.color,-bullet.vel,5)
    if enemy.kind in ["gunship","sniper"] or bullet.damage>1.5:
     _impact(-bullet.vel,5.0,0.02)
    if bullet.pierce>0:bullet.pierce-=1
    else:bullet.life=0.0
    if enemy.hp<=0.0:
     if enemy.kind == "boss":
      if not enemy.boss_dying:
       _boss_start_death(enemy)
     else:
      _kill_enemy(enemy)
    elif sound_bank!=null:sound_bank.play_sfx("hit")
    if bullet.life<=0.0:break
 for enemy in enemies:
  if enemy.dead or player.distance_to(enemy.pos)>enemy.r+15.0:continue
  if enemy.kind == "boss":
   if enemy.boss_invuln > 0.0 or enemy.boss_dying or dash_time > 0.0:
    continue
   if invulnerable <= 0.0:
    if shield:
     shield = false
     invulnerable = 0.7
     if sound_bank != null:sound_bank.play_sfx("powerup")
     _shockwave(player,CYAN,85)
     _burst(player,CYAN,20,300.0,0.45)
    else:
     _hurt_player()
   continue
  if dash_time>0.0:_kill_enemy(enemy)
  elif invulnerable<=0.0:
   if shield:
    shield=false
    invulnerable=0.7
    if sound_bank!=null:sound_bank.play_sfx("powerup")
    _shockwave(player,CYAN,85)
    _kill_enemy(enemy)
   else:
    _hurt_player()
    _kill_enemy(enemy,false)
 for item in powerups:
  item.time-=dt
  item.pos+=item.vel*dt
  var toward_player:Vector2=player-item.pos
  var distance:=toward_player.length()
  var magnet_range: float = (220.0 if magnet_time>0 else 130.0) * float(_ship().get("_upgrade_magnet",1.0))
  if distance<magnet_range and distance>1.0:
   item.pos+=toward_player.normalized()*340.0*dt
   distance=player.distance_to(item.pos)
  if distance<34.0:
   item.time=0.0
   var kind:String=item.kind
   if sound_bank!=null:sound_bank.play_sfx("powerup")
   _popup(player+Vector2(0,-28),_powerup_label(kind),POWERUPS[kind].color)
   _shockwave(player,POWERUPS[kind].color,95)
   _burst(player,POWERUPS[kind].color,28,360,0.6)
   powerups_collected+=1
   current_run_powerups+=1
   total_powerups+=1
   match kind:
    "rank":
     if weapon_rank<5:
      weapon_rank+=1
      rank_flash=0.45
      _popup(player+Vector2(0,-46),_loc("سلاح %s" % _fa_number(weapon_rank),"WEAPON %d" % weapon_rank),GOLD)
     else:
      _gain_credits(40)
      score+=120
    "shield":shield=true
    "overdrive":overdrive_time=10.0
    "morph":_cycle_unlocked_ship()
    "repair":hp=mini(max_hp,hp+1)
    "nuke":
     flash_time=0.42
     screen_shake=26.0
     for enemy in enemies:
      if enemy.dead:continue
      if enemy.kind == "boss":
       if enemy.boss_dying or enemy.boss_invuln > 0.0:continue
       enemy.hp -= float(enemy.max_hp)*0.25
       if enemy.hp <= 0.0:
        _boss_start_death(enemy)
       else:
        _boss_check_phase(enemy)
      else:
       _kill_enemy(enemy,false)
    "magnet":magnet_time=8.0
    "slow":slow_time=6.0
    "targeting":targeting_time=12.0
    "wingman":
     wingman_time=16.0
     wingman_fire_cd=0.0
   _check_achievements()
 for particle in particles:
  particle.pos+=particle.vel*dt
  particle.vel*=pow(0.1,dt)
  particle.life-=dt
 for wave in shockwaves:
  wave.time-=dt
  wave.radius=10.0+(wave.max_radius-10.0)*(1.0-maxf(0.0,wave.time/wave.max))
 for popup in popups:
  popup.time-=dt
  popup.pos.y-=38.0*dt
 for bullet in enemy_bullets:
  _try_graze(bullet)
 coins=coins.filter(func(item):return item.life>0 and item.pos.y<viewport_size.y+40)
 debris=debris.filter(func(item):return item.life>0)
 if debris.size()>80:debris=debris.slice(debris.size()-80)
 bullets=bullets.filter(func(item):return item.life>0 and item.pos.x>-70 and item.pos.x<viewport_size.x+70 and item.pos.y>-70 and item.pos.y<viewport_size.y+70)
 enemy_bullets=enemy_bullets.filter(func(item):return item.life>0 and item.pos.x>-70 and item.pos.x<viewport_size.x+70 and item.pos.y>-70 and item.pos.y<viewport_size.y+70)
 enemies=enemies.filter(func(item):return not item.dead)
 particles=particles.filter(func(item):return item.life>0)
 if particles.size()>220:particles=particles.slice(particles.size()-220)
 shockwaves=shockwaves.filter(func(item):return item.time>0)
 popups=popups.filter(func(item):return item.time>0)
 powerups=powerups.filter(func(item):return item.time>0 and item.pos.y<viewport_size.y+50)
 queue_redraw()

func _check_ship_unlocks() -> void:
 var changed := false
 for ship in SHIPS:
  # Original V3.5 unlocks ships by reaching their stage; no credits are spent.
  if not unlocked_ships.has(ship.id) and stage>=ship.stage:
   unlocked_ships.append(ship.id)
   _popup(player,"UNLOCKED: "+ship.name+"!",ship.primary)
   changed=true
 if changed:
  _check_achievements()
 _save()

func _equip_ship(id: String) -> void:
 if unlocked_ships.has(id):
  var old_cfg:=_ship()
  selected_ship=id
  if state=="play":
   var new_cfg:=_ship()
   var hp_diff:=int(new_cfg.hp)-int(old_cfg.hp)
   max_hp=int(new_cfg.hp)
   hp=maxi(1,mini(max_hp,hp+maxi(0,hp_diff)))
  if sound_bank!=null:sound_bank.play_sfx("morph")
  _shockwave(player,_ship().primary,120)
  _burst(player,_ship().primary,32,360,0.65)
  _popup(player+Vector2(0,-34),"SHIP: "+_ship().name,_ship().primary)
  _save()

func _cycle_unlocked_ship() -> void:
 if unlocked_ships.size()<2:return
 var index:=unlocked_ships.find(selected_ship)
 _equip_ship(unlocked_ships[(index+1)%unlocked_ships.size()])

func _check_achievements() -> void:
 var checks := {
  "first_blood":total_kills>=1,
  "stage_5":stage>=5 or best_stage>=5,
  "stage_10":stage>=10 or best_stage>=10,
  "combo_10":combo>=10,
  "score_10k":score>=10000,
  "score_50k":score>=50000,
  "boss_slayer":bosses_defeated,
  "all_ships":unlocked_ships.size()>=SHIPS.size(),
  "no_damage":perfect_stages>=1,
  "speed_demon":dash_count>=50,
  "survivor":total_playtime>=1800.0,
  "killer":total_kills>=500,
  "collector":total_powerups>=50,
  "perfectionist":perfect_stages>=5,
  "marathon":total_runs>=20
 }
 for achievement_id in checks:
  if checks[achievement_id] and not achievements.has(achievement_id):
   achievements.append(achievement_id)
   for entry in ACHIEVEMENTS:
    if entry.id==achievement_id:
     if sound_bank!=null:sound_bank.play_sfx("achievement")
     _popup(player,"ACHIEVEMENT: "+entry.name,GOLD)
     credits+=500
     _save()
     break

func _unhandled_input(event: InputEvent) -> void:
 if event is InputEventKey and event.pressed and not event.echo:
  if event.keycode==KEY_ESCAPE or event.keycode==KEY_BACK:
   if state=="play":
    paused=not paused
   elif state=="upgrades":
    state=upgrades_return_state
   elif state!="menu":
    state="menu"
    paused=false
   _refresh_ui(true)
   return
  if event.keycode==KEY_SPACE and state=="play" and not paused and not tutorial_active:
   dash_requested=true
   return
  if event.keycode==KEY_F and state=="play" and not paused and not tutorial_active:
   _trigger_nova()
   return
 if state!="play" or paused or tutorial_active:
  return
 if OS.has_feature("android"):
  if event is InputEventScreenTouch:
   if event.pressed and _is_game_ui_touch(event.position):
    return
   if event.pressed:
    _game_touch_down(event.position,event.index,event.double_tap)
   else:
    _game_touch_up(event.index)
  elif event is InputEventScreenDrag and event.index==drag_id:
   var drag_event := event as InputEventScreenDrag
   var drag_step := drag_event.relative
   if drag_step.length_squared()<=0.0:
    drag_step=drag_event.position-last_drag
   drag_delta+=drag_step
   last_drag=drag_event.position
 else:
  if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
   if event.pressed:
    _game_touch_down(event.position,-2,false)
   else:
    _game_touch_up(-2)
  elif event is InputEventMouseMotion and mouse_drag:
   drag_delta+=event.position-last_drag
   last_drag=event.position

func _is_game_ui_touch(pos: Vector2) -> bool:
 if not is_instance_valid(ui_root):
  return false
 for node in ui_root.find_children("*", "Button", true, false):
  var button := node as Button
  if button != null and button.visible and not button.disabled and button.get_global_rect().has_point(pos):
   return true
 return false

func _game_touch_down(pos: Vector2,id: int,double_tap: bool=false) -> void:
 if id!=-2 and (double_tap or (drag_id!=-1 and drag_id!=id)):
  dash_requested=true
  return
 if drag_id!=-1 and drag_id!=id:
  return
 touch_ripple_pos=pos
 touch_ripple_time=0.18
 drag_id=id
 mouse_drag=id==-2
 last_drag=pos

func _game_touch_up(id: int) -> void:
 if drag_id==id:drag_id=-1
 if id==-2:mouse_drag=false


func _loc(fa_text: String,en_text: String) -> String:
 return fa_text if language=="fa" else en_text

func _fa_number(value: Variant) -> String:
 var result:=str(value)
 var western:="0123456789"
 var persian:="۰۱۲۳۴۵۶۷۸۹"
 for i in range(10):
  result=result.replace(western.substr(i,1),persian.substr(i,1))
 return result

func _fa_decimal(value: float) -> String:
 return _fa_number("%.1f" % value).replace(".", "٫")

func _powerup_label(kind: String) -> String:
 var labels:Dictionary={
  "shield":["سپر محافظ","AEGIS SHIELD"],
  "overdrive":["افزایش قدرت شلیک","WEAPON OVERDRIVE"],
  "morph":["تغییر جنگنده","SHIP MORPH CORE"],
  "repair":["تعمیر بدنه","HULL REPAIR"],
  "nuke":["موج الکترومغناطیسی","EMP NOVA"],
  "magnet":["جذب جایزه‌ها","MAGNET PULSE"],
  "slow":["کندسازی زمان","TIME DILATION"],
  "targeting":["هدف‌گیری هوشمند","SMART TARGETING"],
  "wingman":["جنگندهٔ کمکی","WINGMAN ESCORT"],
  "rank":["ارتقای سلاح","WEAPON RANK"]
 }
 if not labels.has(kind):return kind
 return labels[kind][0] if language=="fa" else labels[kind][1]

func _setup_ui() -> void:
 ui_layer=CanvasLayer.new()
 ui_layer.layer=20
 add_child(ui_layer)
 ui_root=Control.new()
 ui_root.name="MobileUI"
 ui_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 ui_root.mouse_filter=Control.MOUSE_FILTER_PASS
 ui_layer.add_child(ui_root)
 ui_theme=Theme.new()
 var sys_font:=SystemFont.new()
 sys_font.font_names=PackedStringArray(["Noto Naskh Arabic","Noto Sans Arabic","Noto Sans","DejaVu Sans","sans-serif"])
 ui_theme.default_font=sys_font
 hud_font=sys_font
 ui_theme.default_font_size=22
 ui_root.theme=ui_theme
 _set_ui_direction()

func _set_ui_direction() -> void:
 if not is_instance_valid(ui_root):return
 ui_root.layout_direction=Control.LAYOUT_DIRECTION_RTL if language=="fa" else Control.LAYOUT_DIRECTION_LTR

func _ui_signature() -> String:
 return "%s|%s|%s|%s|%s" % [state,str(paused),str(tutorial_active),language,str(victory_fly_time>=0.90)]

func _refresh_ui(force: bool=false) -> void:
 if not is_instance_valid(ui_root):return
 var signature:=_ui_signature()
 if not force and signature==ui_signature:return
 ui_signature=signature
 for child in ui_root.get_children():
  ui_root.remove_child(child)
  child.queue_free()
 dash_ui_button=null
 nova_button=null
 _set_ui_direction()
 match state:
  "menu":_build_menu_ui()
  "stages":_build_stages_ui()
  "hangar":_build_hangar_ui()
  "upgrades":_build_upgrades_ui()
  "settings":_build_settings_ui()
  "help":_build_help_ui()
  "achievements":_build_achievements_ui()
  "over":_build_game_over_ui()
  "stage_clear":
   if victory_fly_time>=0.90:_build_stage_clear_ui()
  "play":
   _build_game_controls_ui()
   if paused:_build_pause_overlay_ui()
   elif tutorial_active:_build_tutorial_overlay_ui()

func _ui_style(accent: Color=Color("#2B78A8"),background: Color=Color("#10233D"),radius: int=18) -> StyleBoxFlat:
 var style:=StyleBoxFlat.new()
 style.bg_color=background
 style.border_color=accent
 style.set_border_width_all(2)
 style.set_corner_radius_all(radius)
 style.content_margin_left=16
 style.content_margin_right=16
 style.content_margin_top=12
 style.content_margin_bottom=12
 return style

func _ui_button(parent: Control,label_text: String,accent: Color=CYAN,height: float=68,action: Callable=Callable(),disabled: bool=false) -> Button:
 var button:=Button.new()
 button.text=label_text
 button.custom_minimum_size=Vector2(0,height)
 button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 button.focus_mode=Control.FOCUS_NONE
 button.disabled=disabled
 button.clip_text=false
 button.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 button.text_direction=Control.TEXT_DIRECTION_AUTO
 button.alignment=HORIZONTAL_ALIGNMENT_CENTER
 button.add_theme_font_size_override("font_size",21)
 button.add_theme_color_override("font_color",Color("#F4F7FF"))
 button.add_theme_color_override("font_hover_color",Color.WHITE)
 button.add_theme_color_override("font_pressed_color",Color.WHITE)
 button.add_theme_color_override("font_disabled_color",Color("#77839A"))
 button.add_theme_stylebox_override("normal",_ui_style(accent,Color("#142844")))
 button.add_theme_stylebox_override("hover",_ui_style(accent.lightened(0.14),Color("#203B5D")))
 button.add_theme_stylebox_override("pressed",_ui_style(accent.darkened(0.14),Color("#0A172C")))
 button.add_theme_stylebox_override("disabled",_ui_style(Color("#3D4658"),Color("#121A29")))
 button.add_theme_stylebox_override("focus",_ui_style(accent,Color("#142844")))
 parent.add_child(button)
 if action.is_valid():
  button.pressed.connect(action)
 return button

func _ui_label(parent: Control,label_text: String,font_size: int=21,color: Color=Color("#ECF4FF"),centered: bool=false) -> Label:
 var label:=Label.new()
 label.text=label_text
 label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER if centered else (HORIZONTAL_ALIGNMENT_RIGHT if language=="fa" else HORIZONTAL_ALIGNMENT_LEFT)
 label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 label.text_direction=Control.TEXT_DIRECTION_AUTO
 label.add_theme_font_size_override("font_size",font_size)
 label.add_theme_color_override("font_color",color)
 label.add_theme_color_override("font_shadow_color",Color(0,0,0,0.45))
 label.add_theme_constant_override("shadow_offset_x",1)
 label.add_theme_constant_override("shadow_offset_y",1)
 parent.add_child(label)
 return label

func _ui_card(parent: Control,accent: Color=Color("#31577D")) -> VBoxContainer:
 var panel:=PanelContainer.new()
 panel.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 panel.add_theme_stylebox_override("panel",_ui_style(accent,Color("#10223B"),18))
 parent.add_child(panel)
 var margins:=MarginContainer.new()
 margins.add_theme_constant_override("margin_left",10)
 margins.add_theme_constant_override("margin_right",10)
 margins.add_theme_constant_override("margin_top",8)
 margins.add_theme_constant_override("margin_bottom",8)
 panel.add_child(margins)
 var body:=VBoxContainer.new()
 body.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 body.add_theme_constant_override("separation",8)
 margins.add_child(body)
 return body

func _ui_screen(title: String,subtitle: String="",show_back: bool=true) -> VBoxContainer:
 var shade:=ColorRect.new()
 shade.color=Color(0.015,0.025,0.055,0.88)
 shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 shade.mouse_filter=Control.MOUSE_FILTER_IGNORE
 ui_root.add_child(shade)
 var margins:=MarginContainer.new()
 margins.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 margins.add_theme_constant_override("margin_left",14)
 margins.add_theme_constant_override("margin_right",14)
 margins.add_theme_constant_override("margin_top",16)
 margins.add_theme_constant_override("margin_bottom",16)
 ui_root.add_child(margins)
 var outer:=PanelContainer.new()
 outer.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 outer.size_flags_vertical=Control.SIZE_EXPAND_FILL
 outer.add_theme_stylebox_override("panel",_ui_style(Color("#285C88"),Color("#08162B"),24))
 margins.add_child(outer)
 var scroll:=ScrollContainer.new()
 scroll.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
 scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
 scroll.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_AUTO
 outer.add_child(scroll)
 var inner:=MarginContainer.new()
 inner.add_theme_constant_override("margin_left",12)
 inner.add_theme_constant_override("margin_right",12)
 inner.add_theme_constant_override("margin_top",12)
 inner.add_theme_constant_override("margin_bottom",12)
 inner.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 scroll.add_child(inner)
 var content:=VBoxContainer.new()
 content.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 content.add_theme_constant_override("separation",14)
 inner.add_child(content)
 if show_back:
  _ui_button(content,_loc("‹  بازگشت","‹  BACK"),Color("#6486AA"),58,Callable(self,"_ui_back"))
 _ui_label(content,title,34,CYAN,true)
 if subtitle!="":_ui_label(content,subtitle,18,Color("#AFC5E3"),true)
 return content

func _ui_back() -> void:
 if state=="settings":
  _save()
  state=settings_return_state
  paused=settings_return_paused
  if state=="play" and not paused and not muted and sound_bank!=null:sound_bank.start_music()
 elif state=="achievements":state=achievements_return_state
 elif state=="upgrades":state=upgrades_return_state
 else:state="menu"
 _refresh_ui(true)
 queue_redraw()

func _build_menu_ui() -> void:
 var margin := MarginContainer.new()
 margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 margin.add_theme_constant_override("margin_left", 14)
 margin.add_theme_constant_override("margin_right", 14)
 margin.add_theme_constant_override("margin_top", int(safe_top) + 8)
 margin.add_theme_constant_override("margin_bottom", int(maxf(12.0, safe_bottom + 10.0)))
 ui_root.add_child(margin)
 var column := VBoxContainer.new()
 column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 column.size_flags_vertical = Control.SIZE_EXPAND_FILL
 column.add_theme_constant_override("separation", 10)
 margin.add_child(column)
 var spacer := Control.new()
 spacer.custom_minimum_size = Vector2(0, 168)
 spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
 spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
 column.add_child(spacer)
 var sheet := PanelContainer.new()
 sheet.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 sheet.add_theme_stylebox_override("panel", _ui_style(Color("#2E86B5"), Color(0.035, 0.07, 0.13, 0.92), 22))
 column.add_child(sheet)
 var inner := MarginContainer.new()
 inner.add_theme_constant_override("margin_left", 12)
 inner.add_theme_constant_override("margin_right", 12)
 inner.add_theme_constant_override("margin_top", 12)
 inner.add_theme_constant_override("margin_bottom", 12)
 sheet.add_child(inner)
 var content := VBoxContainer.new()
 content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 content.add_theme_constant_override("separation", 10)
 inner.add_child(content)
 _ui_label(content, "پرواز", 36, CYAN, true)
 _ui_label(content, _loc("نبرد هوایی واقعی  •  %s مأموریت" % _fa_number(CAMPAIGN_STAGE_COUNT), "REAL SKY COMBAT  •  %d MISSIONS" % CAMPAIGN_STAGE_COUNT), 16, Color("#B7C9DE"), true)
 _ui_label(content, _loc("جنگنده: ", "FIGHTER: ") + str(_ship().name) + "  •  " + _mission_name(selected_stage), 16, _ship().primary, true)
 _ui_button(content, _loc("ادامهٔ پرواز", "CONTINUE"), GREEN, 74, Callable(self, "_ui_start_stage").bind(selected_stage))
 _ui_button(content, _loc("انتخاب مرحله", "MISSION SELECT"), CYAN, 66, Callable(self, "_ui_open_stages"))
 _ui_button(content, _loc("آشیانهٔ هواپیماها", "AIRCRAFT HANGAR"), GOLD, 66, Callable(self, "_ui_open_hangar"))
 _ui_button(content, _loc("فروشگاه ارتقا", "UPGRADE SHOP"), PURPLE, 66, Callable(self, "_ui_open_upgrades"))
 var row := HBoxContainer.new()
 row.add_theme_constant_override("separation", 8)
 content.add_child(row)
 _ui_button(row, _loc("تنظیمات", "SETTINGS"), Color("#7EB6D6"), 62, Callable(self, "_ui_open_settings"))
 _ui_button(row, _loc("آموزش", "SCHOOL"), Color("#E2B34A"), 62, Callable(self, "_ui_open_help"))
 _ui_button(row, _loc("دستاورد", "MEDALS"), Color("#F0C9C9"), 62, Callable(self, "_ui_open_achievements"))

func _ui_open_stages() -> void:
 state="stages"
 _refresh_ui(true)

func _ui_open_hangar() -> void:
 state="hangar"
 _refresh_ui(true)


func _ui_open_upgrades() -> void:
 upgrades_return_state = state
 state = "upgrades"
 _refresh_ui(true)

func _ui_open_settings() -> void:
 settings_return_state=state
 settings_return_paused=paused
 _save()
 state="settings"
 _refresh_ui(true)

func _ui_open_help() -> void:
 state="help"
 _refresh_ui(true)

func _ui_open_achievements() -> void:
 achievements_return_state="menu"
 state="achievements"
 _refresh_ui(true)

func _ui_start_stage(number: int) -> void:
 if number<=max_unlocked_stage and number<=CAMPAIGN_STAGE_COUNT:
  selected_stage=number
  _start_run(number)
  _refresh_ui(true)

func _build_stages_ui() -> void:
 var content := _ui_screen(
  _loc("انتخاب مرحله","MISSION SELECT"),
  _loc("با تکمیل هر مرحله، مرحلهٔ بعدی باز می‌شود.","COMPLETE A MISSION TO UNLOCK THE NEXT.")
 )
 var progress := _ui_card(content,GOLD)
 _ui_label(
  progress,
  _loc("%s از %s مرحله باز شده" % [_fa_number(max_unlocked_stage),_fa_number(CAMPAIGN_STAGE_COUNT)],
   "%d / %d MISSIONS UNLOCKED" % [max_unlocked_stage,CAMPAIGN_STAGE_COUNT]),
  20,GOLD,true
 )
 var grid := GridContainer.new()
 grid.columns = 2 if viewport_size.y >= viewport_size.x else 4
 grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 grid.add_theme_constant_override("h_separation",10)
 grid.add_theme_constant_override("v_separation",10)
 content.add_child(grid)
 for i in range(STAGE_TILE_COUNT):
  _build_stage_card(grid,i + 1)


func _build_stage_card(parent: Control,number: int) -> void:
 var available := number <= max_unlocked_stage and number <= CAMPAIGN_STAGE_COUNT
 var complete := number < max_unlocked_stage or (number == CAMPAIGN_STAGE_COUNT and campaign_complete)
 var is_next := number == max_unlocked_stage and not complete
 var has_boss := _mission_boss(number)
 var reward := _mission_reward(number)
 var theme_idx := int(_mission_data(number).get("theme",(number - 1) % 4))
 var theme_color: Color = _mission_theme_color(theme_idx)
 var mission_title := _mission_name(number)
 var accent: Color = GREEN if complete else (CYAN if available else Color("#59657B"))

 var card := PanelContainer.new()
 card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 card.custom_minimum_size = Vector2(0,188)
 var sb := _ui_style(accent,Color("#10233D"),16)
 if is_next:
  sb.set_border_width_all(3)
  sb.border_color = GOLD
  sb.bg_color = Color("#1B2A46")
 card.add_theme_stylebox_override("panel",sb)
 parent.add_child(card)

 var margin := MarginContainer.new()
 margin.add_theme_constant_override("margin_left",10)
 margin.add_theme_constant_override("margin_right",10)
 margin.add_theme_constant_override("margin_top",10)
 margin.add_theme_constant_override("margin_bottom",10)
 card.add_child(margin)

 var body := VBoxContainer.new()
 body.add_theme_constant_override("separation",6)
 margin.add_child(body)

 var header := HBoxContainer.new()
 header.add_theme_constant_override("separation",8)
 body.add_child(header)
 var num_lbl := Label.new()
 num_lbl.text = _fa_number(number) if language == "fa" else str(number)
 num_lbl.add_theme_font_size_override("font_size",30)
 num_lbl.add_theme_color_override("font_color",accent)
 header.add_child(num_lbl)
 var theme_bar := ColorRect.new()
 theme_bar.color = theme_color
 theme_bar.custom_minimum_size = Vector2(8,30)
 header.add_child(theme_bar)

 var name_lbl := Label.new()
 name_lbl.text = mission_title
 name_lbl.add_theme_font_size_override("font_size",15)
 name_lbl.add_theme_color_override("font_color",Color("#ECF4FF"))
 name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 body.add_child(name_lbl)

 var enemies_str := ""
 for enemy_kind in _mission_enemies(number):
  enemies_str += _enemy_icon(str(enemy_kind)) + " "
 var enemies_lbl := Label.new()
 enemies_lbl.text = enemies_str.strip_edges()
 enemies_lbl.add_theme_font_size_override("font_size",16)
 enemies_lbl.add_theme_color_override("font_color",Color("#AFC5E3"))
 body.add_child(enemies_lbl)

 var foot := HBoxContainer.new()
 foot.add_theme_constant_override("separation",8)
 body.add_child(foot)
 if has_boss:
  var boss_lbl := Label.new()
  boss_lbl.text = "☠ BOSS"
  boss_lbl.add_theme_font_size_override("font_size",13)
  boss_lbl.add_theme_color_override("font_color",Color("#FF6E8A"))
  foot.add_child(boss_lbl)
 var reward_lbl := Label.new()
 reward_lbl.text = "%s CR" % _fa_number(reward) if language == "fa" else "%d CR" % reward
 reward_lbl.add_theme_font_size_override("font_size",13)
 reward_lbl.add_theme_color_override("font_color",GOLD)
 foot.add_child(reward_lbl)

 var status_lbl := Label.new()
 if complete:
  status_lbl.text = _loc("✓ تکمیل‌شده","✓ CLEARED")
  status_lbl.add_theme_color_override("font_color",GREEN)
 elif is_next:
  status_lbl.text = _loc("★ بعدی","★ NEXT")
  status_lbl.add_theme_color_override("font_color",GOLD)
 elif available:
  status_lbl.text = _loc("آماده","READY")
  status_lbl.add_theme_color_override("font_color",accent)
 else:
  status_lbl.text = _loc("🔒 قفل","🔒 LOCKED")
  status_lbl.add_theme_color_override("font_color",Color("#77839A"))
 status_lbl.add_theme_font_size_override("font_size",13)
 body.add_child(status_lbl)

 var best_score := int(best_per_stage.get(str(number),0))
 if best_score > 0:
  var best_lbl := Label.new()
  best_lbl.text = _loc("بهترین: %s" % _fa_number(best_score),"BEST: %d" % best_score)
  best_lbl.add_theme_font_size_override("font_size",12)
  best_lbl.add_theme_color_override("font_color",Color("#88D9FF"))
  body.add_child(best_lbl)

 # Overlay button preserves the card layout while making the whole card tappable.
 var tap_button := Button.new()
 tap_button.flat = true
 tap_button.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 tap_button.focus_mode = Control.FOCUS_NONE
 tap_button.disabled = not available
 tap_button.mouse_filter = Control.MOUSE_FILTER_STOP
 tap_button.add_theme_stylebox_override("normal",StyleBoxEmpty.new())
 tap_button.add_theme_stylebox_override("hover",StyleBoxEmpty.new())
 tap_button.add_theme_stylebox_override("pressed",StyleBoxEmpty.new())
 tap_button.add_theme_stylebox_override("disabled",StyleBoxEmpty.new())
 tap_button.pressed.connect(Callable(self,"_ui_start_stage").bind(number))
 card.add_child(tap_button)


func _ui_select_ship(id: String) -> void:
 var spec: Variant = _ship_by_id(id)
 if not spec is Dictionary:
  return
 if unlocked_ships.has(id):
  _equip_ship(id)
 elif int(spec.cost) > 0 and credits >= int(spec.cost):
  credits -= int(spec.cost)
  unlocked_ships.append(id)
  _equip_ship(id)
  _popup(player, _loc("خریداری شد", "AIRCRAFT PURCHASED"), spec.primary)
 _save()
 _refresh_ui(true)

func _ship_description(id: String) -> String:
 var descriptions:Dictionary={
  "viper":["شلیک دوتایی متعادل","Balanced twin fire"],
  "interceptor":["شلیک سه‌جهته و شتاب سریع","Three-way spread and quick dash"],
  "valkyrie":["موشک‌های خودهدایت‌شونده","Homing missiles"],
  "phantom":["شلیک نفوذکننده","Piercing shots"],
  "titan":["زره سنگین و شلیک پنج‌گانه","Heavy armor and five-way fire"],
  "raptor":["شلیک سه‌مسیرهٔ سریع","Fast three-lane volley"],
  "nova":["پالس پرقدرت نفوذکننده","High-power piercing pulse"],
  "oracle":["موشک‌های جست‌وجوگر","Autonomous seeker missiles"]
 }
 if not descriptions.has(id):return ""
 return descriptions[id][0] if language=="fa" else descriptions[id][1]

func _build_hangar_ui() -> void:
 var content:=_ui_screen(_loc("آشیانهٔ هواپیماها","AIRCRAFT HANGAR"),_loc("برای انتخاب جنگنده، کارت آن را لمس کنید.","TAP AN AIRCRAFT CARD TO EQUIP IT."))
 var balance:=_ui_card(content,GOLD)
 _ui_label(balance,_loc("اعتبار: %s" % _fa_number(credits),"CREDITS: %d" % credits),20,GOLD,true)
 var grid:=GridContainer.new()
 grid.columns=2 if viewport_size.y>=viewport_size.x else 4
 grid.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 grid.add_theme_constant_override("h_separation",10)
 grid.add_theme_constant_override("v_separation",10)
 content.add_child(grid)
 for ship in SHIPS:
  var unlocked: bool = unlocked_ships.has(str(ship.id))
  var selected: bool = selected_ship==str(ship.id)
  var can_buy := (not unlocked) and int(ship.cost)>0 and credits>=int(ship.cost)
  var status:=_loc("انتخاب شده","EQUIPPED") if selected else (_loc("در دسترس","UNLOCKED") if unlocked else (_loc("خرید: %s اعتبار" % _fa_number(ship.cost),"BUY  %d CREDITS" % ship.cost) if can_buy else _loc("مرحلهٔ %s یا %s اعتبار" % [_fa_number(ship.stage),_fa_number(ship.cost)],"MISSION %d OR %d CREDITS" % [ship.stage,ship.cost])))
  var caption:=str(ship.name)+"\n"+_loc("زره %s  •  قدرت %s٪" % [_fa_number(ship.hp),_fa_number(int(ship.damage*100))],"ARMOR %d  •  DAMAGE %d%%" % [ship.hp,int(ship.damage*100)])+"\n"+_ship_description(str(ship.id))+"\n"+status
  _ui_button(grid,caption,ship.primary if unlocked or can_buy else Color("#65738A"),168,Callable(self,"_ui_select_ship").bind(str(ship.id)),not unlocked and not can_buy)

func _ui_set_language(value: String) -> void:
 language=value if value in ["fa","en"] else "fa"
 _save()
 _refresh_ui(true)

func _ui_toggle_mute() -> void:
 muted=not muted
 _sync_audio()
 if not muted and state=="play" and not paused and sound_bank!=null:sound_bank.start_music()
 _save()
 _refresh_ui(true)

func _ui_set_sfx(value: float) -> void:
 sfx_volume=clampf(value,0.0,1.0)
 _sync_audio()

func _ui_set_music(value: float) -> void:
 music_volume=clampf(value,0.0,1.0)
 _sync_audio()

func _ui_set_difficulty(value: String) -> void:
 if DIFFICULTIES.has(value):
  difficulty=value
  _save()
  _refresh_ui(true)

func _ui_set_fps(value: int) -> void:
 target_fps=60 if value>=60 else 45
 Engine.max_fps=target_fps
 _save()
 _refresh_ui(true)

func _ui_set_sensitivity(value: float) -> void:
 steer_sensitivity=clampf(value,0.7,1.35)

func _ui_add_slider(parent: Control,title: String,value: float,callback: Callable,min_value: float=0.0,max_value: float=1.0,step_value: float=0.05) -> void:
 _ui_label(parent,title,18,Color("#DCE8F8"))
 var slider:=HSlider.new()
 slider.min_value=min_value
 slider.max_value=max_value
 slider.step=step_value
 slider.value=clampf(value,min_value,max_value)
 slider.custom_minimum_size=Vector2(0,48)
 slider.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 slider.focus_mode=Control.FOCUS_NONE
 slider.add_theme_color_override("grabber_color",CYAN)
 slider.add_theme_color_override("grabber_highlight_color",Color.WHITE)
 parent.add_child(slider)
 slider.value_changed.connect(callback)

func _build_settings_ui() -> void:
 var content:=_ui_screen(_loc("تنظیمات","SETTINGS"),_loc("زبان، صدا و تجربهٔ بازی را تنظیم کنید.","LANGUAGE, AUDIO AND GAMEPLAY OPTIONS."))
 var language_card:=_ui_card(content,CYAN)
 _ui_label(language_card,_loc("زبان بازی","GAME LANGUAGE"),20,Color.WHITE)
 var language_row:=HBoxContainer.new()
 language_row.add_theme_constant_override("separation",10)
 language_card.add_child(language_row)
 _ui_button(language_row,"فارسی"+(" ✓" if language=="fa" else ""),CYAN,62,Callable(self,"_ui_set_language").bind("fa"))
 _ui_button(language_row,"English"+(" ✓" if language=="en" else ""),Color("#E2B34A"),62,Callable(self,"_ui_set_language").bind("en"))
 var audio_card:=_ui_card(content,GREEN)
 _ui_label(audio_card,_loc("صدا","AUDIO"),20,Color.WHITE)
 _ui_button(audio_card,_loc("صدا: روشن","SOUND: ON") if not muted else _loc("صدا: خاموش","SOUND: OFF"),GREEN if not muted else PINK,64,Callable(self,"_ui_toggle_mute"))
 _ui_add_slider(audio_card,_loc("صدای افکت‌ها","SOUND EFFECTS"),sfx_volume,Callable(self,"_ui_set_sfx"))
 _ui_add_slider(audio_card,_loc("صدای موسیقی","MUSIC VOLUME"),music_volume,Callable(self,"_ui_set_music"))
 var gameplay:=_ui_card(content,PURPLE)
 _ui_label(gameplay,_loc("گیم‌پلی","GAMEPLAY"),20,Color.WHITE)
 _ui_add_slider(gameplay,_loc("حساسیت کنترل لمسی","TOUCH STEERING"),steer_sensitivity,Callable(self,"_ui_set_sensitivity"),0.7,1.35,0.05)
 _ui_label(gameplay,_loc("درجهٔ سختی","DIFFICULTY"),18,Color("#C7D9EE"))
 var diff_grid:=GridContainer.new()
 diff_grid.columns=2
 diff_grid.add_theme_constant_override("h_separation",8)
 diff_grid.add_theme_constant_override("v_separation",8)
 gameplay.add_child(diff_grid)
 var diff_ids:Array[String]=["easy","normal","hard","nightmare"]
 var diff_fa:Array[String]=["آسان","معمولی","سخت","کابوس"]
 for i in range(diff_ids.size()):
  var label: String = str(diff_fa[i]) if language=="fa" else str(DIFFICULTIES[diff_ids[i]].label)
  if difficulty==diff_ids[i]:label+=" ✓"
  _ui_button(diff_grid,label,CYAN if difficulty==diff_ids[i] else PURPLE,60,Callable(self,"_ui_set_difficulty").bind(diff_ids[i]))
 _ui_label(gameplay,_loc("نرخ فریم","FRAME RATE"),18,Color("#C7D9EE"))
 var fps_row:=HBoxContainer.new()
 fps_row.add_theme_constant_override("separation",8)
 gameplay.add_child(fps_row)
 _ui_button(fps_row,"45 FPS"+(" ✓" if target_fps==45 else ""),GOLD,60,Callable(self,"_ui_set_fps").bind(45))
 _ui_button(fps_row,"60 FPS"+(" ✓" if target_fps==60 else ""),GOLD,60,Callable(self,"_ui_set_fps").bind(60))
 var stats:=_ui_card(content,Color("#58718F"))
 _ui_label(stats,_loc("آمار بازی","GAME STATISTICS"),19,Color.WHITE)
 _ui_label(stats,_loc("انهدام‌ها: %s  •  زمان بازی: %s دقیقه  •  اجراها: %s" % [_fa_number(total_kills),_fa_number(int(total_playtime/60.0)),_fa_number(total_runs)],"KILLS: %d  •  PLAYTIME: %d MIN  •  RUNS: %d" % [total_kills,int(total_playtime/60.0),total_runs]),17,Color("#B8C9DE"))

func _build_help_ui() -> void:
 var content:=_ui_screen(_loc("آموزش پرواز","FLIGHT SCHOOL"),_loc("راهنمای کنترل و قابلیت‌ها","CONTROLS AND ABILITIES."))
 var items:Array=[
  [_loc("حرکت","MOVEMENT"),_loc("انگشت خود را روی میدان بازی بکشید تا جنگنده حرکت کند.","DRAG ON THE BATTLEFIELD TO STEER.")],
  [_loc("شلیک","FIRE"),_loc("شلیک خودکار است و جنگنده نزدیک‌ترین دشمن را هدف می‌گیرد.","YOUR AIRCRAFT FIRES AUTOMATICALLY AND TRACKS THE NEAREST TARGET.")],
  [_loc("رتبهٔ سلاح","WEAPON RANK"),_loc("هستهٔ طلایی رتبه را تا ۵ بالا می‌برد: بال، پخش، موشک و باریکه. هر برخورد یک رتبه کم می‌کند.","GOLD CORES RAISE RANK TO 5: WINGS, SPREAD, MISSILES, BEAM. A HIT DROPS ONE RANK.")],
  [_loc("شتاب","DASH"),_loc("دکمهٔ شتاب، دو ضربهٔ سریع، یا انگشت دوم را برای شتاب استفاده کنید.","USE THE DASH BUTTON, A DOUBLE TAP, OR A SECOND FINGER.")],
  [_loc("جایزه‌ها","POWER CORES"),_loc("هسته‌های جایزه، سپر، تعمیر و قابلیت‌های موقت می‌دهند.","COLLECT CORES FOR SHIELDS, REPAIRS AND TEMPORARY POWERS.")],
  [_loc("هدف‌گیری هوشمند","SMART TARGETING"),_loc("برای مدتی شلیک‌ها مسیر خود را به سمت هدف اصلاح می‌کنند.","PROJECTILES HOME TOWARD TARGETS FOR A SHORT TIME.")],
  [_loc("جنگندهٔ کمکی","WINGMAN"),_loc("یک جنگندهٔ کوچک کنار شما پرواز می‌کند و خودکار پشتیبانی می‌کند.","A SMALL SUPPORT FIGHTER JOINS AND ATTACKS AUTOMATICALLY.")],
  [_loc("کمپین","CAMPAIGN"),_loc("دوازده مرحله به ترتیب باز می‌شود. اعتبار هم می‌تواند جنگندهٔ قفل‌شده را بخرد.","TWELVE MISSIONS UNLOCK IN ORDER. CREDITS CAN ALSO BUY A LOCKED FIGHTER.")],
  [_loc("ضربهٔ نوا","NOVA STRIKE"),_loc("با نابود کردن دشمن و رد شدن از کنار گلوله، نوار نوا پر می‌شود. ضربهٔ آماده‌اش میدان را می‌سوزاند.","KILLS AND NEAR MISSES FILL THE NOVA METER. A READY STRIKE BURNS THE FIELD.")],
  [_loc("نزدیک‌زدن","NEAR MISS"),_loc("اگر گلولهٔ دشمن از کنار بدنه رد شود و نخورد، امتیاز اضافه می‌گیرید.","A SHOT THAT PASSES CLOSE WITHOUT HITTING GRANTS BONUS SCORE.")]
 ]
 for item in items:
  var card:=_ui_card(content,Color("#345C83"))
  _ui_label(card,item[0],19,GOLD)
  _ui_label(card,item[1],17,Color("#D3E0F2"))

func _achievement_fa(id: String) -> Array:
 var names:Dictionary={
  "first_blood":["اولین پیروزی","اولین دشمن را شکست بده"],
  "stage_5":["خلبان باتجربه","به مرحلهٔ پنجم برس"],
  "stage_10":["تک‌خال حرفه‌ای","به مرحلهٔ دهم برس"],
  "combo_10":["استاد زنجیره","به زنجیرهٔ ۱۰تایی برس"],
  "score_10k":["امتیاز بالا","۱۰ هزار امتیاز بگیر"],
  "score_50k":["افسانه","۵۰ هزار امتیاز بگیر"],
  "boss_slayer":["شکارچی غول","فرماندهٔ دشمن را شکست بده"],
  "all_ships":["فرماندهٔ ناوگان","همهٔ جنگنده‌ها را باز کن"],
  "no_damage":["بی‌خراش","یک مرحله را بدون آسیب تمام کن"],
  "speed_demon":["شتاب‌گیر","۵۰ بار شتاب بگیر"],
  "survivor":["بازمانده","۳۰ دقیقه بازی کن"],
  "killer":["ویرانگر","۵۰۰ دشمن را شکست بده"],
  "collector":["جمع‌آورنده","۵۰ جایزه جمع کن"],
  "perfectionist":["کمال‌گرا","۵ مرحله را با سلامت کامل تمام کن"],
  "marathon":["ماراتن","۲۰ بار بازی را اجرا کن"]
 }
 if names.has(id):return names[id]
 return ["",""]

func _build_achievements_ui() -> void:
 var content:=_ui_screen(_loc("دستاوردها","ACHIEVEMENTS"),_loc("چالش‌ها را کامل کنید و اعتبار بگیرید.","COMPLETE CHALLENGES TO EARN CREDITS."))
 var summary:=_ui_card(content,GOLD)
 _ui_label(summary,_loc("%s از %s دستاورد باز شده" % [_fa_number(achievements.size()),_fa_number(ACHIEVEMENTS.size())],"%d / %d UNLOCKED" % [achievements.size(),ACHIEVEMENTS.size()]),20,GOLD,true)
 for entry in ACHIEVEMENTS:
  var title:=str(entry.name)
  var description:=str(entry.desc)
  if language=="fa":
   var fa:=_achievement_fa(str(entry.id))
   title=fa[0]
   description=fa[1]
  var card:=_ui_card(content,GREEN if achievements.has(entry.id) else Color("#53617A"))
  _ui_label(card,title,19,GOLD if achievements.has(entry.id) else Color("#9AA7BB"))
  _ui_label(card,description,16,Color("#CBD8EA"))

func _build_game_controls_ui() -> void:
 var pause_button:=_ui_button(ui_root,"Ⅱ",GOLD,68,Callable(self,"_ui_toggle_pause"))
 pause_button.name="PauseButton"
 pause_button.position=Vector2(viewport_size.x-86.0,safe_top+118.0)
 pause_button.size=Vector2(68.0,68.0)
 pause_button.custom_minimum_size=Vector2(68.0,68.0)
 pause_button.add_theme_font_size_override("font_size",26)
 dash_ui_button=_ui_button(ui_root,_loc("شتاب\nآماده","DASH\nREADY"),CYAN,112,Callable(self,"_ui_request_dash"))
 dash_ui_button.name="DashButton"
 dash_ui_button.position=Vector2(viewport_size.x-142.0,viewport_size.y-158.0-safe_bottom)
 dash_ui_button.size=Vector2(122.0,122.0)
 dash_ui_button.custom_minimum_size=Vector2(122.0,122.0)
 dash_ui_button.add_theme_font_size_override("font_size",20)
 dash_ui_button.add_theme_stylebox_override("normal",_ui_style(CYAN,Color("#0D2741"),64))
 dash_ui_button.add_theme_stylebox_override("hover",_ui_style(Color.WHITE,Color("#16405D"),64))
 dash_ui_button.add_theme_stylebox_override("pressed",_ui_style(GOLD,Color("#09172B"),64))
 nova_button=_ui_button(ui_root,_loc("نوا","NOVA"),GOLD,108,Callable(self,"_trigger_nova"))
 nova_button.name="NovaButton"
 nova_button.position=Vector2(16.0,viewport_size.y-158.0-safe_bottom)
 nova_button.size=Vector2(108.0,108.0)
 nova_button.custom_minimum_size=Vector2(108.0,108.0)
 nova_button.disabled=true
 nova_button.mouse_filter=Control.MOUSE_FILTER_IGNORE
 nova_button.add_theme_font_size_override("font_size",18)
 nova_button.add_theme_stylebox_override("normal",_ui_style(GOLD,Color("#24180A"),54))
 nova_button.add_theme_stylebox_override("hover",_ui_style(Color.WHITE,Color("#3A2A10"),54))
 nova_button.add_theme_stylebox_override("pressed",_ui_style(CYAN,Color("#102033"),54))
 nova_button.add_theme_stylebox_override("disabled",_ui_style(Color("#5C5346"),Color("#141820"),54))

func _ui_request_dash() -> void:
 if state=="play" and not paused and dash_cooldown<=0.0:
  dash_requested=true

func _ui_toggle_pause() -> void:
 if state=="play":
  paused=not paused
  if paused and sound_bank!=null:sound_bank.stop_music()
  elif not paused and not muted and sound_bank!=null:sound_bank.start_music()
  _refresh_ui(true)

func _ui_center_modal(title: String,subtitle: String) -> VBoxContainer:
 var shade:=ColorRect.new()
 shade.color=Color(0.0,0.008,0.025,0.82)
 shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 shade.mouse_filter=Control.MOUSE_FILTER_STOP
 ui_root.add_child(shade)
 var center:=CenterContainer.new()
 center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 center.mouse_filter=Control.MOUSE_FILTER_IGNORE
 ui_root.add_child(center)
 var panel:=PanelContainer.new()
 panel.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 panel.custom_minimum_size=Vector2(viewport_size.x*0.84,0)
 panel.add_theme_stylebox_override("panel",_ui_style(CYAN,Color("#0C1B33"),24))
 center.add_child(panel)
 var margins:=MarginContainer.new()
 margins.add_theme_constant_override("margin_left",16)
 margins.add_theme_constant_override("margin_right",16)
 margins.add_theme_constant_override("margin_top",16)
 margins.add_theme_constant_override("margin_bottom",16)
 panel.add_child(margins)
 var body:=VBoxContainer.new()
 body.add_theme_constant_override("separation",14)
 margins.add_child(body)
 _ui_label(body,title,30,CYAN,true)
 _ui_label(body,subtitle,18,Color("#D4E1F1"),true)
 return body

func _build_tutorial_overlay_ui() -> void:
 var body:=_ui_center_modal(_loc("آموزش کوتاه","QUICK TUTORIAL"),_loc("صفحه را بکشید تا جنگنده بلغزد. شلیک خودکار است. شتاب گوشهٔ راست است و وقتی نوار نوا پر شد، ضربهٔ نوا را بزنید.","DRAG TO STEER. FIRE IS AUTOMATIC. DASH IS ON THE RIGHT. WHEN THE NOVA METER IS FULL, TAP NOVA."))
 _ui_button(body,_loc("شروع بازی","LET'S FLY"),GREEN,72,Callable(self,"_ui_finish_tutorial"))

func _ui_finish_tutorial() -> void:
 tutorial_active=false
 tutorial_done=true
 _save()
 _refresh_ui(true)

func _build_pause_overlay_ui() -> void:
 var body:=_ui_center_modal(_loc("بازی متوقف شد","PAUSED"),_loc("می‌خواهید چه کار کنید؟","WHAT WOULD YOU LIKE TO DO?"))
 _ui_button(body,_loc("ادامهٔ بازی","RESUME"),GREEN,72,Callable(self,"_ui_toggle_pause"))
 _ui_button(body,_loc("شروع دوبارهٔ مرحله","RESTART MISSION"),GOLD,72,Callable(self,"_ui_restart_stage"))
 _ui_button(body,_loc("تنظیمات صدا و بازی","AUDIO AND GAME SETTINGS"),CYAN,72,Callable(self,"_ui_open_settings_from_pause"))
 _ui_button(body,_loc("بازگشت به منو","MAIN MENU"),PINK,72,Callable(self,"_ui_exit_to_menu"))

func _ui_open_settings_from_pause() -> void:
 settings_return_state="play"
 settings_return_paused=true
 paused=true
 state="settings"
 _save()
 _refresh_ui(true)

func _ui_restart_stage() -> void:
 _start_run(stage)
 _refresh_ui(true)

func _ui_exit_to_menu() -> void:
 paused=false
 state="menu"
 if sound_bank!=null:sound_bank.stop_music()
 _refresh_ui(true)

func _ui_next_stage() -> void:
 if stage<CAMPAIGN_STAGE_COUNT:
  _start_run(stage+1)
 else:
  state="stages"
  _refresh_ui(true)

func _upgrade_cost(key: String, current_level: int) -> int:
 var branch: Dictionary = UPGRADE_BRANCHES[key]
 return ceili(float(branch.base_cost) * pow(1.6,float(current_level)))


func _upgrade_effect_text(key: String, level: int, max_level: int) -> String:
 var per_level := float(UPGRADE_BRANCHES[key].per_level)
 var current := level * per_level
 var next_value := (level + 1) * per_level
 var current_text := ""
 var next_text := ""
 match key:
  "hp":
   current_text = "+%s HP" % _fa_number(level)
   next_text = "+%s HP" % _fa_number(level+1)
  "fire_rate":
   current_text = "-%s%% cooldown" % _fa_number(int(current*100.0))
   next_text = "-%s%% cooldown" % _fa_number(int(next_value*100.0))
  _:
   current_text = "+%s%%" % _fa_number(int(current*100.0))
   next_text = "+%s%%" % _fa_number(int(next_value*100.0))
 if level >= max_level:
  return _loc("اثر نهایی: %s" % current_text,"FINAL: %s" % current_text)
 return _loc("اکنون %s  ←  بعدی %s" % [current_text,next_text],"NOW %s  ->  NEXT %s" % [current_text,next_text])


func _ui_buy_upgrade(key: String) -> void:
 if not UPGRADE_BRANCHES.has(key):
  return
 var branch: Dictionary = UPGRADE_BRANCHES[key]
 var level := int(upgrades.get(key,0))
 var max_level := int(branch.max_level)
 if level >= max_level:
  return
 var cost := _upgrade_cost(key,level)
 if credits < cost:
  _popup(player,_loc("اعتبار کافی نیست","NOT ENOUGH CREDITS"),PINK)
  return
 credits -= cost
 upgrades[key] = level+1
 _save()
 _popup(player,_loc("ارتقا خریداری شد","UPGRADE PURCHASED"),branch.color)
 _refresh_ui(true)
 queue_redraw()


func _build_upgrades_ui() -> void:
 var content := _ui_screen(_loc("فروشگاه ارتقا","UPGRADE SHOP"),_loc("ارتقاها دائمی‌اند و روی همهٔ جنگنده‌ها اعمال می‌شوند.","PERMANENT UPGRADES APPLY TO EVERY AIRCRAFT."))
 var balance := _ui_card(content,GOLD)
 _ui_label(balance,_loc("اعتبار: %s" % _fa_number(credits),"CREDITS: %d" % credits),22,GOLD,true)
 for key in UPGRADE_BRANCHES.keys():
  var branch: Dictionary = UPGRADE_BRANCHES[key]
  var level := int(upgrades.get(key,0))
  var max_level := int(branch.max_level)
  var is_max := level >= max_level
  var cost := _upgrade_cost(key,level)
  var card := _ui_card(content,branch.color)
  _ui_label(card,_loc(str(branch.fa),str(branch.en)),21,branch.color,true)
  _ui_label(card,_loc("سطح %s از %s" % [_fa_number(level),_fa_number(max_level)],"LEVEL %d / %d" % [level,max_level]),16,Color("#C8D7EA"),true)
  _ui_label(card,_upgrade_effect_text(key,level,max_level),15,Color("#DDE8F7"),true)
  var button_text := _loc("حداکثر سطح","MAX LEVEL") if is_max else _loc("خرید با %s اعتبار" % _fa_number(cost),"BUY FOR %d CREDITS" % cost)
  _ui_button(card,button_text,branch.color,58,Callable(self,"_ui_buy_upgrade").bind(key),is_max or credits<cost)


func _run_grade() -> Dictionary:
 var grade := "D"
 var grade_color := Color("#B03030")
 if bool(last_run_snapshot.get("new_record",false)):
  grade = "S"
  grade_color = Color("#FFD23F")
 elif score >= 30000 and current_run_damage <= 3:
  grade = "S"
  grade_color = Color("#FFD23F")
 elif score >= 15000 and current_run_damage <= 5:
  grade = "A"
  grade_color = Color("#7DFF8E")
 elif score >= 6000:
  grade = "B"
  grade_color = Color("#7DC5FF")
 elif score >= 1500:
  grade = "C"
  grade_color = Color("#C8A6FF")
 return {"grade":grade,"color":grade_color}


func _format_delta(current: int, previous: int) -> String:
 if previous <= 0:
  return ""
 var diff := current - previous
 if diff > 0:
  return "  ▲%s" % _loc(_fa_number(diff),str(diff))
 if diff < 0:
  return "  ▼%s" % _loc(_fa_number(-diff),str(-diff))
 return "  ="


func _format_delta_color(current: int, previous: int) -> Color:
 if previous <= 0:
  return Color(0.7,0.7,0.7)
 if current > previous:
  return Color("#7DFF8E")
 if current < previous:
  return Color("#FF6E6E")
 return Color(0.7,0.7,0.7)


func _game_over_message() -> String:
 var prev := previous_run_stats
 if bool(last_run_snapshot.get("new_record",false)):
  return _loc("رکورد جدید ثبت شد!","NEW PERSONAL RECORD!")
 if not prev.is_empty() and stage > int(prev.get("stage",0)):
  return _loc("این بار به مرحلهٔ دورتری رسیدی!","YOU REACHED A NEW STAGE!")
 if current_run_damage == 0 and stage >= 2:
  return _loc("پرواز بدون آسیب!","FLAWLESS FLIGHT!")
 if not prev.is_empty() and score > int(prev.get("score",0)):
  return _loc("بهتر از ران قبلی!","BETTER THAN LAST RUN!")
 if total_runs >= 20:
  return _loc("خلبان باتجربه؛ یک بار دیگر؟","VETERAN PILOT — ONE MORE RUN?")
 return _loc("دوباره تلاش کن!","READY FOR ANOTHER RUN?")


func _build_game_over_ui() -> void:
 var grade_info := _run_grade()
 var grade := str(grade_info.get("grade","D"))
 var grade_color: Color = grade_info.get("color",Color("#B03030"))
 var prev := previous_run_stats
 var prev_score := int(prev.get("score",0))
 var prev_kills := int(prev.get("kills",0))
 var prev_powerups := int(prev.get("powerups",0))
 var prev_damage := int(prev.get("damage",0))
 var prev_stage := int(prev.get("stage",0))
 var prev_time := float(prev.get("elapsed",0.0))
 var body := _ui_center_modal(_loc("مأموریت ناموفق","MISSION FAILED"),_game_over_message())

 var grade_label := Label.new()
 grade_label.text = grade
 grade_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 grade_label.add_theme_font_size_override("font_size",52)
 grade_label.add_theme_color_override("font_color",grade_color)
 body.add_child(grade_label)

 _ui_label(body,_loc("امتیاز: %s%s" % [_fa_number(score),_format_delta(score,prev_score)],"SCORE: %d%s" % [score,_format_delta(score,prev_score)]),20,_format_delta_color(score,prev_score),true)
 _ui_label(body,_loc("رکورد: %s" % _fa_number(high_score),"RECORD: %d" % high_score),16,GOLD,true)
 _ui_label(body,_loc("دشمنان: %s%s" % [_fa_number(current_run_kills),_format_delta(current_run_kills,prev_kills)],"KILLS: %d%s" % [current_run_kills,_format_delta(current_run_kills,prev_kills)]),16,_format_delta_color(current_run_kills,prev_kills),true)
 _ui_label(body,_loc("جایزه‌ها: %s%s" % [_fa_number(current_run_powerups),_format_delta(current_run_powerups,prev_powerups)],"POWER-UPS: %d%s" % [current_run_powerups,_format_delta(current_run_powerups,prev_powerups)]),16,_format_delta_color(current_run_powerups,prev_powerups),true)
 _ui_label(body,_loc("آسیب‌ها: %s%s" % [_fa_number(current_run_damage),_format_delta(current_run_damage,prev_damage)],"DAMAGE TAKEN: %d%s" % [current_run_damage,_format_delta(current_run_damage,prev_damage)]),16,_format_delta_color(current_run_damage,prev_damage),true)
 _ui_label(body,_loc("مرحلهٔ %s • موج %s" % [_fa_number(stage),_fa_number(subwave)],"STAGE %d • WAVE %d" % [stage,subwave]),16,Color("#D4E1F1"),true)
 var run_minutes := floori(elapsed/60.0)
 var run_seconds := floori(elapsed) % 60
 _ui_label(body,_loc("زمان پرواز: %s:%s" % [_fa_number("%02d" % run_minutes),_fa_number("%02d" % run_seconds)],"FLIGHT TIME: %02d:%02d" % [run_minutes,run_seconds]),15,Color("#AFC5E3"),true)

 if score < high_score and high_score > 0:
  var gap := high_score-score
  _ui_label(body,_loc("%s امتیاز تا رکورد" % _fa_number(gap),"%d POINTS TO BEAT THE RECORD" % gap),14,Color("#FFAA66"),true)
 if not prev.is_empty():
  var prev_minutes := floori(prev_time/60.0)
  var prev_seconds := floori(prev_time) % 60
  _ui_label(body,_loc("ران قبل: مرحلهٔ %s • %s:%s" % [_fa_number(prev_stage),_fa_number("%02d" % prev_minutes),_fa_number("%02d" % prev_seconds)],"LAST RUN: STAGE %d • %02d:%02d" % [prev_stage,prev_minutes,prev_seconds]),13,Color("#91A8C8"),true)

 _ui_button(body,_loc("یک بار دیگر","RETRY"),CYAN,68,Callable(self,"_ui_restart_stage"))
 _ui_button(body,_loc("فروشگاه ارتقا (%s CR)" % _fa_number(credits),"UPGRADE SHOP (%d CR)" % credits),PURPLE,62,Callable(self,"_ui_open_upgrades"))
 _ui_button(body,_loc("بازگشت به منو","MAIN MENU"),GOLD,58,Callable(self,"_ui_exit_to_menu"))

func _build_stage_clear_ui() -> void:
 var body:=_ui_center_modal(_loc("مرحله با موفقیت تمام شد","MISSION CLEARED"),_loc("مرحلهٔ %s با موفقیت تکمیل شد." % _fa_number(stage),"MISSION %02d SECURED." % stage))
 _ui_label(body,_loc("امتیاز: %s   اعتبار: %s" % [_fa_number(score),_fa_number(credits)],"SCORE: %d   CREDITS: %d" % [score,credits]),18,GOLD,true)
 if stage<CAMPAIGN_STAGE_COUNT:
  _ui_label(body,_loc("مرحلهٔ بعدی باز شد!","NEXT MISSION UNLOCKED!"),19,GREEN,true)
  _ui_button(body,_loc("مرحلهٔ بعدی","NEXT MISSION"),GREEN,72,Callable(self,"_ui_next_stage"))
 _ui_button(body,_loc("انتخاب مرحله","MISSION SELECT"),CYAN,68,Callable(self,"_ui_open_stages"))
 _ui_button(body,_loc("منوی اصلی","MAIN MENU"),GOLD,68,Callable(self,"_ui_exit_to_menu"))

func _draw() -> void:
 var size:=get_viewport_rect().size
 if size.x<2.0 or size.y<2.0:size=Vector2(540,960)
 viewport_size=size
 draw_rect(Rect2(Vector2.ZERO,size),BG)
 if background_gradient!=null:
  draw_texture_rect(background_gradient,Rect2(Vector2.ZERO,size),false)
 draw_rect(Rect2(Vector2.ZERO,size),Color(_theme_color(),0.10))
 for layer in nebula_layers:
  draw_set_transform(layer.pos,0,Vector2(layer.radius,layer.radius*0.42))
  draw_circle(Vector2.ZERO,1.0,Color(layer.color,0.07))
  draw_set_transform(Vector2.ZERO)
 var sky_time := Time.get_ticks_msec()/1000.0
 for star in stars:
  var phase := float(star.get("phase",0.0))
  var tw := 0.42+0.58*absf(sin(sky_time*(0.7+float(star.size))+phase))
  var brightness:float=(0.32+0.62*float(star.size))*tw
  draw_circle(star.pos,maxf(0.7,float(star.size)*tw*1.25),Color(brightness,brightness,minf(1.0,brightness+0.1),0.82))
 _draw_horizon(size)
 if state=="menu":
  _draw_showcase_ship(size)
 if state=="play" or state=="over" or state=="stage_clear":
  if screen_shake>0.1:
   if screen_shake_dir.length_squared()>0.01:
    var perp:=Vector2(-screen_shake_dir.y,screen_shake_dir.x)
    var amt:=screen_shake*0.42
    screen_shake_offset=screen_shake_dir*rng.randf_range(-amt,amt)+perp*rng.randf_range(-amt*0.4,amt*0.4)
   else:
    screen_shake_offset=Vector2(rng.randf_range(-screen_shake,screen_shake),rng.randf_range(-screen_shake,screen_shake))*0.42
  else:
   screen_shake_offset=Vector2.ZERO
  draw_set_transform(screen_shake_offset,0,Vector2.ONE)
  _draw_game()
  draw_set_transform(Vector2.ZERO)
 if chromatic_aberration>0.01:
  var ca_offset:=chromatic_aberration*4.0
  draw_set_transform(Vector2(ca_offset,0),0,Vector2.ONE)
  draw_rect(Rect2(0,0,size.x,size.y),Color(1,0,0,0.06*chromatic_aberration))
  draw_set_transform(Vector2(-ca_offset,0),0,Vector2.ONE)
  draw_rect(Rect2(0,0,size.x,size.y),Color(0,0,1,0.06*chromatic_aberration))
  draw_set_transform(Vector2.ZERO)
 _draw_vignette(size)
 if state=="play":
  _draw_hud(size)
  _draw_boss_hp_bar()
 if flash_time>0.0:draw_rect(Rect2(Vector2.ZERO,size),Color(1,1,1,flash_time*0.35))


func _try_graze(bullet: Dictionary) -> void:
 if graze_lock > 0.0 or invulnerable > 0.0 or hp <= 0:
  return
 if bool(bullet.get("grazed", false)) or float(bullet.get("life", 0.0)) <= 0.0:
  return
 if float(bullet.get("telegraph", 0.0)) > 0.0:
  return
 var radius := float(bullet.get("radius", 5.0))
 var dist := player.distance_to(bullet.pos)
 if dist < radius + 36.0 and dist > radius + 13.0:
  bullet["grazed"] = true
  graze_lock = 0.32
  var bonus := 20 * combo
  score += bonus
  nova_charge = minf(100.0, nova_charge + 4.0)
  _popup(player + Vector2(16, -26), _loc("نزدیک +%s" % _fa_number(bonus), "NEAR +%d" % bonus), CYAN)

func _trigger_nova() -> void:
 if state != "play" or paused or tutorial_active or nova_charge < 99.5 or nova_blast > 0.05:
  return
 suppress_nova_gain = true
 nova_charge = 0.0
 nova_blast = 0.62
 flash_time = maxf(flash_time, 0.26)
 screen_shake = maxf(screen_shake, 16.0)
 chromatic_aberration = maxf(chromatic_aberration, 0.65)
 time_punch = maxf(time_punch, 0.18)
 enemy_bullets.clear()
 if sound_bank != null:
  sound_bank.play_sfx("big_explode")
 _shockwave(player, GOLD, 260.0)
 _burst(player, Color(1.0, 0.92, 0.55), 34, 540.0, 0.7, 5.0)
 for enemy in enemies:
  if enemy.dead:
   continue
  if enemy.kind == "boss":
   if enemy.boss_dying or enemy.boss_invuln > 0.0:
    continue
   enemy.hp -= float(enemy.max_hp) * 0.22
   enemy.flash = 0.16
   _burst(enemy.pos, GOLD, 16, 320.0, 0.45, 3.4)
   if enemy.hp <= 0.0:
    _boss_start_death(enemy)
   else:
    _boss_check_phase(enemy)
  else:
   _kill_enemy(enemy, false)
 suppress_nova_gain = false
 nova_charge = 0.0
 _popup(player + Vector2(0, -46), _loc("ضربهٔ نوا", "NOVA STRIKE"), GOLD)

func _draw_horizon(size: Vector2) -> void:
 var tint := _theme_color()
 var horizon := size.y * (0.62 if state == "menu" else 0.58)
 draw_rect(Rect2(0, horizon - 40.0, size.x, 86.0), Color(tint.r, tint.g, tint.b, 0.14))
 var sun := Vector2(size.x * (0.74 if stage_theme != 2 else 0.5), horizon - (86.0 if stage_theme != 2 else 16.0))
 if stage_theme != 2:
  var sun_col := Color(1.0, 0.86, 0.55) if stage_theme != 3 else Color(0.82, 0.88, 1.0)
  draw_circle(sun, 78.0, Color(sun_col, 0.08))
  draw_circle(sun, 40.0, Color(sun_col, 0.14))
  draw_circle(sun, 16.0 if stage_theme != 3 else 10.0, Color(sun_col, 0.9))
 for cloud in clouds:
  var cp: Vector2 = cloud.pos
  var shade := float(cloud.shade)
  var alpha := float(cloud.alpha)
  var col := Color(0.78 * shade, 0.84 * shade, 0.92 * shade, alpha)
  if stage_theme == 0:
   col = Color(1.0, 0.74 * shade, 0.5 * shade, alpha + 0.02)
  elif stage_theme == 2:
   col = Color(0.62, 0.66, 0.72, alpha + 0.04)
  elif stage_theme == 3:
   col = Color(0.42, 0.5, 0.66, alpha)
  draw_set_transform(cp, 0.0, Vector2(float(cloud.w), float(cloud.h)))
  draw_circle(Vector2.ZERO, 1.0, col)
  draw_circle(Vector2(0.38, 0.12), 0.7, col)
  draw_circle(Vector2(-0.36, 0.18), 0.62, col)
  draw_set_transform(Vector2.ZERO)
 var far := PackedVector2Array()
 far.append(Vector2(0, size.y))
 var far_base := horizon + 16.0
 var x := -40.0
 while x <= size.x + 40.0:
  var wave := sin(x * 0.01 + float(stage_theme)) * 22.0 + cos(x * 0.004) * 12.0
  far.append(Vector2(x, far_base + wave))
  x += 28.0
 far.append(Vector2(size.x, size.y))
 draw_colored_polygon(far, Color(tint.r * 0.32, tint.g * 0.38, tint.b * 0.5, 0.5))
 var near := PackedVector2Array()
 near.append(Vector2(0, size.y))
 var near_base := size.y * 0.8
 var span := fposmod(ground_scroll, 48.0)
 x = -span
 while x <= size.x + 48.0:
  var nwave := sin(x * 0.021 + 1.3) * 10.0
  near.append(Vector2(x, near_base + nwave))
  x += 24.0
 near.append(Vector2(size.x, size.y))
 draw_colored_polygon(near, Color(0.01, 0.018, 0.035, 0.9))
 if stage_theme != 1:
  var ground_y := size.y * 0.86
  for block in city_blocks:
   var bx := fposmod(float(block.x) - ground_scroll * (1.2 if stage_theme == 3 else 0.55), size.x + 60.0) - 30.0
   var bw := float(block.w)
   var bh := float(block.h) * (1.05 if stage_theme == 3 else 0.62)
   var rect := Rect2(bx, ground_y - bh, bw, bh)
   draw_rect(rect, Color(0.012, 0.018, 0.03, 0.94))
   if stage_theme == 0 or stage_theme == 3:
    for wy in range(int(block.windows)):
     var lit := sin(float(block.x) * 0.05 + float(wy) * 1.7 + world_time * 0.7) > 0.05
     if lit:
      var wc := Color(1.0, 0.82, 0.45, 0.8) if stage_theme == 0 else Color(0.62, 0.86, 1.0, 0.72)
      draw_rect(Rect2(rect.position.x + 4.0, rect.position.y + 6.0 + wy * 11.0, 3.0, 4.0), wc)
 var vanish := Vector2(size.x * 0.5, horizon + 6.0)
 for i in range(7):
  var ground_x := size.x * (0.08 + float(i) * 0.14)
  draw_line(vanish, Vector2(ground_x, size.y), Color(1, 1, 1, 0.035), 1.0)
 if stage_theme == 2:
  var rain_t := Time.get_ticks_msec() / 1000.0
  for i in range(26):
   var rx := fposmod(float(i) * 41.0 + ground_scroll * 1.4, size.x)
   var ry := fposmod(float(i) * 67.0 + ground_scroll * 5.5 + rain_t * 90.0, size.y)
   draw_line(Vector2(rx, ry), Vector2(rx - 3.0, ry + 14.0), Color(0.75, 0.86, 1.0, 0.16), 1.0)

func _draw_speed_lines() -> void:
 if dash_time <= 0.0:
  return
 var dir := dash_direction.normalized() if dash_direction.length_squared() > 0.01 else Vector2.UP
 var perp := Vector2(-dir.y, dir.x)
 var t := Time.get_ticks_msec() / 1000.0
 for i in range(12):
  var slide := fposmod(t * 6.0 + float(i) * 0.37, 1.0)
  var lateral := sin(float(i) * 1.7) * 96.0
  var origin := player + perp * lateral - dir * (24.0 + slide * 150.0)
  draw_line(origin, origin - dir * (26.0 + float(i % 3) * 12.0), Color(0.82, 0.95, 1.0, 0.2), 1.4)

func _draw_incoming() -> void:
 var y := safe_top + 136.0
 for enemy in enemies:
  if enemy.dead or float(enemy.pos.y) > 4.0:
   continue
  var x := clampf(float(enemy.pos.x), 22.0, viewport_size.x - 22.0)
  var col: Color = ENEMY_TYPES[enemy.kind].color
  draw_colored_polygon(PackedVector2Array([Vector2(x, y + 12.0), Vector2(x - 8.0, y), Vector2(x + 8.0, y)]), col)

func _draw_nova_beam() -> void:
 if nova_blast <= 0.0:
  return
 var aim := Vector2(cos(aim_angle), sin(aim_angle))
 var length := maxf(viewport_size.x, viewport_size.y) * 1.25
 var width := 18.0 + nova_blast * 46.0
 var alpha := clampf(nova_blast / 0.62, 0.0, 1.0)
 draw_line(player, player + aim * length, Color(1.0, 0.86, 0.4, 0.16 * alpha), width)
 draw_line(player, player + aim * length, Color(1, 1, 1, 0.55 * alpha), maxf(2.0, width * 0.22))
 draw_circle(player, 34.0 * alpha, Color(1.0, 0.95, 0.75, 0.22 * alpha))

func _draw_vignette(size: Vector2) -> void:
 draw_rect(Rect2(0, 0, size.x, 22.0), Color(0, 0, 0, 0.18))
 draw_rect(Rect2(0, size.y - 28.0, size.x, 28.0), Color(0, 0, 0, 0.16))
 draw_rect(Rect2(0, 0, 10.0, size.y), Color(0, 0, 0, 0.12))
 draw_rect(Rect2(size.x - 10.0, 0, 10.0, size.y), Color(0, 0, 0, 0.12))
func _draw_showcase_ship(size: Vector2) -> void:
 var saved_player := player
 var saved_aim := aim_angle
 var saved_bank := bank
 var saved_flash := muzzle_flash_time
 var t := Time.get_ticks_msec() / 1000.0
 player = Vector2(size.x * 0.5, safe_top + size.y * 0.20 + sin(t * 1.5) * 8.0)
 aim_angle = -PI / 2.0
 bank = sin(t * 1.15) * 0.45
 muzzle_flash_time = 0.04
 _draw_player()
 player = saved_player
 aim_angle = saved_aim
 bank = saved_bank
 muzzle_flash_time = saved_flash

func _stage_tile_rect(index: int,size: Vector2) -> Rect2:
 var portrait := size.y > size.x
 var columns := 3 if portrait else 4
 var gap := 10.0
 var total_width := size.x*0.90
 var tile_width := (total_width-gap*(columns-1))/columns
 var tile_height := clampf(size.y*0.14,62.0,124.0)
 var row := floori(float(index)/float(columns))
 var col := index%columns
 var x0 := (size.x-total_width)*0.5
 return Rect2(x0+col*(tile_width+gap),size.y*0.22+row*(tile_height+gap),tile_width,tile_height)

func _dash_button_center(size: Vector2) -> Vector2:
 return Vector2(size.x-66.0,size.y-70.0)

func _draw_dash_button(size: Vector2) -> void:
 var center := _dash_button_center(size)
 var ready := dash_cooldown <= 0.01
 var ratio := clampf(1.0-dash_cooldown/maxf(0.1,_ship().dash),0.0,1.0)
 var accent := CYAN if ready else Color("#7886A8")
 draw_circle(center,39.0,Color(0.015,0.045,0.10,0.96))
 draw_arc(center,35.0,0.0,TAU,48,Color("#263A58"),5.0)
 draw_arc(center,35.0,-PI/2.0,-PI/2.0+TAU*ratio,48,accent,5.0)
 draw_arc(center,28.0,0.0,TAU,40,Color(accent,0.22),1.5)
 _text("DASH" if ready else "%.1f" % dash_cooldown,center+Vector2(0,5),15,Color.WHITE if ready else accent)
 _text("READY" if ready else "RECHARGE",center+Vector2(0,20),8,accent)

func _draw_wingman() -> void:
 if wingman_time <= 0.0:
  return
 var pos := player+Vector2(-46.0,20.0+sin(world_time*3.8)*10.0)
 var r := float(_ship().size)*0.56
 var accent := Color("#C6A2FF")
 draw_circle(pos+screen_shake_offset,r*1.35,Color(accent,0.10))
 draw_set_transform(pos+screen_shake_offset,aim_angle+PI/2.0,Vector2.ONE)
 var shape := PackedVector2Array([Vector2(0,-r*1.25),Vector2(r*0.26,-r*0.22),Vector2(r*0.82,r*0.52),Vector2(0,r*0.40),Vector2(-r*0.82,r*0.52),Vector2(-r*0.26,-r*0.22)])
 draw_colored_polygon(shape,Color("#382954"))
 shape.append(shape[0])
 draw_polyline(shape,accent,2.0,true)
 draw_colored_polygon(PackedVector2Array([Vector2(0,-r*0.68),Vector2(r*0.12,-r*0.10),Vector2(0,r*0.12),Vector2(-r*0.12,-r*0.10)]),Color("#E9DEFF"))
 draw_set_transform(screen_shake_offset,0.0,Vector2.ONE)
 draw_arc(pos,r*1.12,0.0,TAU,28,Color(accent,0.55),1.5)

func _draw_stages(size: Vector2) -> void:
 _button(Rect2(12,12,130,48),"BACK",GOLD)
 _text("MISSION SELECT",Vector2(size.x*0.5,size.y*0.105),32,CYAN)
 var cleared := max_unlocked_stage-1+int(campaign_complete)
 _text("%d / %d MISSIONS CLEARED" % [cleared,CAMPAIGN_STAGE_COUNT],Vector2(size.x*0.5,size.y*0.165),14,GOLD)
 for i in range(STAGE_TILE_COUNT):
  var number := i+1
  var rect := _stage_tile_rect(i,size)
  var unlocked := number<=CAMPAIGN_STAGE_COUNT and number<=max_unlocked_stage
  var complete := number<max_unlocked_stage or (number==CAMPAIGN_STAGE_COUNT and campaign_complete)
  var accent := GREEN if complete else (CYAN if unlocked else Color("#65718A"))
  draw_rect(Rect2(rect.position+Vector2(0,4),rect.size),Color(0.0,0.0,0.0,0.25))
  draw_rect(rect,Color("#0C1730") if unlocked else Color("#101421"))
  draw_rect(rect,Color(accent,0.72),false,2.0)
  _text("MISSION %02d" % number,Vector2(rect.position.x+rect.size.x*0.5,rect.position.y+rect.size.y*0.38),16,accent)
  var status := "CLEARED" if complete else ("TAP TO DEPLOY" if unlocked else ("COMING SOON" if number>CAMPAIGN_STAGE_COUNT else "LOCKED"))
  _text(status,Vector2(rect.position.x+rect.size.x*0.5,rect.position.y+rect.size.y*0.72),11,Color.WHITE if unlocked else Color("#78829A"))
 _text("CLEAR THE CURRENT MISSION TO UNLOCK THE NEXT • 9–12 ARRIVE IN A FUTURE UPDATE",Vector2(size.x*0.5,size.y*0.92),10,Color("#9EADC9"))

func _draw_help(size: Vector2) -> void:
 _button(Rect2(12,12,130,48),"BACK",GOLD)
 _text("FLIGHT SCHOOL",Vector2(size.x*0.5,size.y*0.13),34,CYAN)
 var panel := Rect2(size.x*0.08,size.y*0.22,size.x*0.84,size.y*0.62)
 draw_rect(panel,Color("#0A1429",0.94))
 draw_rect(panel,Color("#315C84"),false,2.0)
 var lines := [
  ["STEERING","Drag anywhere on the battlefield to guide your aircraft."],
  ["WEAPONS","Your aircraft fires automatically. Aim follows the nearest enemy."],
  ["DASH","Tap the circular DASH control, double-tap, or use a second finger."],
  ["POWER CORES","Collect drops for shields, repairs, overdrive and special abilities."],
  ["SMART TARGETING","Turns your shots into homing projectiles for a limited time."],
  ["WINGMAN ESCORT","Deploys a small support fighter that targets and fires automatically."],
  ["CAMPAIGN","Finish a mission to unlock the next one. Your progress is saved."]
 ]
 var row_height := panel.size.y/float(lines.size())
 for i in range(lines.size()):
  var y := panel.position.y+i*row_height
  _text(lines[i][0],Vector2(panel.position.x+panel.size.x*0.06,y+row_height*0.40),13,GOLD,false)
  _text(lines[i][1],Vector2(panel.position.x+panel.size.x*0.06,y+row_height*0.73),11,Color("#D3E0F6"),false)

func _draw_stage_clear(size: Vector2) -> void:
 draw_rect(Rect2(Vector2.ZERO,size),Color(0.0,0.015,0.045,0.82))
 var panel := Rect2(size.x*0.10,size.y*0.17,size.x*0.80,size.y*0.72)
 draw_rect(Rect2(panel.position+Vector2(0,7),panel.size),Color(0.0,0.0,0.0,0.36))
 draw_rect(panel,Color("#0B1831",0.98))
 draw_rect(panel,GOLD,false,2.0)
 var final_stage := stage>=CAMPAIGN_STAGE_COUNT
 _text("CAMPAIGN COMPLETE" if final_stage else "MISSION CLEARED",Vector2(size.x*0.5,size.y*0.31),34,GOLD)
 _text("MISSION %02d SECURED" % stage,Vector2(size.x*0.5,size.y*0.41),19,CYAN)
 _text("SCORE %d  •  CREDITS %d" % [score,credits],Vector2(size.x*0.5,size.y*0.49),14,Color.WHITE)
 if final_stage:
  _text("ALL %d MISSIONS COMPLETED. MORE MISSIONS COMING SOON." % CAMPAIGN_STAGE_COUNT,Vector2(size.x*0.5,size.y*0.57),11,Color("#B8C8E5"))
 else:
  _text("MISSION %02d IS NOW UNLOCKED" % (stage+1),Vector2(size.x*0.5,size.y*0.55),13,GREEN)
 if not final_stage:
  _button(Rect2(size.x*0.18,size.y*0.60,size.x*0.64,size.y*0.085),"NEXT MISSION",GREEN)
  _button(Rect2(size.x*0.18,size.y*0.70,size.x*0.64,size.y*0.085),"MISSION SELECT",CYAN)
  _button(Rect2(size.x*0.18,size.y*0.80,size.x*0.64,size.y*0.085),"MAIN MENU",GOLD)
 else:
  _button(Rect2(size.x*0.18,size.y*0.70,size.x*0.64,size.y*0.085),"MISSION SELECT",CYAN)
  _button(Rect2(size.x*0.18,size.y*0.80,size.x*0.64,size.y*0.085),"MAIN MENU",GOLD)

func _draw_game() -> void:
 var pcol:Color=_ship().primary
 var trail_from := player
 for i in range(trails.size()-1,-1,-1):
  var trail: Dictionary = trails[i]
  var alpha: float = 0.4*float(trail.time)/float(trail.max)
  var width := (10.0 if trail.get("dash", false) else 5.5)*float(trail.time)/float(trail.max)
  draw_line(trail_from, trail.pos, Color(pcol, alpha), maxf(1.2, width))
  trail_from = trail.pos
 for wave in shockwaves:
  draw_arc(wave.pos,wave.radius,0,TAU,40,Color(wave.color,wave.time/wave.max),3)
 for bullet in bullets:
  var tail: Vector2 = bullet.pos-bullet.dir*30.0
  draw_line(tail,bullet.pos,Color(bullet.color,0.28),8.0)
  draw_line(tail,bullet.pos,bullet.color,3.1)
  draw_line(bullet.pos-bullet.dir*12.0,bullet.pos,Color(1,1,1,0.95),1.6)
  draw_circle(bullet.pos,2.6,Color(1,1,1,0.95))
 for bullet in enemy_bullets:
  var bullet_kind: String = str(bullet.get("kind","straight"))
  var bullet_color: Color = bullet.get("color",PINK)
  draw_circle(bullet.pos,float(bullet.radius)*2.3,Color(bullet_color,0.16))
  if bullet_kind == "laser":
   if float(bullet.get("telegraph",0.0)) > 0.0:
    var warning_dir: Vector2 = bullet.get("telegraph_dir",Vector2.DOWN)
    draw_line(bullet.pos,bullet.pos+warning_dir*150.0,Color(1.0,0.3,0.3,0.48),2.0)
   else:
    var laser_dir: Vector2 = bullet.vel.normalized()
    draw_line(bullet.pos,bullet.pos-laser_dir*32.0,bullet_color,3.0)
    draw_line(bullet.pos,bullet.pos-laser_dir*32.0,Color.WHITE,1.2)
   continue
  if bullet_kind == "bomb":
   var bomb_pulse: float = 1.0+sin(float(bullet.get("age",0.0))*12.0)*0.18
   draw_circle(bullet.pos,bullet.radius*bomb_pulse,bullet_color)
   draw_arc(bullet.pos,bullet.radius*bomb_pulse+3.0,0,TAU,16,Color(1,1,1,0.6),1.2)
   continue
  if bullet_kind in ["curved","homing_weak"]:
   draw_circle(bullet.pos,bullet.radius,bullet_color)
   var tail: Vector2 = bullet.pos-bullet.vel.normalized()*bullet.radius*2.2
   draw_line(bullet.pos,tail,Color(bullet_color,0.5),2.0)
   draw_arc(bullet.pos,bullet.radius,0,TAU,14,Color.WHITE,1.0)
   continue
  if bullet_kind == "wave":
   draw_circle(bullet.pos,bullet.radius,bullet_color)
   draw_arc(bullet.pos,bullet.radius+2.0,0,TAU,14,bullet_color.lightened(0.4),1.2)
   continue
  draw_circle(bullet.pos,bullet.radius,bullet_color)
  draw_arc(bullet.pos,bullet.radius,0,TAU,20,Color.WHITE,1.0)
 for enemy in enemies:
  draw_circle(enemy.pos,enemy.r*1.35,Color(ENEMY_TYPES[enemy.kind].color,0.08))
  _draw_enemy(enemy)
 var target: Variant = _nearest_enemy()
 if target!=null:
  var tr:float=target.r+11.0
  var lock_color:=Color("#72FFC2") if targeting_time>0.0 else PINK
  draw_arc(target.pos,tr,0,TAU,32,Color.WHITE,1)
  draw_arc(target.pos,tr+4,0,TAU,32,lock_color,2)
 for item in powerups:
  var col:Color=POWERUPS[item.kind].color
  if item.time>3.0 or int(item.time*7.0)%2==0:
   draw_circle(item.pos,19,Color(col,0.12))
   draw_circle(item.pos,17,Color(0.055,0.08,0.15,0.95))
   draw_arc(item.pos,17,0,TAU,28,col,2)
   _text(POWERUPS[item.kind].symbol,item.pos+Vector2(0,6),18,col)
 for chunk in debris:
  draw_set_transform(chunk.pos+screen_shake_offset,float(chunk.rot),Vector2.ONE)
  var cs:float=float(chunk.size)
  draw_rect(Rect2(-cs,-cs*0.35,cs*2.0,cs*0.7),chunk.color)
 draw_set_transform(screen_shake_offset,0,Vector2.ONE)
 for coin in coins:
  var glint:=0.72+0.28*absf(sin(float(coin.spin)))
  draw_circle(coin.pos,11.0,Color(1.0,0.82,0.28,0.16))
  draw_set_transform(coin.pos+screen_shake_offset,float(coin.spin),Vector2(1.0,0.72))
  draw_colored_polygon(PackedVector2Array([Vector2(0,-7),Vector2(5,0),Vector2(0,7),Vector2(-5,0)]),Color(1.0,0.84*glint,0.32))
 draw_set_transform(screen_shake_offset,0,Vector2.ONE)
 if weapon_rank>=3:
  for drone_i in range(2):
   var drone_side:=-1.0 if drone_i==0 else 1.0
   var drone_pos:=player+Vector2(drone_side*36.0+sin(drone_spin+drone_i)*6.0,18.0)
   draw_set_transform(drone_pos+screen_shake_offset,-PI/2.0,Vector2.ONE)
   var drone_shape:=PackedVector2Array([Vector2(0,-11),Vector2(8,8),Vector2(0,4),Vector2(-8,8)])
   draw_colored_polygon(drone_shape,Color("#10283A"))
   drone_shape.append(drone_shape[0])
   draw_polyline(drone_shape,CYAN,1.5,true)
  draw_set_transform(screen_shake_offset,0,Vector2.ONE)
 if weapon_rank>=5:
  var beam_aim:=Vector2(cos(aim_angle),sin(aim_angle))
  var beam_len:=maxf(viewport_size.x,viewport_size.y)
  var beam_a:=0.22+0.18*absf(sin(world_time*16.0))
  draw_line(player,player+beam_aim*beam_len,Color(1.0,0.95,0.75,beam_a),9.0)
  draw_line(player,player+beam_aim*beam_len,Color(1,1,1,0.9),2.0)
 for particle in particles:
  var alpha:=clampf(particle.life/particle.max,0.0,1.0)
  draw_circle(particle.pos,particle.size*alpha,Color(particle.color,alpha))
 for popup in popups:_text(popup.text,popup.pos,16,Color(popup.color,popup.time/popup.max))
 if not (invulnerable>0.0 and int(invulnerable*14.0)%2==0):
  draw_circle(player,46.0,Color(pcol,0.08))
  _draw_wingman()
  _draw_player()
  _draw_speed_lines()
  _draw_nova_beam()
 _draw_incoming()

func _draw_player() -> void:
 var cfg:=_ship()
 var r:=float(cfg.size)
 var primary:Color=cfg.primary
 var secondary:Color=cfg.secondary
 var t:=Time.get_ticks_msec()/1000.0
 var thrust:=clampf(velocity.length()/480.0,0.25,1.0)
 var flicker:=1.0+0.22*sin(t*26.0)
 draw_set_transform(player+screen_shake_offset+Vector2(18,24),aim_angle+PI/2,Vector2.ONE)
 # Ground shadow, matching the original's elevated aircraft presentation.
 draw_colored_polygon(PackedVector2Array([Vector2(0,-r*1.25),Vector2(r*0.8,r*0.55),Vector2(0,r*0.75),Vector2(-r*0.8,r*0.55)]),Color(0.01,0.02,0.06,0.38))
 draw_set_transform(player+screen_shake_offset,aim_angle+PI/2+bank*0.14,Vector2.ONE)
 # Twin/triple afterburners with animated inner hot core.
 var engines: Array[float]=[-r*0.28,r*0.28]
 if cfg.id=="titan":engines=[-r*0.38,0.0,r*0.38]
 for side in engines:
  var flame_len:=r*(1.35 if dash_time>0 else 1.05)*flicker*thrust
  draw_circle(Vector2(-r*0.78,side),r*0.22,Color(1.0,0.55,0.18,0.28*thrust))
  draw_colored_polygon(PackedVector2Array([Vector2(-r*0.7,side-r*0.2),Vector2(-r*0.7-flame_len,side),Vector2(-r*0.7,side+r*0.2)]),Color(1.0,0.42,0.12,0.9))
  draw_colored_polygon(PackedVector2Array([Vector2(-r*0.72,side-r*0.12),Vector2(-r*0.72-flame_len*0.72,side),Vector2(-r*0.72,side+r*0.12)]),primary)
  draw_colored_polygon(PackedVector2Array([Vector2(-r*0.74,side-r*0.05),Vector2(-r*0.74-flame_len*0.4,side),Vector2(-r*0.74,side+r*0.05)]),Color(1,0.97,0.9))
 # Main airframe silhouette and swept wings.
 var hull:=PackedVector2Array([Vector2(0,-r*1.35),Vector2(r*0.24,-r*0.48),Vector2(r*1.05,r*0.22),Vector2(r*0.86,r*0.52),Vector2(r*0.30,r*0.35),Vector2(0,r*0.78),Vector2(-r*0.30,r*0.35),Vector2(-r*0.86,r*0.52),Vector2(-r*1.05,r*0.22),Vector2(-r*0.24,-r*0.48)])
 draw_colored_polygon(hull,secondary)
 var sheen:=PackedVector2Array([Vector2(-r*0.05,-r*1.05),Vector2(r*0.16,-r*0.35),Vector2(r*0.05,r*0.05),Vector2(-r*0.1,-r*0.2)])
 draw_colored_polygon(sheen,Color(primary.r,primary.g,primary.b,0.55))
 var hull_outline:=hull.duplicate()
 hull_outline.append(hull_outline[0])
 draw_polyline(hull_outline,primary,2.2,true)
 if absf(bank)>0.28:
  var vapor := Color(0.85,0.93,1.0,0.18+absf(bank)*0.12)
  draw_line(Vector2(r*0.9,r*0.3),Vector2(r*1.35,r*0.55),vapor,2.0)
  draw_line(Vector2(-r*0.9,r*0.3),Vector2(-r*1.35,r*0.55),vapor,2.0)
 # Distinct hull details by ship class.
 match cfg.id:
  "viper":
   draw_colored_polygon(PackedVector2Array([Vector2(-r*0.2,-r*0.42),Vector2(-r*0.13,r*0.48),Vector2(0,r*0.65),Vector2(r*0.13,r*0.48),Vector2(r*0.2,-r*0.42)]),primary)
   for side in [-1.0,1.0]:
    draw_line(Vector2(side*r*0.62,r*0.25),Vector2(side*r*0.35,r*0.02),Color(0.65,0.95,1),2)
  "interceptor":
   draw_colored_polygon(PackedVector2Array([Vector2(0,-r*1.12),Vector2(r*0.14,r*0.45),Vector2(0,r*0.63),Vector2(-r*0.14,r*0.45)]),primary)
   draw_line(Vector2(-r*0.8,r*0.38),Vector2(-r*0.25,r*0.1),Color.WHITE,2)
   draw_line(Vector2(r*0.8,r*0.38),Vector2(r*0.25,r*0.1),Color.WHITE,2)
  "valkyrie":
   for side in [-1.0,1.0]:
    draw_circle(Vector2(side*r*0.78,r*0.28),r*0.16,secondary)
    draw_arc(Vector2(side*r*0.78,r*0.28),r*0.16,0,TAU,20,primary,2)
   draw_line(Vector2(0,-r*0.55),Vector2(0,r*0.48),Color(0.7,1,0.8),2)
  "phantom":
   draw_line(Vector2(0,-r*0.95),Vector2(0,r*0.62),Color(0.75,0.85,1),3)
   draw_line(Vector2(-r*0.7,r*0.32),Vector2(r*0.7,r*0.32),primary,2)
  "titan":
   for side in [-1.0,0.0,1.0]:
    draw_circle(Vector2(side*r*0.42,-r*0.15),r*0.13,Color(0.2,0.05,0.12))
    draw_circle(Vector2(side*r*0.42,-r*0.15),r*0.08,primary)
 # Canopy, nose emitter and navigation lights.
 draw_colored_polygon(PackedVector2Array([Vector2(0,-r*0.78),Vector2(r*0.17,-r*0.18),Vector2(0,r*0.05),Vector2(-r*0.17,-r*0.18)]),Color(0.72,0.98,1))
 draw_line(Vector2(0,-r*0.72),Vector2(0,-r*0.25),Color.WHITE,1)
 var blink:=1.0 if int(t*1000)%700<180 else 0.35
 draw_circle(Vector2(-r*0.35,-r*1.05),maxf(2.0,r*0.10),Color(1.0,0.22,0.3,blink))
 draw_circle(Vector2(r*0.35,-r*1.05),maxf(2.0,r*0.10),Color(0.25,1.0,0.55,blink))
 if muzzle_flash_time>0.0:
  var flash_strength:=clampf(muzzle_flash_time/0.07,0.0,1.0)
  var flash_radius: float = r*0.22*float(cfg.damage)
  draw_circle(Vector2(0,-r*1.38),flash_radius*1.8,Color(1.0,0.72,0.35,0.22*flash_strength))
  draw_circle(Vector2(0,-r*1.38),flash_radius,Color(1.0,0.96,0.72,0.72*flash_strength))
 draw_set_transform(screen_shake_offset,0,Vector2.ONE)
 if shield:
  var shield_r:=r*1.65+2.5*sin(t*9.0)
  draw_arc(player,shield_r,0,TAU,48,CYAN,2)
  draw_arc(player,shield_r+4,0,TAU,48,Color(0.14,0.51,0.71,0.6),1)
 if invulnerable>0 and int(invulnerable*12)%2==0:draw_arc(player,r+7,0,TAU,32,Color(1,1,1,0.65),2)
 if overdrive_time>0:
  draw_arc(player,r+11,0,TAU,40,Color(primary,0.45+0.2*sin(t*8)),2)
 if dash_time>0:draw_line(player,player-dash_direction*45,Color(primary,0.6),r*0.7)

func _draw_enemy(enemy: Dictionary) -> void:
 var spec:Dictionary=ENEMY_TYPES[enemy.kind]
 var col:Color=Color.WHITE if enemy.flash>0 else spec.color
 if enemy.kind=="boss" and enemy.boss_dying:
  col=Color(1.0,0.35,0.42,0.35+0.65*absf(sin(enemy.boss_death_timer*18.0)))
 var r:float=enemy.r
 var t:=Time.get_ticks_msec()/1000.0
 var hp_frac:=clampf(enemy.hp/float(maxi(1,enemy.max_hp)),0.0,1.0)
 var critical: bool = enemy.kind=="boss" and hp_frac<0.5
 if critical and enemy.flash<=0:col=Color(1.0,0.22,0.30)
 var hull_angle:float=enemy.aim
 if enemy.kind=="gunship":hull_angle=enemy.get("hull_angle",PI/2)
 draw_set_transform(enemy.pos+screen_shake_offset+Vector2(15,20),hull_angle+PI/2,Vector2.ONE)
 draw_colored_polygon(PackedVector2Array([Vector2(0,-r),Vector2(r*0.65,r*0.45),Vector2(0,r*0.65),Vector2(-r*0.65,r*0.45)]),Color(0.01,0.02,0.07,0.42))
 draw_set_transform(enemy.pos+screen_shake_offset,hull_angle+PI/2,Vector2.ONE)
 var flame_len:=r*(0.65+0.22*sin(t*18.0+enemy.uid))
 if enemy.kind=="interceptor":
  for side in [-1.0,1.0]:
   draw_colored_polygon(PackedVector2Array([Vector2(-r*0.62,side*r*0.22-r*0.10),Vector2(-r*0.62-flame_len*1.45,side*r*0.22),Vector2(-r*0.62,side*r*0.22+r*0.10)]),col)
 elif enemy.kind=="boss":
  for side in [-1.0,1.0]:
   draw_colored_polygon(PackedVector2Array([Vector2(-r*0.82,side*r*0.86-r*0.14),Vector2(-r*0.82-flame_len*1.15,side*r*0.86),Vector2(-r*0.82,side*r*0.86+r*0.14)]),col)
 else:
  draw_colored_polygon(PackedVector2Array([Vector2(-r*0.72,-r*0.18),Vector2(-r*0.72-flame_len,0),Vector2(-r*0.72,r*0.18)]),col)
 if enemy.kind=="scout":
  var shape:=PackedVector2Array([Vector2(0,-r),Vector2(r*0.82,-r*0.15),Vector2(r*0.65,r*0.68),Vector2(0,r*0.42),Vector2(-r*0.65,r*0.68),Vector2(-r*0.82,-r*0.15)])
  draw_colored_polygon(shape,Color(0.22,0.07,0.16))
  shape.append(shape[0]);draw_polyline(shape,col,2.5,true)
  draw_circle(Vector2(r*0.24,0),r*0.20,Color(1.0,0.82+0.15*sin(t*11+enemy.uid),0.88))
 elif enemy.kind=="interceptor":
  var shape2:=PackedVector2Array([Vector2(0,-r*1.25),Vector2(r*0.3,-r*0.15),Vector2(r*1.0,r*0.55),Vector2(r*0.5,r*0.35),Vector2(0,r*0.78),Vector2(-r*0.5,r*0.35),Vector2(-r*1.0,r*0.55),Vector2(-r*0.3,-r*0.15)])
  draw_colored_polygon(shape2,Color(0.22,0.16,0.05));shape2.append(shape2[0]);draw_polyline(shape2,col,2.5,true)
  draw_circle(Vector2(0,-r*0.18),r*0.17,Color(1.0,0.9,0.65))
 elif enemy.kind=="gunship":
  var shape3:=PackedVector2Array([Vector2(0,-r),Vector2(r*0.45,-r*0.4),Vector2(r*1.2,r*0.3),Vector2(r*0.8,r*0.8),Vector2(-r*0.8,r*0.8),Vector2(-r*1.2,r*0.3),Vector2(-r*0.45,-r*0.4)])
  draw_colored_polygon(shape3,Color(0.12,0.16,0.32));shape3.append(shape3[0]);draw_polyline(shape3,col,3,true)
  for side in [-1.0,1.0]:
   var mount:=Vector2(r*0.10,side*r*0.58)
   draw_circle(mount,r*0.22,Color(0.11,0.06,0.18))
   draw_arc(mount,r*0.22,0,TAU,24,col,2)
   var track:Vector2=(player-enemy.pos).normalized()
   draw_line(mount,mount+track*r*0.52,Color.WHITE,3)
 elif enemy.kind=="swarmer":
  var swarmer_shape:=PackedVector2Array([Vector2(0,-r*1.2),Vector2(r*0.8,r*0.5),Vector2(0,r*0.2),Vector2(-r*0.8,r*0.5)])
  draw_colored_polygon(swarmer_shape,Color(0.15,0.05,0.25))
  swarmer_shape.append(swarmer_shape[0])
  draw_polyline(swarmer_shape,col,2.5,true)
  draw_circle(Vector2(0,-r*0.2),r*0.18,Color.WHITE)
 elif enemy.kind=="sniper":
  var sniper_shape:=PackedVector2Array([Vector2(0,-r*1.3),Vector2(r*0.9,0),Vector2(0,r*1.1),Vector2(-r*0.9,0)])
  draw_colored_polygon(sniper_shape,Color(0.05,0.15,0.1))
  sniper_shape.append(sniper_shape[0])
  draw_polyline(sniper_shape,col,2.5,true)
  draw_line(Vector2(0,-r*1.8),Vector2(0,r*0.3),col,1.5)
  draw_arc(Vector2(0,r*0.3),r*0.25,0,TAU,16,col,1.5)
 elif enemy.kind=="kamikaze":
  var kamikaze_shape:=PackedVector2Array([Vector2(0,-r*1.2),Vector2(r*0.7,r*0.6),Vector2(0,r*0.3),Vector2(-r*0.7,r*0.6)])
  draw_colored_polygon(kamikaze_shape,Color(0.25,0.08,0.02))
  kamikaze_shape.append(kamikaze_shape[0])
  draw_polyline(kamikaze_shape,col,2.5,true)
  draw_circle(Vector2(0,r*0.6),r*0.22,Color(1,0.4,0.1))
 elif enemy.kind=="shielder":
  draw_circle(Vector2.ZERO,r,Color(0.05,0.15,0.2))
  draw_arc(Vector2.ZERO,r,0,TAU,24,col,3.0)
  var shield_fraction: float = clampf(float(enemy.get("shield_hp",0.0))/3.0,0.0,1.0)
  if shield_fraction > 0.0:
   draw_arc(Vector2.ZERO,r+6.0,0,TAU*shield_fraction,28,Color(0.3,0.85,1.0,0.75),2.5)
 elif enemy.kind=="splitter":
  var hexagon:=PackedVector2Array()
  for i in range(6):
   hexagon.append(Vector2(cos(float(i)*TAU/6.0),sin(float(i)*TAU/6.0))*r)
  draw_colored_polygon(hexagon,Color(0.2,0.05,0.15))
  hexagon.append(hexagon[0])
  draw_polyline(hexagon,col,2.5,true)
  draw_circle(Vector2.ZERO,r*0.35,Color(1,0.7,0.9))
 elif enemy.kind=="boss":
  var shape4:=PackedVector2Array([Vector2(0,-r*1.5),Vector2(r*0.45,-r*0.45),Vector2(r*1.25,r*0.6),Vector2(r*0.7,r*0.9),Vector2(0,r*0.5),Vector2(-r*0.7,r*0.9),Vector2(-r*1.25,r*0.6),Vector2(-r*0.45,-r*0.45)])
  draw_colored_polygon(shape4,Color(0.18,0.06,0.16));shape4.append(shape4[0]);draw_polyline(shape4,col,4,true)
  var rot: float = enemy.rot*(1.8 if critical else 1.0)
  var core:=PackedVector2Array()
  for i in range(6):core.append(Vector2(cos(rot+i*TAU/6),sin(rot+i*TAU/6))*r*0.38)
  core.append(core[0]);draw_polyline(core,Color(1.0,0.43,0.43) if critical else Color(1.0,0.76,0.92),2.5,true)
  draw_circle(Vector2.ZERO,r*0.13,Color.WHITE)
  var track2:Vector2=(player-enemy.pos).normalized()
  for side in [-1.0,1.0]:
   var mount2:=Vector2(r*0.08,side*r*0.56)
   draw_arc(mount2,r*0.14,0,TAU,20,col,2)
   draw_line(mount2,mount2+track2*r*0.36,Color.WHITE,3)
 draw_set_transform(screen_shake_offset,0,Vector2.ONE)
 # Boss health ring, gunship health bar only after damage.
 if enemy.kind=="boss":
  draw_arc(enemy.pos,r+18,-PI/2,-PI/2+TAU*maxf(0.03,hp_frac),64,col,4)
  if enemy.boss_telegraph > 0.0:
   var pulse := 1.0 + sin(world_time * 40.0) * 0.3
   draw_arc(enemy.pos,r*1.5*pulse,0,TAU,32,Color(1,0.15,0.15,0.8),3)
  if enemy.boss_invuln > 0.0:
   draw_arc(enemy.pos,r*1.7,0,TAU,32,Color(1,1,1,0.5),2)
 elif enemy.kind=="gunship" and enemy.hp<enemy.max_hp:
  var bw:=r*1.6
  draw_rect(Rect2(enemy.pos.x-bw/2,enemy.pos.y-r-12,bw,4),Color(0.16,0.08,0.22))
  draw_rect(Rect2(enemy.pos.x-bw/2,enemy.pos.y-r-12,bw*hp_frac,4),col)
 draw_set_transform(screen_shake_offset,0,Vector2.ONE)
func _draw_hud(size: Vector2) -> void:
 var scale_ui:=clampf(minf(size.x/540.0,size.y/960.0),0.82,1.35)
 var left:=18.0*scale_ui
 var top:=safe_top+18.0*scale_ui
 draw_rect(Rect2(8.0*scale_ui,10.0*scale_ui,size.x*0.47,106.0*scale_ui),Color(0.01,0.025,0.06,0.76))
 _text(_loc("امتیاز: %s" % _fa_number(score),"SCORE: %d" % score),Vector2(left,top+20.0*scale_ui),23,_ship().primary,false)
 _text(_loc("اعتبار: %s" % _fa_number(credits),"CREDITS: %d" % credits),Vector2(left,top+52.0*scale_ui),18,GOLD,false)
 _text(_ship().name,Vector2(left,top+84.0*scale_ui),16,Color("#C4D5E9"),false)
 var heart_x:=left
 var heart_y:=top+102.0*scale_ui
 for i in range(max_hp):
  var col:=PINK if i<hp else Color("#39445B")
  draw_rect(Rect2(heart_x+i*29.0*scale_ui,heart_y,23.0*scale_ui,13.0*scale_ui),col,true)
 var header:=Rect2(size.x*0.51,12.0*scale_ui,size.x*0.46,90.0*scale_ui)
 draw_rect(header,Color(0.01,0.025,0.06,0.76))
 _text(_loc("مرحلهٔ %s" % _fa_number(stage),"MISSION %d" % stage),Vector2(header.position.x+header.size.x*0.5,top+18.0*scale_ui),18,GOLD)
 _text(_loc("موج %s از %s" % [_fa_number(subwave),_fa_number(total_subwaves)],"WAVE %d / %d" % [subwave,total_subwaves]),Vector2(header.position.x+header.size.x*0.5,top+48.0*scale_ui),16,Color.WHITE)
 var bar:=Rect2(header.position.x+header.size.x*0.10,top+65.0*scale_ui,header.size.x*0.80,7.0*scale_ui)
 draw_rect(bar,Color("#263650"))
 var segment:=bar.size.x/float(maxi(1,total_subwaves))
 for i in range(subwave):
  draw_rect(Rect2(bar.position.x+i*segment+2,bar.position.y+1,maxf(2.0,segment-4),5.0*scale_ui),GREEN)
 var status_y:=size.y-184.0*scale_ui
 var status:Array[String]=[]
 if shield:status.append(_loc("سپر محافظ فعال","SHIELD ACTIVE"))
 if overdrive_time>0.0:status.append(_loc("قدرت شلیک: %s" % _fa_decimal(overdrive_time),"OVERDRIVE %.1fs" % overdrive_time))
 if magnet_time>0.0:status.append(_loc("جذب جایزه: %s" % _fa_decimal(magnet_time),"MAGNET %.1fs" % magnet_time))
 if slow_time>0.0:status.append(_loc("کندسازی زمان: %s" % _fa_decimal(slow_time),"TIME DILATION %.1fs" % slow_time))
 if targeting_time>0.0:status.append(_loc("هدف‌گیری هوشمند: %s" % _fa_decimal(targeting_time),"SMART TARGETING %.1fs" % targeting_time))
 if wingman_time>0.0:status.append(_loc("جنگندهٔ کمکی: %s" % _fa_decimal(wingman_time),"WINGMAN %.1fs" % wingman_time))
 for i in range(status.size()):
  _text(status[i],Vector2(left,status_y+i*25.0*scale_ui),16,GREEN if i%2==0 else CYAN,false)
 var pip_y:=size.y-62.0*scale_ui-safe_bottom
 _text(_loc("سلاح","WEAPON"),Vector2(size.x*0.5-78.0*scale_ui,pip_y+6.0),13,Color("#C4D5E9"),false)
 for pip_i in range(5):
  draw_rect(Rect2(size.x*0.5-18.0*scale_ui+pip_i*18.0*scale_ui,pip_y,12.0*scale_ui,7.0*scale_ui),GOLD if pip_i<weapon_rank else Color("#263650"))
 _text(_loc("زنجیره ×%s" % _fa_number(combo),"COMBO x%d" % combo),Vector2(size.x*0.5,size.y-28.0*scale_ui-safe_bottom),24 if combo>=6 else 19,GOLD if combo<6 else Color("#FFE38A"))
 var meter:=Rect2(left,heart_y+22.0*scale_ui,148.0*scale_ui,7.0*scale_ui)
 draw_rect(meter,Color(0.02,0.04,0.07,0.82))
 draw_rect(Rect2(meter.position,Vector2(meter.size.x*clampf(nova_charge/100.0,0.0,1.0),meter.size.y)),GOLD if nova_charge>=99.5 else CYAN)
 if banner_time>0.0:
  var banner_col:=PINK if banner_title=="هشدار" or banner_title=="WARNING" else CYAN
  _text(banner_title,Vector2(size.x*0.5,size.y*0.30),40 if banner_col==PINK else 34,banner_col)
  _text(banner_subtitle,Vector2(size.x*0.5,size.y*0.36),19,GOLD)


func _draw_menu(size: Vector2) -> void:
 var t:=Time.get_ticks_msec()/1000.0
 var header:=Rect2(size.x*0.055,size.y*0.06,size.x*0.89,size.y*0.39)
 draw_rect(header,Color(0.025,0.065,0.15,0.86))
 draw_rect(header,Color("#2D91CD"),false,2)
 _text("PARVAZ",Vector2(size.x*0.5,size.y*0.16+sin(t*1.4)*2.5),mini(48,int(size.x*0.12)),CYAN)
 _text("AIR COMBAT • CAMPAIGN EDITION",Vector2(size.x*0.5,size.y*0.24),13,Color("#96B7DC"))
 var preview:=Vector2(size.x*0.5,size.y*0.335)
 draw_arc(preview,48,0,TAU,48,Color(_ship().primary,0.24),3)
 draw_arc(preview,37,0,TAU,40,Color(_ship().primary,0.12),2)
 _draw_ship_icon(preview,_ship().primary,38,_ship().id)
 _text("ACTIVE FIGHTER / "+_ship().name,Vector2(size.x*0.5,size.y*0.425),13,_ship().primary)
 var strip:=Rect2(size.x*0.08,size.y*0.465,size.x*0.84,36)
 draw_rect(strip,Color(0.04,0.09,0.17,0.95))
 draw_rect(strip,Color("#2D648E"),false,1)
 _text("CAMPAIGN %d/%d CLEARED • BEST %d • CR %d" % [max_unlocked_stage-1+int(campaign_complete),CAMPAIGN_STAGE_COUNT,best_stage,credits],Vector2(size.x*0.5,size.y*0.49),14,GOLD)
 _button(Rect2(size.x*0.18,size.y*0.535,size.x*0.64,size.y*0.082),"CAMPAIGN / LEVEL SELECT",GREEN)
 _button(Rect2(size.x*0.18,size.y*0.617,size.x*0.64,size.y*0.082),"HANGAR • FLEET %d/%d" % [unlocked_ships.size(),SHIPS.size()],GOLD)
 _button(Rect2(size.x*0.18,size.y*0.699,size.x*0.64,size.y*0.082),"SETTINGS",CYAN)
 _button(Rect2(size.x*0.18,size.y*0.781,size.x*0.64,size.y*0.082),"FLIGHT SCHOOL / HELP",PURPLE)
 _button(Rect2(size.x*0.18,size.y*0.863,size.x*0.64,size.y*0.082),"ACHIEVEMENTS",Color("#8E9BFF"))
 _text("DRAG TO STEER • AUTO FIRE • TAP DASH",Vector2(size.x*0.5,size.y*0.95),11,Color("#879EBE"))
 _button(Rect2(size.x-78,12,66,42),"MUTE" if muted else "AUDIO",PINK if muted else CYAN)

func _draw_hangar(size: Vector2) -> void:
 _button(Rect2(size.x-78,12,66,42),"MUTE" if muted else "AUDIO",PINK if muted else CYAN)
 _text("FLEET HANGAR",Vector2(size.x*0.5,size.y*0.10),36,CYAN)
 _text("CREDITS %d • TAP TO EQUIP OR UNLOCK" % credits,Vector2(size.x*0.5,size.y*0.16),12,GOLD)
 _button(Rect2(12,12,130,48),"BACK",GOLD)
 var columns:=2 if size.x<650 else 4
 var card_width:=size.x/columns
 var card_height:=size.y*0.17 if size.x<650 else size.y*0.37
 var top:=size.y*0.20
 for i in range(SHIPS.size()):
  var ship:Dictionary=SHIPS[i]
  var row:=floori(float(i)/float(columns))
  var col:=i%columns
  var rect:=Rect2(col*card_width+8,top+row*card_height,card_width-16,card_height-8)
  var unlocked:=unlocked_ships.has(ship.id)
  var equipped: bool = selected_ship==ship.id
  draw_rect(rect,Color(0.06,0.09,0.17,0.96))
  draw_rect(rect,Color(ship.primary,0.85 if equipped else 0.6),false,3 if equipped else 2)
  _text(ship.name,Vector2(rect.position.x+rect.size.x*0.5,rect.position.y+28),16,ship.primary)
  _text(ship.role,Vector2(rect.position.x+rect.size.x*0.5,rect.position.y+52),11,Color.WHITE)
  _draw_ship_icon(Vector2(rect.position.x+rect.size.x*0.5,rect.position.y+rect.size.y*0.43),ship.primary,int(ship.size),ship.id)
  _text("ARMOR %d • DMG %d%% • RATE %.2f" % [ship.hp,int(ship.damage*100),ship.rate],Vector2(rect.position.x+rect.size.x*0.5,rect.position.y+rect.size.y*0.67),10,Color("#A8B9D7"))
  _text(ship.ability,Vector2(rect.position.x+rect.size.x*0.5,rect.position.y+rect.size.y*0.79),10,GOLD)
  var status: String="EQUIPPED" if equipped else ("UNLOCKED" if unlocked else "REACH STAGE %d" % ship.stage)
  _text(status,Vector2(rect.position.x+rect.size.x*0.5,rect.position.y+rect.size.y*0.91),12,GREEN if unlocked else PINK)

func _draw_ship_icon(pos: Vector2,color: Color,r: int,ship_id: String="viper") -> void:
 var shape:=PackedVector2Array()
 match ship_id:
  "viper":shape=PackedVector2Array([Vector2(0,-r*1.3),Vector2(r*0.25,-r*0.25),Vector2(r*1.05,r*0.4),Vector2(r*0.72,r*0.55),Vector2(0,r*0.35),Vector2(-r*0.72,r*0.55),Vector2(-r*1.05,r*0.4),Vector2(-r*0.25,-r*0.25)])
  "interceptor":shape=PackedVector2Array([Vector2(0,-r*1.35),Vector2(r*0.22,r*0.55),Vector2(r*0.9,r*0.8),Vector2(r*0.45,r*0.25),Vector2(0,r*0.6),Vector2(-r*0.45,r*0.25),Vector2(-r*0.9,r*0.8),Vector2(-r*0.22,r*0.55)])
  "valkyrie":shape=PackedVector2Array([Vector2(0,-r*1.25),Vector2(r*0.3,-r*0.25),Vector2(r*1.1,r*0.25),Vector2(r*0.8,r*0.55),Vector2(r*0.38,r*0.35),Vector2(0,r*0.7),Vector2(-r*0.38,r*0.35),Vector2(-r*0.8,r*0.55),Vector2(-r*1.1,r*0.25),Vector2(-r*0.3,-r*0.25)])
  "phantom":shape=PackedVector2Array([Vector2(0,-r*1.4),Vector2(r*0.18,r*0.55),Vector2(r*0.85,r*0.35),Vector2(r*0.45,r*0.72),Vector2(0,r*0.4),Vector2(-r*0.45,r*0.72),Vector2(-r*0.85,r*0.35),Vector2(-r*0.18,r*0.55)])
  "titan":shape=PackedVector2Array([Vector2(0,-r*1.2),Vector2(r*0.4,-r*0.25),Vector2(r*1.25,r*0.5),Vector2(r*0.9,r*0.85),Vector2(r*0.35,r*0.55),Vector2(0,r*0.75),Vector2(-r*0.35,r*0.55),Vector2(-r*0.9,r*0.85),Vector2(-r*1.25,r*0.5),Vector2(-r*0.4,-r*0.25)])
 if shape.is_empty():
  shape=PackedVector2Array([Vector2(0,-r*1.3),Vector2(r*0.25,-r*0.25),Vector2(r*1.0,r*0.45),Vector2(r*0.6,r*0.55),Vector2(0,r*0.35),Vector2(-r*0.6,r*0.55),Vector2(-r*1.0,r*0.45),Vector2(-r*0.25,-r*0.25)])
 draw_set_transform(pos,0,Vector2.ONE)
 draw_colored_polygon(shape,color)
 shape.append(shape[0])
 draw_polyline(shape,Color(0.78,0.95,1.0),2.0,true)
 draw_set_transform(Vector2.ZERO)
 draw_colored_polygon(PackedVector2Array([Vector2(0,-r*0.85),Vector2(r*0.15,-r*0.05),Vector2(0,r*0.18),Vector2(-r*0.15,-r*0.05)]),CYAN)
 if ship_id=="titan":
  for side in [-1.0,0.0,1.0]:draw_circle(pos+Vector2(side*r*0.4,-r*0.12),r*0.1,Color.WHITE)
 else:
  for side in [-1.0,1.0]:draw_circle(pos+Vector2(side*r*0.35,r*0.38),r*0.08,Color.WHITE)

func _draw_settings(size: Vector2) -> void:
 _button(Rect2(size.x-78,12,66,42),"MUTE" if muted else "AUDIO",PINK if muted else CYAN)
 _text("SYSTEM SETTINGS",Vector2(size.x*0.5,size.y*0.16),38,CYAN)
 _button(Rect2(12,12,130,48),"BACK",GOLD)
 _text("DIFFICULTY",Vector2(size.x*0.5,size.y*0.30),22,Color.WHITE)
 _button(Rect2(size.x*0.18,size.y*0.22,size.x*0.64,size.y*0.055),"ACHIEVEMENTS %d/%d • KILLS %d" % [achievements.size(),ACHIEVEMENTS.size(),total_kills],GOLD)
 var ids:Array[String]=["easy","normal","hard","nightmare"]
 for i in range(4):
  var rect:=Rect2(i*size.x/4+5,size.y*0.34,size.x/4-10,56)
  var col:=CYAN if ids[i]==difficulty else PURPLE
  draw_rect(rect,Color(col,0.2))
  draw_rect(rect,col,false,2)
  _text(DIFFICULTIES[ids[i]].label,Vector2(rect.position.x+rect.size.x/2,rect.position.y+35),14,Color.WHITE)
 _button(Rect2(size.x*0.18,size.y*0.52,size.x*0.64,62),"SOUND: "+("MUTED" if muted else "ON"),CYAN)
 _button(Rect2(size.x*0.18,size.y*0.64,size.x*0.64,62),"FRAME RATE: %d FPS" % target_fps,GOLD)
 _text("TOTAL KILLS %d • PLAYTIME %dm • RUNS %d" % [total_kills,int(total_playtime/60.0),total_runs],Vector2(size.x*0.5,size.y*0.47),12,Color("#A5B4D6"))
 _text("SFX VOLUME",Vector2(size.x*0.5,size.y*0.79),16,Color.WHITE)
 draw_rect(Rect2(size.x*0.2,size.y*0.82,size.x*0.6,8),Color("#25324D"))
 draw_rect(Rect2(size.x*0.2,size.y*0.82,size.x*0.6*sfx_volume,8),CYAN)
 _text("MUSIC VOLUME",Vector2(size.x*0.5,size.y*0.89),16,Color.WHITE)
 draw_rect(Rect2(size.x*0.2,size.y*0.92,size.x*0.6,8),Color("#25324D"))
 draw_rect(Rect2(size.x*0.2,size.y*0.92,size.x*0.6*music_volume,8),PURPLE)

func _draw_achievements(size: Vector2) -> void:
 _button(Rect2(size.x-78,12,66,42),"MUTE" if muted else "AUDIO",PINK if muted else CYAN)
 _text("ACHIEVEMENTS",Vector2(size.x*0.5,size.y*0.10),36,GOLD)
 _button(Rect2(12,12,130,48),"BACK",CYAN)
 for i in range(ACHIEVEMENTS.size()):
  var entry:Dictionary=ACHIEVEMENTS[i]
  var row_h:=size.y*0.052
  var y:=size.y*0.17+i*row_h
  var unlocked:=achievements.has(entry.id)
  draw_rect(Rect2(size.x*0.08,y,size.x*0.84,row_h-3),Color(0.08,0.1,0.18,0.95))
  _text(entry.name.to_upper(),Vector2(size.x*0.32,y+row_h*0.68),13,GOLD if unlocked else Color("#66718A"))
  _text(entry.desc,Vector2(size.x*0.68,y+row_h*0.68),11,Color.WHITE if unlocked else Color("#66718A"))

func _draw_game_over(size: Vector2) -> void:
 _button(Rect2(size.x-78,12,66,42),"MUTE" if muted else "AUDIO",PINK if muted else CYAN)
 _draw_overlay(size,"MISSION FAILED","SCORE %d • RECORD %d" % [score,high_score],PINK)
 _text("STAGE %d • WAVE %d • CREDITS %d" % [stage,subwave,credits],Vector2(size.x*0.5,size.y*0.61),15,GOLD)
 _button(Rect2(size.x*0.2,size.y*0.65,size.x*0.6,66),"RETRY",CYAN)
 _button(Rect2(size.x*0.2,size.y*0.76,size.x*0.6,60),"MAIN MENU",GOLD)

func _draw_overlay(size: Vector2,title: String,subtitle: String,color: Color) -> void:
 draw_rect(Rect2(Vector2.ZERO,size),Color(0,0,0,0.72))
 _text(title,Vector2(size.x*0.5,size.y*0.45),42,color)
 _text(subtitle,Vector2(size.x*0.5,size.y*0.55),18,Color.WHITE)

func _button(rect: Rect2,label: String,color: Color) -> void:
 draw_rect(rect,Color(0.06,0.1,0.19,0.95))
 draw_rect(rect,color,false,2)
 _text(label,rect.position+Vector2(rect.size.x*0.5,rect.size.y*0.62),18,color)

func _text(value: String,pos: Vector2,size: int,color: Color,centered: bool=true) -> void:
 var font: Font = hud_font if hud_font != null else ThemeDB.fallback_font
 if font == null:
  font = SystemFont.new()
 var width: float = font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
 draw_string(font,Vector2(pos.x-width*0.5 if centered else pos.x,pos.y),value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func _impact(direction: Vector2, magnitude: float, stop_duration: float = 0.0) -> void:
 screen_shake = maxf(screen_shake,magnitude)
 if direction.length_squared()>0.01:
  screen_shake_dir = direction.normalized()
 if stop_duration>0.0:
  hitstop_time = maxf(hitstop_time,stop_duration)


func _spawn_sparks(pos: Vector2, color: Color, direction: Vector2, count: int = 6) -> void:
 var base := direction.normalized() if direction.length_squared()>0.01 else Vector2.UP
 var base_angle := base.angle()
 for i in range(count):
  var a := base_angle+rng.randf_range(-0.7,0.7)
  var spd := rng.randf_range(180.0,320.0)
  particles.append({
   "pos":pos,
   "vel":Vector2(cos(a),sin(a))*spd,
   "life":rng.randf_range(0.18,0.32),
   "max":0.32,
   "color":color,
   "size":rng.randf_range(1.8,3.0)
  })
 if particles.size()>220:
  particles=particles.slice(particles.size()-220)
