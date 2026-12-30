extends RefCounted

const E = preload("res://scripts/core/enfermeria.gd")
const M = E.M
var hospital: E
var equipo: M.Equipo
var datos: Dictionary
var registro: Dictionary
var patron: String

func _init(h: E,nobles: Array) -> void:
	hospital=h
	equipo=h.equipo
	datos=h.datos
	if not datos.has("auxilio"): datos.auxilio={}
	registro=datos.auxilio
	patron=registro.get("patron",nobles[0].nombre if not nobles.is_empty() else "")

func emergencia() -> bool:
	if equipo.dinero>=35: return false
	for g: M.Gladiador in equipo.gladiadores:
		if g.apto() and g.hp_actual>=g.hp*0.75: return false
	return true

func disponible(g: M.Gladiador) -> bool:
	if not hospital.admite(g) or not emergencia(): return false
	for otro: M.Gladiador in equipo.gladiadores:
		if otro.ocupacion=="medico" and otro.razon_ocupacion=="triaje": return false
	return true

func triaje(g: M.Gladiador) -> bool:
	if not disponible(g): return false
	g.ocupacion="medico"
	g.razon_ocupacion="triaje"
	g.salud.expediente.abrir(datos.get("dia",1),"triaje","",0,{},g.salud.puntos,g.salud.historial)
	g.dias_ocupado=1
	return true

func atender(g: M.Gladiador,autorizado: bool,notas: PackedStringArray) -> void:
	if autorizado and not g.combatio_hoy:
		g.salud.recuperar(false,"medico","triaje",g.hambriento,hospital.nivel())
		g.hp_actual=mini(g.hp,g.hp_actual+ceili(g.hp*0.15))
		g.estado="sano" if g.hp_actual>=g.hp*0.75 else "critico" if g.hp_actual<g.hp*0.25 else "herido"
	if autorizado and (g.hp_actual<g.hp*0.75 or g.salud.baja()):
		g.dias_ocupado=2 # El cierre común descuenta la jornada en curso.
	else:
		g.dias_ocupado=1
		notas.append(g.nombre+(" · Alta de triaje" if autorizado else " · Fin de emergencia, triaje suspendido"))

func deuda() -> int:
	return registro.get("saldo",0)

func pedir() -> bool:
	if deuda()>0 or patron.is_empty() or datos.get("evento_pendiente",-1)>=0: return false
	registro.patron=patron
	registro.saldo=120
	registro.vence=int(datos.get("dia",1))+10
	equipo.dinero+=100
	return true

func trabajo() -> bool:
	if not emergencia() or registro.get("turnos",0)>0 or datos.get("evento_pendiente",-1)>=0: return false
	registro.turnos=2
	equipo.modificar_honra(-3)
	return true

func cerrar(notas: PackedStringArray) -> void:
	if registro.get("turnos",0)>0:
		registro.turnos-=1
		if registro.turnos==0:
			equipo.ingresar(40)
			notas.append("Trabajo comunitario · +40 oro")
	if deuda()>0 and datos.dia>=registro.vence:
		var pago: int=clampi(equipo.dinero,0,deuda())
		equipo.dinero-=pago
		registro.saldo=deuda()-pago
		notas.append("%s · Cobro %d oro · Pendiente %d" % [patron,pago,deuda()])
