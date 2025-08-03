extends RichTextLabel
var tween: Tween
func update(info):
	if tween:
		tween.kill()
	tween = create_tween()
	self.text = info
	tween.tween_property(self, "global_position", Vector2(10, 200), 1.5).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	await get_tree().create_timer(5.0).timeout
	tween.kill()
	tween = create_tween()
	tween.tween_property(self, "global_position", Vector2(180, 10), 1.5)
	await tween.finished
	tween.kill()
	text = ""
