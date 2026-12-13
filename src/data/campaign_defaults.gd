extends RefCounted

static func load_prototype_rules(database: CsvDatabase) -> Dictionary:
	var rows := database.get_confirmed("economy_rules")
	if rows.is_empty():
		push_error("Keine bestätigten Wirtschaftswerte in der CSV-Datenbank gefunden.")
		return {}

	var rules: Dictionary = {}
	for row in rows:
		var key: String = row.get("key", "")
		var value: String = row.get("value", "")
		if key.is_empty() or rules.has(key) or database.is_field_placeholder(row, "value"):
			push_error("Ungültiger oder doppelter Wirtschaftsschlüssel: " + key)
			return {}
		rules[key] = value

	var integer_keys: Array[String] = [
		"starting_money",
		"starting_supplies",
		"starting_spare_parts",
		"starting_day",
		"starting_year",
		"days_per_season",
		"seasons_per_year",
		"mission_advance_percent"
	]
	for key in integer_keys:
		var value: String = rules.get(key, "")
		if not value.is_valid_int():
			push_error("Wirtschaftswert fehlt oder ist keine ganze Zahl: " + key)
			return {}
		rules[key] = int(value)

	if (
		int(rules["starting_money"]) < 0
		or int(rules["starting_supplies"]) < 0
		or int(rules["starting_spare_parts"]) < 0
		or int(rules["starting_day"]) < 1
		or int(rules["starting_day"]) > int(rules["days_per_season"])
		or int(rules["days_per_season"]) < 1
		or int(rules["seasons_per_year"]) != 4
		or int(rules["mission_advance_percent"]) != 50
		or rules.get("starting_season", "") != "spring"
	):
		push_error("Die Prototyp-Wirtschaftswerte in economy_rules.csv sind ungültig.")
		return {}

	return rules
