extends Node
@warning_ignore_start("unused_signal")

signal music_stopped
signal music_started
signal chairs_swapped

signal chair_count_changed
signal all_chairs_taken
signal get_eaten(target)
signal player_won
signal next_level
signal player_lost
signal chair_destroyed(chair)

signal fail
signal start

signal pop_sound
signal powerup_sound
signal powerup_choose_sound
signal powerup_selected(powerup)
signal bar_powerup_added()
signal powerup_pickup()

signal player_dash #hard coding the corner box ToT

signal instantiate_hint(powerup)

signal remove_detector
