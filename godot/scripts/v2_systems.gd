extends RefCounted

const BOSS_PROFILES := {
	3: {"fa": "شاهین آهنین", "en": "IRON HAWK", "color": Color8(255, 130, 70), "pattern": "spread"},
	4: {"fa": "بافنده طوفان", "en": "STORM WEAVER", "color": Color8(180, 105, 255), "pattern": "spiral"},
	5: {"fa": "دژ سپر", "en": "AEGIS BASTION", "color": Color8(75, 225, 255), "pattern": "curtain"},
	6: {"fa": "شکارچی کسوف", "en": "ECLIPSE HUNTER", "color": Color8(255, 200, 75), "pattern": "sniper_fan"},
	7: {"fa": "گرداب سرخ", "en": "CRIMSON VORTEX", "color": Color8(255, 75, 115), "pattern": "spiral"},
	8: {"fa": "فرمانده آسمان", "en": "SKY COMMANDER", "color": Color8(95, 255, 175), "pattern": "curtain"},
	9: {"fa": "ابر توفنده", "en": "RED OVERLORD", "color": Color8(255, 95, 85), "pattern": "spread"},
	10: {"fa": "تیغ سپیده", "en": "DAWN BLADE", "color": Color8(255, 225, 120), "pattern": "sniper_fan"},
	11: {"fa": "قلب صاعقه", "en": "STORM HEART", "color": Color8(165, 120, 255), "pattern": "spiral"},
	12: {"fa": "پادشاه خلأ", "en": "VOID EMPEROR", "color": Color8(255, 65, 145), "pattern": "curtain"}
}

const DAILY_REWARDS := [350, 500, 750, 1000, 1400, 1800, 3000]

const DAILY_MISSION_POOL := [
	{"id": "kills_60", "target": 60, "reward": 450, "fa": "۶۰ دشمن را نابود کن", "en": "Destroy 60 enemies"},
	{"id": "boss_1", "target": 1, "reward": 600, "fa": "۱ باس را شکست بده", "en": "Defeat 1 boss"},
	{"id": "powerups_10", "target": 10, "reward": 400, "fa": "۱۰ پاورآپ جمع کن", "en": "Collect 10 power-ups"},
	{"id": "combo_8", "target": 8, "reward": 500, "fa": "به کمبوی ۸ برس", "en": "Reach an 8x combo"}
]

const STAGE_MODIFIERS := {
	1: {"fa": "گشت آزمایشی", "en": "PATROL SWEEP", "hp_mult": 1.0},
	2: {"fa": "کمین ابرها", "en": "CLOUD AMBUSH", "hp_mult": 1.08},
	3: {"fa": "دره تله‌دار", "en": "CANYON CROSSFIRE", "hp_mult": 1.15},
	4: {"fa": "توفان شبانه", "en": "NIGHT SQUALL", "hp_mult": 1.22},
	5: {"fa": "دیوار سپرها", "en": "SHIELD WALL", "hp_mult": 1.30},
	6: {"fa": "کمین تک‌تیرانداز", "en": "SNIPER GAUNTLET", "hp_mult": 1.38},
	7: {"fa": "هجوم زنبورها", "en": "SWARM SURGE", "hp_mult": 1.46},
	8: {"fa": "نبرد ناوگان", "en": "SKY COMMAND", "hp_mult": 1.55},
	9: {"fa": "آسمان سرخ", "en": "RED OVERCAST", "hp_mult": 1.65},
	10: {"fa": "باران آتش", "en": "DAWN BARRAGE", "hp_mult": 1.75},
	11: {"fa": "قلب طوفان", "en": "STORM HEART", "hp_mult": 1.88},
	12: {"fa": "پرواز نهایی", "en": "FINAL FLIGHT", "hp_mult": 2.05}
}

static func get_boss_profile(stage_num: int) -> Dictionary:
	if BOSS_PROFILES.has(stage_num):
		return BOSS_PROFILES[stage_num]
	var keys := BOSS_PROFILES.keys()
	var idx := absi(stage_num) % keys.size()
	return BOSS_PROFILES[keys[idx]]

static func get_boss_name(stage_num: int, lang: String) -> String:
	var prof := get_boss_profile(stage_num)
	return str(prof.get("fa" if lang == "fa" else "en", "DREADNOUGHT"))

static func get_boss_color(stage_num: int) -> Color:
	var prof := get_boss_profile(stage_num)
	return prof.get("color", Color8(255, 85, 120))

static func get_stage_modifier(stage_num: int) -> Dictionary:
	return STAGE_MODIFIERS.get(stage_num, {"fa": "موج بی‌نهایت", "en": "ENDLESS SURGE", "hp_mult": 1.0 + float(maxi(0, stage_num - 1)) * 0.16})

static func get_pilot_rank(total_kills: int, best_stage: int, bosses_count: int) -> Dictionary:
	var xp := total_kills * 5 + (best_stage - 1) * 120 + bosses_count * 250
	var level := 1 + int(floor(sqrt(float(maxi(0, xp)) / 180.0)))
	var titles_fa := ["خلبان تازه‌کار", "شکارچی آسمان", "ستوان هوایی", "فرمانده اسکادران", "آس نبرد", "افسانه پرواز"]
	var titles_en := ["CADET", "SKY HUNTER", "FLIGHT LT.", "SQUADRON LEAD", "ACE PILOT", "SKY LEGEND"]
	var tier := mini(titles_fa.size() - 1, int(floor(float(level - 1) / 3.0)))
	return {"level": level, "xp": xp, "fa": titles_fa[tier], "en": titles_en[tier]}

static func today_key() -> String:
	return Time.get_date_string_from_system()
