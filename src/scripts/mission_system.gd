class_name MissionSystem
extends RefCounted

var _offers: Array[Dictionary] = []
var _database: CsvDatabase


func _init(database: CsvDatabase = null) -> void:
	_database = database
	if _database == null:
		_database = CsvDatabase.new()
		if not _database.load_all():
			return
	elif not _database.is_loaded():
		push_error("Die CSV-Datenbank muss vor dem Missionssystem geladen sein.")
		return
	_offers = _load_offers()


func get_offers() -> Array[Dictionary]:
	return _offers.duplicate(true)


func accept_offer(
	mission_id: String, campaign_state: CampaignState, mage_abilities: Array[String]
) -> Dictionary:
	var offer: Dictionary = {}
	for candidate in _offers:
		if candidate.get("id", "") == mission_id:
			offer = candidate
			break
	if offer.is_empty():
		return {"ok": false, "error": "Dieses Missionsangebot ist nicht verfügbar."}
	if campaign_state.accepted_missions.has(mission_id):
		return {"ok": false, "error": "Diese Mission wurde bereits angenommen."}

	var required_ability: String = offer.get("required_ability_id", CsvDatabase.NONE)
	if _database.is_field_placeholder(offer, "required_ability_id"):
		return {"ok": false, "error": "Die Missionsvoraussetzung ist noch nicht festgelegt."}
	if required_ability != CsvDatabase.NONE and not mage_abilities.has(required_ability):
		return {"ok": false, "error": "Der Magier besitzt das erforderliche Talent nicht."}

	var reward: int = int(offer["reward_total"])
	var advance_percent: int = campaign_state.mission_advance_percent
	var advance := int(reward * advance_percent / 100.0)
	if not campaign_state.record_money_change(
		"mission_advance", "Anzahlung: " + str(offer["name_de"]), advance
	):
		return {"ok": false, "error": "Die Anzahlung konnte nicht gebucht werden."}

	campaign_state.accepted_missions[mission_id] = true
	campaign_state.active_missions.append(
		{
			"definition_id": mission_id,
			"status": "accepted",
			"deposit_paid": advance,
			"payout_pending": reward - advance
		}
	)
	return {"ok": true, "error": "", "deposit": advance}


func _load_offers() -> Array[Dictionary]:
	var rows := _database.get_all("missions")
	var offers: Array[Dictionary] = []
	var ids: Dictionary = {}
	for row in rows:
		if row.get("offer_state", "") != "offered":
			continue
		var mission_id: String = row.get("id", "")
		var reward_text: String = row.get("reward_total", "")
		if (
			mission_id.is_empty()
			or ids.has(mission_id)
			or row.get("data_status", "") != "confirmed"
			or row.get("name_de", "").is_empty()
			or _database.is_field_placeholder(row, "name_de")
			or _database.is_field_placeholder(row, "cargo_item_id")
			or row.get("cargo_item_id", "") == CsvDatabase.NONE
			or _database.is_field_placeholder(row, "reward_total")
			or not reward_text.is_valid_int()
			or int(reward_text) <= 0
		):
			push_error("Ungültiges Phase-3-Missionsangebot: " + mission_id)
			return []
		if (
			_database.is_field_placeholder(row, "required_ability_id")
			or _database.is_field_placeholder(row, "failure_effect")
		):
			push_error("Eine aktive Mission hat eine ungeklärte Voraussetzung oder Fehlschlagfolge: " + mission_id)
			return []

		ids[mission_id] = true
		offers.append(row)
	return offers
