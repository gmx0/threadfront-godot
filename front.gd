extends Node2D
# Original abstract relay contest. Both sides produce identical couriers.
const HOME = Vector2(192, 350)
const AWAY = Vector2(908, 350)
const GATES = [Vector2(550, 230), Vector2(550, 350), Vector2(550, 470)]
const NAMES = ["NORTH", "CENTRE", "SOUTH"]
const BLUE = Color("#82e6d4")
const RED = Color("#f6ad8e")
const GOLD = Color("#f7d789")
const INK = Color("#c8dddc")
const MUTED = Color("#749196")
const GOAL = 8
const TRAVEL = 2.6
const WAVE_TIME = 5.0
var route: int = -1
var route_orders: int = 0
var served: int = 0
var rival_orders: int = 0
var wave: int = 0
var p_lane: int = -1
var e_lane: int = -1
var p_sent: float = 0.0
var e_sent: float = 0.0
var age: float = -2.0
var p_score: int = 0
var e_score: int = 0
var finished: String = ""
var paused: bool = true
var drawing: bool = false
var cursor: Vector2
var resolved: bool = false
var report: String = "Draw a route from the empty depot. Then press SPACE."
var logline: String = "No squads selected. No route."
func _ready() -> void:
	queue_redraw()
func reset() -> void:
	route=-1; route_orders=0; served=0; rival_orders=0; wave=0
	p_lane=-1; e_lane=-1; p_sent=0.0; e_sent=0.0
	age=-2.0; p_score=0; e_score=0; finished=""; paused=true
	drawing=false; resolved=false
	report="Draw a route from the empty depot. Then press SPACE."
	logline="No squads selected. No route."
	queue_redraw()
func priority() -> int:
	return int(floor(float(maxi(0,wave-1))/2.0))%3
func rival_target() -> int:
	return [1,2,0,2,0,1][maxi(0,wave-1)%6]
func dispatch() -> void:
	if wave>0 and not resolved and p_lane<0 and route>=0 and age<=4.4-TRAVEL:
		p_lane=route
		p_sent=age
		served+=1
func start_wave() -> void:
	wave+=1; age=0.0; p_lane=-1; e_lane=-1; resolved=false
	dispatch()
	logline="Wave %d produced by both depots." % wave
func settle() -> void:
	resolved=true
	var p_arrived: bool = p_lane>=0 and age-p_sent>=TRAVEL
	var e_arrived: bool = e_lane>=0 and age-e_sent>=TRAVEL
	if p_arrived and e_arrived and p_lane==e_lane:
		report="WAVE %d: CONTESTED. Both squads neutralized; no points." % wave
	else:
		var a: int = (2 if p_lane==priority() else 1) if p_arrived else 0
		var b: int = (2 if e_lane==priority() else 1) if e_arrived else 0
		p_score+=a; e_score+=b
		report="WAVE %d: THREAD +%d   /   MANUAL +%d" % [wave,a,b]
	if (p_score>=GOAL or e_score>=GOAL) and p_score!=e_score:
		finished="VICTORY" if p_score>e_score else "DEFEAT"
		paused=true
func _process(delta: float) -> void:
	if not paused and finished.is_empty():
		age+=delta
		if (wave==0 and age>=0.0) or (wave>0 and age>=WAVE_TIME):
			start_wave()
		if wave>0 and not resolved:
			if e_lane<0 and age>=0.6:
				e_lane=rival_target(); e_sent=age; rival_orders+=1
			if age>=4.4:
				settle()
	queue_redraw()
func gate_at(p: Vector2) -> int:
	for i in range(3):
		if p.distance_to(GATES[i]) <= 56.0: return i
	return -1
func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_R: reset()
		elif event.keycode==KEY_SPACE and finished.is_empty(): paused=not paused
		elif event.keycode==KEY_C and finished.is_empty():
			route=-1; drawing=false; logline="Line cancelled. Accepted transit is unchanged."
		return
	if event is InputEventMouseMotion:
		cursor=event.position
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		cursor=event.position
		if event.pressed:
			if Rect2(946,642,130,50).has_point(cursor): reset(); return
			if not finished.is_empty(): return
			if Rect2(785,642,150,50).has_point(cursor): paused=not paused; return
			if Rect2(626,642,150,50).has_point(cursor):
				route=-1; drawing=false; logline="Line cancelled. Accepted transit is unchanged."; return
			drawing=cursor.distance_to(HOME)<65.0
		elif drawing:
			drawing=false
			var g: int = gate_at(cursor)
			if g>=0:
				route=g; route_orders+=1
				logline="Persistent line: %s. Accepted transit is unchanged." % NAMES[g]
				dispatch()
func label(p: Vector2, s: String, n: int=20, c: Color=INK) -> void:
	draw_string(ThemeDB.fallback_font,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,n,c)
func box(r: Rect2,c: Color) -> void:
	draw_rect(r,c)
	draw_rect(r,Color("#35525a"),false,1)
func route_line(a: Vector2,b: Vector2,c: Color,w: float=3.0) -> void:
	var mid: Vector2 = Vector2((a.x+b.x)*0.5,b.y)
	draw_polyline(PackedVector2Array([a,mid,b]),c,w,true)
