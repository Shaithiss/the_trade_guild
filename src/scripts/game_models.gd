extends RefCounted

enum CompanionRole { DRIVER, MAGE, GUARD }
enum MissionDeadlineType { EXACT_DAY, LATEST_DAY }
enum MissionStatus { OFFERED, ACCEPTED, TRAVELLING, COMPLETED, FAILED }
enum RegionType { OVERWORLD, GEWIRR }
enum EnemyPosition { FRONT, REAR }


class VehicleDefinition:
	extends Resource

	@export var id: String = ""
	@export var display_name: String = ""
	@export var max_guards: int = 0
	@export var horse_capacity: int = 0
	@export var trait_ids: Array[String] = []
	@export var elemental_resistances: Dictionary = {}
	@export var base_speed: float = 0.0
	@export var difficult_terrain_speed: float = 0.0
	@export var max_hit_points: int = 0


class VehicleState:
	extends RefCounted

	var definition_id: String = ""
	var current_hit_points: int = 0
	var equipment: Array[String] = []
	var horse_ids: Array[String] = []
	var companion_ids: Array[String] = []
	var cargo_status: Dictionary = {}


class HorseDefinition:
	extends Resource

	@export var id: String = ""
	@export var display_name: String = ""
	@export var traits: Array[String] = []
	@export var trait_ids: Array[String] = []


class HorseState:
	extends RefCounted

	var definition_id: String = ""
	var is_injured: bool = false
	var is_alive: bool = true


class CompanionDefinition:
	extends Resource

	@export var id: String = ""
	@export var display_name: String = ""
	@export var role: int = -1
	@export var base_stats: Dictionary = {}
	@export var abilities: Array[String] = []
	@export var personality_traits: Array[String] = []
	@export var likes: Array[String] = []
	@export var dislikes: Array[String] = []
	@export var professional_traits: Array[String] = []
	@export var trait_ids: Array[String] = []


class CompanionState:
	extends RefCounted

	var definition_id: String = ""
	var current_hit_points: int = 0
	var panic: int = 0
	var experience: int = 0
	var level: int = 0
	var injuries: Array[String] = []
	var inventory: Dictionary = {}
	var personal_goals: Array[String] = []
	var satisfaction_state: String = ""


class MissionDefinition:
	extends Resource

	@export var id: String = ""
	@export var issuer: String = ""
	@export var cargo_id: String = ""
	@export var cargo_amount: int = 0
	@export var difficulty: int = 0
	@export var start_region_id: String = ""
	@export var destination_region_id: String = ""
	@export var deadline_type: int = -1
	@export var deadline_day: int = 0
	@export var total_reward: int = 0
	@export var deposit_rate: float = 0.0


class MissionState:
	extends RefCounted

	var definition_id: String = ""
	var status: int = -1
	var elapsed_days: int = 0
	var delivered_cargo: int = 0
	var lost_cargo: int = 0
	var deposit_paid: int = 0
	var payout_pending: int = 0


class RegionDefinition:
	extends Resource

	@export var id: String = ""
	@export var display_name: String = ""
	@export var region_type: int = -1
	@export var traversal_days: int = 0
	@export var danger_level: int = 0
	@export var enemy_ids: Array[String] = []
	@export var magical_requirements: Array[String] = []
	@export var special_properties: Array[String] = []
	@export var advantages: Array[String] = []
	@export var resources: Array[String] = []
	@export var allowed_connections: Array[String] = []


class EnemyDefinition:
	extends Resource

	@export var id: String = ""
	@export var display_name: String = ""
	@export var max_hit_points: int = 0
	@export var abilities: Array[String] = []


class EnemyState:
	extends RefCounted

	var definition_id: String = ""
	var current_hit_points: int = 0
	var position: int = -1
	var available_abilities: Array[String] = []
