class_name powerupres extends Resource

var count := 0
var isused: bool = false
enum PowerUpType {PASSIVE, ACTION, SPAWN}

#region Basic Info
@export_category("Powerup Info")
@export var powerup_name: String
@export var powerup_type: PowerUpType
@export var description: String
@export var card_preview : Texture2D
@export var image: Texture2D
@export var target: String = ""
@export var impact: float = 0.0
@export var uses: int = 0
@export var active_ability: String
@export var duration: int = 0
@export_enum("Seconds", "Rounds") var duration_type
@export var funny: String
@export var hint: String
var uses_left: int = 0
var uses_from_round: int = 0


#endregion
