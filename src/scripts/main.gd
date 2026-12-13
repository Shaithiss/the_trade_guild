extends Control

@onready var content_label: Label = $Content/ContentLabel
@onready var campaign_status_label: Label = $VBoxContainer/CampaignStatusLabel

var _campaign_state: CampaignState


func _ready() -> void:
	_campaign_state = CampaignState.create_prototype()
	_refresh_campaign_status()
	content_label.text = "Willkommen bei The Trade Guild"


func show_view(view_name: String) -> void:
	content_label.text = view_name


func _refresh_campaign_status() -> void:
	campaign_status_label.text = "Startwerte: Prototyp-Platzhalter\nGeld: %d\nVorräte: %d\nErsatzteile: %d\nWeltzeit: Tag %d" % [
		_campaign_state.money,
		_campaign_state.supplies,
		_campaign_state.spare_parts,
		_campaign_state.world_day
	]


func _on_trade_district_button_pressed() -> void:
	show_view("Handelsdistrikt")


func _on_mercenary_district_button_pressed() -> void:
	show_view("Söldnerdistrikt")


func _on_wagon_builder_button_pressed() -> void:
	show_view("Wagenbauer")
