extends RefCounted

## SEGA 創造球會 2002 — 全介面連結動畫與畫面切換特效工具庫
## 確保每一條按鈕/選單連結都有流暢懸停/按壓彈跳動畫，以及各畫面進場與過場特效。


static func bind_link(
	ctrl: Control,
	hover_scale: float = 1.04,
	press_scale: float = 0.96,
	hover_shift: Vector2 = Vector2.ZERO
) -> void:
	if ctrl == null or ctrl.has_meta("_sega_anim_bound"):
		return
	ctrl.set_meta("_sega_anim_bound", true)
	ctrl.set_meta("_sega_base_mod", ctrl.modulate)

	var sync_pivot: Callable = func() -> void:
		if is_instance_valid(ctrl):
			ctrl.pivot_offset = ctrl.size * 0.5
	ctrl.resized.connect(sync_pivot)
	ctrl.call_deferred("set_pivot_offset", ctrl.size * 0.5)

	var anim_to: Callable = func(sc: float, shift: Vector2, bright: Color, dur: float) -> void:
		if not is_instance_valid(ctrl) or not ctrl.is_inside_tree():
			return
		ctrl.pivot_offset = ctrl.size * 0.5
		if ctrl.has_meta("_sega_tw"):
			var old_tw: Variant = ctrl.get_meta("_sega_tw")
			if old_tw is Tween and (old_tw as Tween).is_valid():
				(old_tw as Tween).kill()
		var tw: Tween = ctrl.create_tween()
		tw.set_parallel(true)
		tw.set_trans(Tween.TRANS_BACK)
		tw.set_ease(Tween.EASE_OUT)
		tw.tween_property(ctrl, "scale", Vector2(sc, sc), dur)
		tw.tween_property(ctrl, "modulate", bright, dur)
		if hover_shift != Vector2.ZERO:
			var base_pos: Vector2 = ctrl.position
			if ctrl.has_meta("_sega_anchor_pos"):
				base_pos = ctrl.get_meta("_sega_anchor_pos") as Vector2
			else:
				ctrl.set_meta("_sega_anchor_pos", base_pos)
			tw.tween_property(ctrl, "position", base_pos + shift, dur)
		ctrl.set_meta("_sega_tw", tw)

	ctrl.mouse_entered.connect(func() -> void:
		anim_to.call(hover_scale, hover_shift, Color(1.12, 1.12, 1.06, 1.0), 0.14)
	)
	ctrl.mouse_exited.connect(func() -> void:
		anim_to.call(1.0, Vector2.ZERO, Color.WHITE, 0.16)
	)
	if ctrl is BaseButton:
		var bb: BaseButton = ctrl as BaseButton
		bb.button_down.connect(func() -> void:
			anim_to.call(press_scale, hover_shift * 0.4, Color(1.20, 1.16, 0.96, 1.0), 0.08)
		)
		bb.button_up.connect(func() -> void:
			anim_to.call(1.0, Vector2.ZERO, Color.WHITE, 0.16)
		)


static func cascade_children(container: Node, slide_offset: Vector2 = Vector2(-28.0, 0.0), stagger: float = 0.04, dur: float = 0.24) -> void:
	if container == null or not container.is_inside_tree():
		return
	var idx: int = 0
	for ch: Node in container.get_children():
		if ch is Control:
			var c: Control = ch as Control
			if not c.visible:
				continue
			c.modulate = Color(1.0, 1.0, 1.0, 0.0)
			c.scale = Vector2(0.95, 0.95)
			c.pivot_offset = c.size * 0.5
			var tw: Tween = c.create_tween()
			if idx > 0:
				tw.tween_interval(float(idx) * stagger)
			tw.set_parallel(true)
			tw.set_trans(Tween.TRANS_CUBIC)
			tw.set_ease(Tween.EASE_OUT)
			tw.tween_property(c, "modulate:a", 1.0, dur)
			tw.tween_property(c, "scale", Vector2.ONE, dur)
			if slide_offset.length_squared() > 0.1:
				var end_pos: Vector2 = c.position
				c.position = end_pos + slide_offset
				tw.tween_property(c, "position", end_pos, dur)
			idx += 1


static func fade_slide_control(ctrl: Control, from_alpha: float = 0.0, from_scale: float = 0.96, dur: float = 0.22) -> void:
	if ctrl == null or not ctrl.is_inside_tree():
		return
	ctrl.pivot_offset = ctrl.size * 0.5
	ctrl.modulate = Color(1.0, 1.0, 1.0, from_alpha)
	ctrl.scale = Vector2(from_scale, from_scale)
	var tw: Tween = ctrl.create_tween()
	tw.set_parallel(true)
	tw.set_trans(Tween.TRANS_BACK)
	tw.set_ease(Tween.EASE_OUT)
	tw.tween_property(ctrl, "modulate:a", 1.0, dur)
	tw.tween_property(ctrl, "scale", Vector2.ONE, dur)


static func punch_banner(ctrl: Control, start_scale: float = 1.45, dur: float = 0.28) -> void:
	if ctrl == null or not ctrl.is_inside_tree():
		return
	ctrl.visible = true
	ctrl.pivot_offset = ctrl.size * 0.5
	ctrl.modulate = Color(1.2, 1.2, 1.0, 0.0)
	ctrl.scale = Vector2(start_scale, start_scale)
	var tw: Tween = ctrl.create_tween()
	tw.set_parallel(true)
	tw.set_trans(Tween.TRANS_BACK)
	tw.set_ease(Tween.EASE_OUT)
	tw.tween_property(ctrl, "modulate", Color.WHITE, dur * 0.7)
	tw.tween_property(ctrl, "scale", Vector2.ONE, dur)


static func flash_curtain(curtain: ColorRect, tint: Color = Color(0.05, 0.16, 0.42, 0.72), dur: float = 0.28) -> void:
	if curtain == null or not curtain.is_inside_tree():
		return
	curtain.visible = true
	curtain.color = tint
	curtain.modulate = Color(1.0, 1.0, 1.0, 0.95)
	var tw: Tween = curtain.create_tween()
	tw.set_trans(Tween.TRANS_QUAD)
	tw.set_ease(Tween.EASE_OUT)
	tw.tween_property(curtain, "modulate:a", 0.0, dur)
	tw.finished.connect(func() -> void:
		if is_instance_valid(curtain):
			curtain.visible = false
	)
