extends "res://tests/test_torneo.gd"

var casos: Dictionary = {}
var duraciones: Array[int] = []
var balance: Dictionary = {"moderada":0,"grave":0,"extremidad":0,"tecnica":0,"transferencias":0,"primero":0,"muertes":0,"ko_sangrado_lesion":0}
var legado: bool = "--base3d" in OS.get_cmdline_user_args()

class Medicion extends Prueba:
	var base: bool = false
	var primer_golpe: bool = false
	var primeros: Array[bool] = [true,true]

	func impactar(i: int,extra: float = 0,presion: bool = false,ajustes: Dictionary = {}) -> String:
		var t: Trauma = traumas[1-i]
		var hp: float = vida[1-i]
		var mensaje: String = super.impactar(i,extra,presion,ajustes)
		if base:
			traumas[1-i]=Trauma.new()
		elif primeros[1-i] and hp>vida[1-i]:
			primer_golpe = primer_golpe or t.puntos.values().max()>=85
			primeros[1-i]=false
		return mensaje

func registrar(d: Medicion,pasos: int) -> void:
	duraciones.append(pasos)
	var pico: float = 0
	var extremidad: float = 0
	for t: D.Trauma in d.traumas:
		pico=maxf(pico,t.puntos.values().max())
		for zona: String in M.Gladiador.EXTREMIDADES:
			extremidad=maxf(extremidad,t.puntos[zona])
	balance.moderada+=int(pico>=40)
	if "--picos" in OS.get_cmdline_user_args(): print("PICO ",pico," ",extremidad)
	balance.grave+=int(pico>=60)
	balance.extremidad+=int(extremidad>=85)
	balance.transferencias+=int(d.manos[0].izquierda or d.manos[1].izquierda)
	balance.primero+=int(d.primer_golpe)
	if d.causa_final=="incapacidad":
		balance.tecnica+=1
		assert(d.vida.min()>0)
	# Verificar el cierre de salud en la ficha del perdedor incluso con dado mínimo.
	var perdedor: int = 1-d.vencedor
	var ficha: D = d.ficha(perdedor)
	ficha.vida[0]=d.vida[perdedor]
	var copia: M.Gladiador = M.Gladiador.new()
	ficha.aplicar_salud(copia,0)
	balance.muertes+=int(copia.estado=="muerto")

func duelo_par(clave: String,base: M.Gladiador,mejora: M.Gladiador,rival: M.Gladiador,id: String = "") -> void:
	casos[clave] = [base,mejora,rival,id]

func maestro(g: M.Gladiador) -> M.Gladiador:
	g.dominio[g.weapon.arquetipo] = 20
	if g.izquierda: g.dominio[g.izquierda.arquetipo] = 20
	return g

func preparar() -> void:
	for i: int in [0,2,3,6]:
		duelo_par("dom"+str(i),crear(i),maestro(crear(i)),crear(i))
	for i: int in [0,2]:
		var dual: M.Gladiador = crear(i)
		dual.dominio.ambidestreza = 20
		for j: int in [3,6]:
			duelo_par("dual%d-%d"%[i,j],crear(i),dual,crear(j))
	for mod: String in ["Reforzar","Afilar","Equilibrar","Empuñadura mejorada","Aligerar"]:
		var i: int = 3 if mod=="Aligerar" else 0
		var base: M.Gladiador = crear(i)
		var pieza: int = 3 if mod in ["Reforzar","Aligerar"] else 0
		var nueva: M.Gladiador = crear(i,0,{pieza:mod})
		if i==3:
			base.fuerza = (base.peso_total()+nueva.peso_total())/1.6
			nueva.fuerza = base.fuerza
			assert(base.grado_carga()==3 and nueva.grado_carga()==2)
		print(mod," ",base.peso_total()," ",nueva.peso_total()," ",base.fuerza)
		duelo_par(mod,base,nueva,crear(2))
	for id: int in range(101,106):
		var g: M.Gladiador = maestro(crear(2 if id<103 else 0,id,{3:"Reforzar"}))
		if g.izquierda: g.dominio.ambidestreza = 20
		assert(E.id_de(g.weapon.nombre)==str(id))
		for j: int in [3,2]:
			duelo_par("%d-%d"%[id,j],g,g,crear(j),str(id))

