extends SceneTree

const M = preload("res://scripts/core/models.gd")
const D = preload("res://scripts/core/duelo.gd")
const Motor = preload("res://scripts/combat/combat_manager.gd")
const H = preload("res://scripts/combat/habilidades.gd")
const IA = preload("res://scripts/combat/fighter_ai.gd")

func comprobar_ventanas() -> void:
	var red: IA = IA.new("Retiarius",{})
	assert(red.disputar_punta("tridente",186,194,195))
	assert(not red.disputar_punta("tridente",186,194,100))
	assert(not red.disputar_punta("tridente",186,126,160))
	var cazador: IA = IA.new("Secutor",{})
	cazador.perseguir(32)
	assert(is_equal_approx(cazador.preparacion(1,"espada_corta",0.8),0.78))
	cazador.avanzar(0.66)
	assert(cazador.preparacion(1,"espada_corta",0.8)==1)
	var flanco: IA = IA.new("Thraex",{})
	assert(flanco.preparacion(1,"daga",0.8)==0.85 and flanco.preparacion(1,"hacha",0.8)==1)
	var lanza: IA = IA.new("Hoplomachus",{})
	assert(lanza.preparacion(1,"lanza",0.49)==1.35)
	assert(lanza.preparacion(1,"lanza",0.5)==1.2)
	assert(lanza.preparacion(1,"lanza",0.85)==1)
	lanza.oportunidad()
	assert(lanza.preparacion(1,"lanza",0.6)==0.7)

func _initialize() -> void:
	probar.call_deferred()

func probar() -> void:
	create_timer(600).timeout.connect(quit.bind(1))
	comprobar_ventanas()
	var victorias: Array = []
	var tiempos: Array[int] = []
	var rondas: int = 10 if "--serie" in OS.get_cmdline_user_args() else 1
	var inicio: int = 4100 if "--control" in OS.get_cmdline_user_args() else 3100
	for i: int in 5: victorias.append([0,0,0,0,0])
	for ronda: int in rondas:
		seed(inicio+ronda)
		var arenas: Array[Motor] = []
		for i: int in 5:
			for j: int in 5:
				if i==j: continue
				var tipo: String = D.TIPOS[i][0]
				var d: D = D.new(M.Gladiador.new({"tipo":tipo}),0,0,j)
				# Misma ficha y repertorio inicial en ambos lados, sin azar de dificultad.
				d.actores = [[tipo,110,20,12,15,9.0,3.0],[d.tipos[1],110,20,12,15,9.0,3.0]]
				d.vida = [110.0,110.0]
				d.equipadas = H.CATALOGO[tipo]
				# Ambas clases usan la misma protección de referencia en cada lado.
				d.factores[1] = D.Fisico.factor(D.Fisico.perfil("",d.tipos[1]),Vector3(D.Fisico.RIVALES[tipo]))
				d.turno = ronda%2
				d.carga = 1
				var motor: Motor = Motor.new()
				root.add_child(motor)
				motor.iniciar(d,Rect2(60+arenas.size()*1600,200,1160,400))
				arenas.append(motor)
		for paso: int in 3600:
			await physics_frame
			for motor: Motor in arenas.duplicate():
				motor.avanzar(1.0/60)
				var d: D = motor.duelo
				if not d.terminado(): continue
				var gana: int = 0 if d.vida[0]>0 else 1
				assert(d.vencedor==gana and d.vida[gana]>0)
				var ids: Array[int] = []
				for tipo: String in d.tipos:
					for k: int in 5:
						if D.TIPOS[k][0]==tipo: ids.append(k)
				victorias[ids[gana]][ids[1-gana]] += 1
				tiempos.append(paso+1)
				arenas.erase(motor)
				motor.free()
			if arenas.is_empty(): break
		assert(arenas.is_empty(),"Duelo de más de 60 segundos")
	tiempos.sort()
	for i: int in 5:
		for j: int in range(i+1,5):
			assert(victorias[i][j]+victorias[j][i]==2*rondas)
	print("Victorias ",victorias," mediana ",tiempos[tiempos.size()/2]/60.0," máximo ",tiempos.max()/60.0)
	print("OK balance ",tiempos.size()," duelos físicos")
	quit()
