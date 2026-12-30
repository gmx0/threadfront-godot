extends SceneTree
var s: Node2D
var failures: int=0
func _initialize() -> void:
	call_deferred("run")
func check(v: bool, msg: String) -> void:
	if not v:
		push_error(msg); failures+=1
func click(p: Vector2, down: bool) -> void:
	var e=InputEventMouseButton.new()
	e.button_index=MOUSE_BUTTON_LEFT; e.position=p; e.global_position=p; e.pressed=down
	root.push_input(e)
func drag(g: int) -> void:
	click(s.HOME,true); click(s.GATES[g],false)
func key(k: Key) -> void:
	var e=InputEventKey.new(); e.keycode=k; e.pressed=true; root.push_input(e)
	e=InputEventKey.new(); e.keycode=k; e.pressed=false; root.push_input(e)
func ticks(n: int) -> void:
	for i in range(n): s._process(0.05)
func to_wave(w: int) -> void:
	for i in range(600):
		if s.wave>=w: return
		ticks(1)
	check(false,"Wave timeout")
func run() -> void:
	root.size=Vector2i(1100,720)
	s=load("res://main.tscn").instantiate()
	root.add_child(s); s.set_process(false)
	await process_frame
	check(s.wave==0 and s.paused,"Initial empty paused depot")
	drag(0); check(s.route==0 and s.route_orders==1 and s.served==0,"Empty depot accepts standing line")
	key(KEY_SPACE); to_wave(1)
	check(s.p_lane==0 and s.served==1 and s.e_lane==-1 and s.rival_orders==0,"Wave1 inheritance and rival unassigned")
	ticks(20); check(s.e_lane==1 and s.rival_orders==1,"Rival manual order")
	to_wave(2); check(s.p_lane==0 and s.served==2 and s.route_orders==1 and s.e_lane==-1 and s.rival_orders==1,"Wave2 inherits / rival did not inherit")
	drag(1); check(s.route==1 and s.p_lane==0 and s.route_orders==2,"Redraw leaves accepted movement")
	to_wave(3); check(s.p_lane==1 and s.served==3,"Next wave inherits redrawn line")
	key(KEY_C); check(s.route==-1 and s.p_lane==1,"Cancel leaves transit")
	to_wave(4); check(s.p_lane==-1 and s.served==3,"Cancelled next wave idle")
	drag(1); check(s.p_lane==1 and s.served==4,"Idle wave gets standing line")
	key(KEY_SPACE); var held: float=s.age; ticks(50); check(s.age==held,"Tactical pause")
	key(KEY_SPACE); ticks(120); check(s.finished=="VICTORY" and s.p_score==8,"Win via changing priority")
	key(KEY_R); check(s.paused and s.route==-1 and s.wave==0 and s.p_lane==-1 and s.e_lane==-1 and s.served==0 and s.rival_orders==0 and s.p_score==0,"Restart clears all")
	key(KEY_SPACE); ticks(1500); check(s.finished=="DEFEAT" and s.p_score==0 and s.e_score>=8,"Idle loss")
	key(KEY_R); drag(1); key(KEY_SPACE); to_wave(1); ticks(90)
	check(s.p_score==0 and s.e_score==0 and "CONTESTED" in s.report,"Same relay clashes")
	key(KEY_R); check(s.finished.is_empty() and s.report.begins_with("Draw"),"Restart after clash")
	if failures==0: print("THREADFRONT_VIEWPORT_PASS")
	quit(0 if failures==0 else 1)