func unit_pos(origin: Vector2, gate: Vector2, progress: float) -> Vector2:
	var mid: Vector2 = Vector2((origin.x+gate.x)*0.5,gate.y)
	return origin.lerp(mid,progress*2.0) if progress<0.5 else mid.lerp(gate,(progress-0.5)*2.0)
func squad(origin: Vector2,lane: int,sent: float,c: Color,side: String) -> void:
	var p: Vector2 = origin
	if lane>=0:
		p=unit_pos(origin,GATES[lane],clampf((age-sent)/TRAVEL,0.0,1.0))
		p.x += -23 if side=="T" else 23
		draw_circle(p,18,c)
	else:
		draw_circle(p,16,c,false,3.0)
	draw_circle(p,9,Color("#17272b"))
	label(p+Vector2(-4,5),side,13,c)
func _draw() -> void:
	draw_rect(Rect2(0,0,1100,720),Color("#101c23"))
	label(Vector2(30,40),"THREADFRONT",32,BLUE)
	label(Vector2(32,66),"PERSISTENT ORDERS / MANUAL RIVAL",14,MUTED)
	label(Vector2(380,40),"THREAD  %d" % p_score,27,BLUE)
	label(Vector2(595,40),"MANUAL  %d" % e_score,27,RED)
	label(Vector2(890,40),"FIRST TO %d" % GOAL,18,GOLD)
	box(Rect2(24,84,1052,482),Color("#172b30"))
	for x in range(44,1070,34): draw_line(Vector2(x,86),Vector2(x,564),Color("#20373b"),1)
	for y in range(96,566,34): draw_line(Vector2(25,y),Vector2(1075,y),Color("#20373b"),1)
	label(Vector2(38,114),"THREAD DEPOT",16,BLUE)
	label(Vector2(874,114),"MANUAL DEPOT",16,RED)
	label(Vector2(410,114),"RELAY NETWORK",16,MUTED)
	for i in range(3):
		var g: Vector2=GATES[i]
		route_line(HOME,g,Color("#3c5255"),3)
		route_line(AWAY,g,Color("#3c5255"),3)
		var active: bool = i==priority()
		draw_circle(g,48,Color("#314343"))
		draw_circle(g,48,GOLD if active else MUTED,false,3.0)
		label(g+Vector2(-30,-6),NAMES[i],15,GOLD if active else INK)
		label(g+Vector2(-21,18),"2 PTS" if active else "1 PT",14,GOLD if active else MUTED)
	# Active line remains visible independently of all moving units.
	draw_circle(HOME,57,Color("#284c4d")); draw_circle(HOME,57,BLUE,false,3)
	draw_circle(AWAY,57,Color("#4c3635")); draw_circle(AWAY,57,RED,false,3)
	label(HOME+Vector2(-43,78),"DRAG FROM",13,BLUE)
	label(AWAY+Vector2(-34,78),"AUTO AI",13,RED)
	if route>=0: route_line(HOME,GATES[route],BLUE,6)
	if drawing: route_line(HOME,cursor,GOLD,4)
	if wave>0 and not resolved:
		if p_lane>=0: route_line(HOME,GATES[p_lane],Color("#478e80"),2)
		if e_lane>=0: route_line(AWAY,GATES[e_lane],RED,4)
		squad(HOME,p_lane,p_sent,BLUE,"T")
		squad(AWAY,e_lane,e_sent,RED,"M")
	label(Vector2(37,149),"LINE ORDERS  %d" % route_orders,18,BLUE)
	label(Vector2(37,174),"WAVES SERVED  %d" % served,18,BLUE)
	label(Vector2(835,149),"UNIT ORDERS  %d" % rival_orders,18,RED)
	label(Vector2(835,174),"WAVES SERVED  %d" % rival_orders,18,RED)
	label(Vector2(38,530),"ROUTE: %s" % ("NONE" if route<0 else NAMES[route]),20,BLUE)
	label(Vector2(835,530),"ASSIGNED: %s" % ("NONE" if e_lane<0 or resolved else NAMES[e_lane]),17,RED)
	label(Vector2(400,530),"WAVE %d / %.1fs" % [wave,maxf(0.0,WAVE_TIME-age) if wave>0 else -age],18,INK)
	label(Vector2(32,591),report,20,GOLD)
	label(Vector2(32,616),logline,15,MUTED)
	label(Vector2(32,666),"Drag depot > relay. Gold relay = 2 points. Same relay = clash.",16,INK)
	label(Vector2(32,687),"SPACE pause / play   C cancel line   R restart",16,MUTED)
	for b in [[Rect2(626,642,150,50),"CANCEL [C]"],[Rect2(785,642,150,50),"PLAY [SPACE]" if paused else "PAUSE [SPACE]"],[Rect2(946,642,130,50),"RESTART [R]"]]:
		box(b[0],Color("#294349")); label(b[0].position+Vector2(10,31),b[1],15,INK)
	if paused and finished.is_empty():
		label(Vector2(440,555),"TACTICAL PAUSE",16,GOLD)
	if not finished.is_empty():
		box(Rect2(340,267,420,163),Color("#14252b"))
		label(Vector2(435,319),finished,38,BLUE if finished=="VICTORY" else RED)
		label(Vector2(411,362),"THREAD %d   /   MANUAL %d" % [p_score,e_score],23,INK)
		label(Vector2(436,397),"R or RESTART to try again",17,GOLD)
