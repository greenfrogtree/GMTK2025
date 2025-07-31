class_name powerupres extends Resource

var count := 0
var isused: bool = false


#region Basic Info
@export_category("Powerup Info")
@export var powerup_name: String
@export var description: String
@export var image: Texture2D
#endregion


#region idk
@export_category("Type of Powerup")
@export var isOneUse: bool
@export var isPassive: bool
@export var isStartofRound: bool
#endregion
