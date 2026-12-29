extends RefCounted

## SEGA 創造球會 2002 — v4.1 iPhone 觸控安全版全介面連結動畫庫
## 嚴禁改動 Container 子節點的 position（避免 iPhone 觸控移位／按鈕重疊無法點擊），
## 全部改用流暢 scale 彈跳與高光 modulate 動畫，確保 100% 觸控精準＋動畫順滑！


static func _spawn_touch_ripple(ctrl: Control) -> void:
	if not is_instance_valid(ctrl) or not ctrl.is_inside_tree():
		return
	var ring: Panel = Panel.new()
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ring.z_index = 20
	ring.set_anchors_preset(Control.PRESET_FULL_RECT)
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = Color(1.0, 0.94, 0.62, 0.26)
	sb.border_color = Color(1.0, 0.88, 0.32, 0.95)
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(6)
	ring.add_theme_stylebox_override("panel", sb)
	ctrl.add_child(ring)
	ring.pivot_offset = ctrl.size * 0.5
	ring.scale = Vector2(0.96, 0.96)
	var tw: Tween = ring.create_tween()
	tw.set_parallel(true)
	tw.set_trans(Tween.TRANS_CUBIC)
	tw.set_ease(Tween.EASE_OUT)
	tw.tween_property(ring, "scale", Vector2(1.18, 1.24), 0.24)
	tw.tween_property(ring, "modulate:a", 0.0, 0.24)
	tw.finished.connect(func() -> void:
		if is_instance_valid(ring):
			ring.queue_free()
	)


static func bind_link(
	ctrl: Control,
	hover_scale: float = 1.04,
	press_scale: float = 0.89,
	_hover_shift: Vector2 = Vector2.ZERO
) -> void:
	if ctrl == null or ctrl.has_meta("_sega_anim_bound"):
		return
	ctrl.set_meta("_sega_anim_bound", true)

	var sync_pivot: Callable = func() -> void:
		if is_instance_valid(ctrl):
			ctrl.pivot_offset = ctrl.size * 0.5
	ctrl.resized.connect(sync_pivot)
	ctrl.call_deferred("set_pivot_offset", ctrl.size * 0.5)

	var anim_to: Callable = func(sc: Vector2, bright: Color, dur: float, trans: int = Tween.TRANS_BACK) -> void:
		if not is_instance_valid(ctrl) or not ctrl.is_inside_tree():
			return
		ctrl.pivot_offset = ctrl.size * 0.5
		if ctrl.has_meta("_sega_tw"):
			var old_tw: Variant = ctrl.get_meta("_sega_tw")
			if old_tw is Tween and (old_tw as Tween).is_valid():
				(old_tw as Tween).kill()
		var tw: Tween = ctrl.create_tween()
		tw.set_parallel(true)
		tw.set_trans(trans)
		tw.set_ease(Tween.EASE_OUT)
		tw.tween_property(ctrl, "scale", sc, dur)
		tw.tween_property(ctrl, "modulate", bright, dur)
		ctrl.set_meta("_sega_tw", tw)

	ctrl.mouse_entered.connect(func() -> void:
		anim_to.call(Vector2(hover_scale, hover_scale), Color(1.14, 1.12, 1.04, 1.0), 0.12)
	)
	ctrl.mouse_exited.connect(func() -> void:
		anim_to.call(Vector2.ONE, Color.WHITE, 0.14)
	)
	if ctrl is BaseButton:
		var bb: BaseButton = ctrl as BaseButton
		var p_sc: float = minf(press_scale, 0.90)
		bb.button_down.connect(func() -> void:
			anim_to.call(Vector2(p_sc, p_sc * 0.96), Color(1.52, 1.44, 1.10, 1.0), 0.06, Tween.TRANS_QUAD)
			_spawn_touch_ripple(ctrl)
		)
		bb.button_up.connect(func() -> void:
			if not is_instance_valid(ctrl) or not ctrl.is_inside_tree():
				return
			ctrl.pivot_offset = ctrl.size * 0.5
			if ctrl.has_meta("_sega_tw"):
				var old_tw: Variant = ctrl.get_meta("_sega_tw")
				if old_tw is Tween and (old_tw as Tween).is_valid():
					(old_tw as Tween).kill()
			var tw: Tween = ctrl.create_tween()
			tw.set_trans(Tween.TRANS_BACK)
			tw.set_ease(Tween.EASE_OUT)
			tw.tween_property(ctrl, "scale", Vector2(1.06, 1.05), 0.09)
			tw.parallel().tween_property(ctrl, "modulate", Color(1.22, 1.18, 1.02, 1.0), 0.09)
			tw.tween_property(ctrl, "scale", Vector2.ONE, 0.14)
			tw.parallel().tween_property(ctrl, "modulate", Color.WHITE, 0.14)
			ctrl.set_meta("_sega_tw", tw)
		)


static func cascade_children(container: Node, _slide_offset: Vector2 = Vector2.ZERO, stagger: float = 0.035, dur: float = 0.22) -> void:
	if container == null or not container.is_inside_tree():
		return
	var idx: int = 0
	for ch: Node in container.get_children():
		if ch is Control:
			var c: Control = ch as Control
			if not c.visible:
				continue
			c.modulate = Color(1.0, 1.0, 1.0, 0.0)
			c.scale = Vector2(0.92, 0.92)
			c.pivot_offset = c.size * 0.5
			var tw: Tween = c.create_tween()
			if idx > 0:
				tw.tween_interval(float(idx) * stagger)
			tw.set_parallel(true)
			tw.set_trans(Tween.TRANS_BACK)
			tw.set_ease(Tween.EASE_OUT)
			tw.tween_property(c, "modulate:a", 1.0, dur)
			tw.tween_property(c, "scale", Vector2.ONE, dur)
			idx += 1


static func fade_slide_control(ctrl: Control, from_alpha: float = 0.0, from_scale: float = 0.95, dur: float = 0.20) -> void:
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


static func punch_banner(ctrl: Control, start_scale: float = 1.40, dur: float = 0.26) -> void:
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


static func flash_curtain(curtain: ColorRect, tint: Color = Color(0.05, 0.16, 0.42, 0.65), dur: float = 0.24) -> void:
	if curtain == null or not curtain.is_inside_tree():
		return
	curtain.visible = true
	curtain.color = tint
	curtain.modulate = Color(1.0, 1.0, 1.0, 0.92)
	var tw: Tween = curtain.create_tween()
	tw.set_trans(Tween.TRANS_QUAD)
	tw.set_ease(Tween.EASE_OUT)
	tw.tween_property(curtain, "modulate:a", 0.0, dur)
	tw.finished.connect(func() -> void:
		if is_instance_valid(curtain):
			curtain.visible = false
	)