func probar() -> void:
	create_timer(3000).timeout.connect(quit.bind(1))
	preparar()
	assert(casos.size()==23)
	var n: int = 32 if "--serie" in OS.get_cmdline_user_args() else 4
	var resultados: Dictionary = {}
	for clave: String in casos: resultados[clave] = [0,0,0,0,0,[],[],0,0]
	for ronda: int in n:
		var lado: int = ronda%2
		var arenas: Dictionary = {}
		var indice: int = 0
		for clave: String in casos:
			var par: Array = casos[clave]
			for v: int in 2:
				seed(390000+ronda*100+indice)
				var d: Medicion = Medicion.new(par[v if lado==0 else 2],0,0,0)
				d.enfrentar(par[2 if lado==0 else v])
				if legado:
					d.base=true
					for i: int in 2:
						var ficha: D = d.ficha(i)
						for def: float in ficha.defensa_local.values():
							d.actores[i][3]+=def*0.25
						ficha.defensa_local.clear()
				d.anatomia.azar.seed = 390000+ronda*100+indice
				d.turno = (ronda>>1)%2
				var m: Motor = Motor.new()
				root.add_child(m)
				m.iniciar(d,Rect2(60+indice*1700,200+v*1000,1160,400))
				m.periodico.connect(observar_pulso.bind(d))
				# El control conserva las estadísticas y simula el efecto ya gastado.
				if v==0 and par[3]!="": m.activadas[lado][par[3]] = true
				arenas[m] = [clave,v,randi()]
			indice+=1
		var control: Dictionary = {}
		for paso: int in 7200:
			await physics_frame
			for m: Motor in arenas.keys():
				var dato: Array = arenas[m]
				seed(dato[2]+paso)
				m.avanzar(1.0/60)
				var d: Prueba = m.duelo
				if not d.terminado(): continue
				registrar(d,paso+1)
				var r: Array = resultados[dato[0]]
				var v: int = dato[1]
				var gana: int = int(d.vencedor==lado)
				r[v]+=gana
				r[5+v].append(paso+1)
				r[7+v]+=m.luchadores[lado].stamina.valor
				if v==1 and not m.activadas[lado].is_empty(): r[4]+=1
				if control.has(dato[0]):
					var dif: int = (gana-int(control[dato[0]]))*(2*v-1)
					if dif!=0: r[2 if dif>0 else 3]+=1
				else: control[dato[0]]=gana
				arenas.erase(m)
				m.free()
			if arenas.is_empty(): break
		assert(arenas.is_empty() and control.size()==casos.size())
		print("Ronda ",ronda+1)
	for clave: String in resultados:
		var r: Array = resultados[clave]
		assert(r[5].size()==n and r[6].size()==n and r[1]-r[0]==r[2]-r[3])
		if n==32 and casos[clave][3]!="":
			var otra: String = casos[clave][3]+("-2" if clave.ends_with("-3") else "-3")
			assert(r[4]+resultados[otra][4]>0,clave)
		for i: int in 2:
			r[5+i]=mediana(r[5+i])
			r[7+i]=snappedf(r[7+i]/n,0.1)
		# Victorias A/B, remontadas, retrocesos, activaciones B, medianas A/B y stamina media final A/B.
		print(clave," ",r)
	print("Balance ",balance," mediana ",mediana(duraciones))
	assert(balance.primero==0 and balance.muertes==0)
	print("OK cierre ",casos.size()*2*n)
	quit()

func observar_pulso(_i: int,_tipo: String,_cantidad: float,fuente: String,d: D) -> void:
	if d.terminado() and fuente=="Lesión grave": balance.ko_sangrado_lesion+=1
