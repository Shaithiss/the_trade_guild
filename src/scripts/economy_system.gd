class_name EconomySystem
extends RefCounted

var _items: Array[Dictionary] = []
var _database: CsvDatabase


func _init(database: CsvDatabase = null) -> void:
	_database = database
	if _database == null:
		_database = CsvDatabase.new()
		if not _database.load_all():
			return
	elif not _database.is_loaded():
		push_error("Die CSV-Datenbank muss vor dem Wirtschaftssystem geladen sein.")
		return
	_items = _load_items()


func get_purchasable_items() -> Array[Dictionary]:
	var items: Array[Dictionary] = []
	for item in _items:
		var price_text: String = item.get("value", "")
		if (
			price_text.is_valid_int()
			and item.get("name_de", "") != ""
			and item.get("name_de", "") != CsvDatabase.PLACEHOLDER
		):
			items.append(item.duplicate(true))
	return items


func get_item_name(item_id: String) -> String:
	var item := _database.get_by_id("items", item_id)
	if item.is_empty():
		return item_id
	return _database.get_display_name(item)


func purchase(item_id: String, quantity: int, campaign_state: CampaignState) -> Dictionary:
	if quantity <= 0:
		return {"ok": false, "error": "Die Kaufmenge muss mindestens 1 betragen."}

	var item := _database.get_by_id("items", item_id)
	if item.is_empty():
		return {"ok": false, "error": "Dieser Gegenstand ist nicht im Katalog."}

	var price_text: String = item.get("value", "")
	if not price_text.is_valid_int():
		return {"ok": false, "error": "Dieser Gegenstand hat keinen gültigen Kaufpreis."}

	var unit_price := int(price_text)
	if unit_price < 0:
		return {"ok": false, "error": "Der Kaufpreis darf nicht negativ sein."}
	var total_price := unit_price * quantity
	if campaign_state.money < total_price:
		return {"ok": false, "error": "Das Gildengeld reicht für diesen Kauf nicht aus."}
	if not campaign_state.record_money_change(
		"purchase", "Kauf: " + str(item["name_de"]), -total_price
	):
		return {"ok": false, "error": "Der Kauf konnte nicht gebucht werden."}

	match item_id:
		"item_food":
			campaign_state.supplies += quantity
		"item_spare_parts":
			campaign_state.spare_parts += quantity
		_:
			campaign_state.inventory[item_id] = (
				int(campaign_state.inventory.get(item_id, 0)) + quantity
			)

	return {"ok": true, "error": "", "total_price": total_price}


func _load_items() -> Array[Dictionary]:
	var rows := _database.get_all("items")
	var items: Array[Dictionary] = []
	for row in rows:
		var price_text: String = row.get("value", "")
		if price_text == CsvDatabase.NONE:
			items.append(row)
			continue
		if not _database.is_field_placeholder(row, "value") and not price_text.is_empty() and (
			not price_text.is_valid_int() or int(price_text) < 0
		):
			push_error("Ungültiger Kaufpreis für Gegenstand: " + str(row.get("id", "")))
			return []
		items.append(row)
	return items
