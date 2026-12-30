extends SceneTree

const D = preload("res://scripts/core/duelo.gd")
const M = preload("res://scripts/core/models.gd")
const E = preload("res://scripts/core/equipamiento.gd")
const Motor = preload("res://scripts/combat/combat_manager.gd")
const FICHAS: Array = [
	["Ferox","Murmillo",[13,13,34,16,76,87],["Verdugo","Represalia","Terremoto","Entrenamiento de Fuerza","Paso firme"]],
	["Velox","Retiarius",[44,46,33,15,78,90],["Paso fantasma","Estocada encadenada","Danza del tridente","Reflejos Felinos","Agilidad Natural"]],
	["Cassius","Thraex",[53,51,22,15,75,84],["Filo Envenenado","Corte profundo","Carnicería","Sombra Silenciosa"]],
	["Maximus","Murmillo",[67,100,35,26,80,92],["Muro de escudos","Fortaleza viviente","Castigo del guardián","Defensa Entrenada","Piel de hierro"]],
	["Titus","Secutor",[66,64,34,17,73,88],["Embestida","Marcado","Cacería implacable","Justicia Divina","Resistencia al desgaste"]],
	["Magnus","Hoplomachus",[60,0,22,16,72,88],["Barrido de lanza","Lanza de Marte","Empalamiento","Lectura del adversario","Punta precisa"]]
]

class Prueba extends D:
	var segundo: D
	var golpes: Array[int] = [0,0]
	var minimos: Array[int] = [0,0]

	func ficha(lado: int) -> Variant:
		return self if lado==0 else segundo

	func medir(lado: int,golpe: Dictionary) -> void:
		if golpe.dano>0: golpes[lado]+=1
		if golpe.get("minimo",false): minimos[lado]+=1

	func enfrentar(g: M.Gladiador) -> void:
		segundo = D.new(g,0,0,0)
		tipos[1] = g.tipo
		actores[1] = segundo.actores[0]
		vida[1] = segundo.vida[0]
		for i: int in 2:
			var f: D = ficha(i)
			var r: Vector3 = Fisico.resistencia(ficha(1-i).atuendo)
			factores[i] = Fisico.factor(Fisico.perfil(f.atuendo.weapon,tipos[i]),r)
			if f.atuendo.id_izquierda!="":
				f.factor_izquierda = Fisico.factor(Fisico.perfil(f.atuendo.id_izquierda,tipos[i]),r)

func crear(i: int,principal: int = 0, cambios: Dictionary = {}) -> M.Gladiador:
	var fila: Array = FICHAS[[0,1,2,3,4,5,0,2][i]]
	var ids: Array = fila[2].duplicate()
	if i==4 and "--control" in OS.get_cmdline_user_args():
		ids[0] = 10
		ids[1] = 13
	if i>=6:
		ids[0] = 68 if i==6 else 54
		ids[1] = 0
	var g: M.Gladiador = M.Gladiador.new({"tipo":fila[1],"nombre":fila[0],"nivel":10,"hp":140,"hp_actual":140,"attack":28,"defense":14,"fuerza":36,"agilidad":18,"aprendidas":fila[3].duplicate()})
	if principal:
		ids[0] = principal
		ids[1] = 13 if principal in [103,104] else 0
	var bolsa: Dictionary = {"inventario":{},"facilities":{"herrero_nivel":4}}
	for j: int in ids.size():
		if not ids[j]: continue
		var id: String = str(ids[j])
		bolsa.inventario[id] = 2 if j>=4 else 1
		if cambios.has(j):
			const Taller = preload("res://scripts/core/forja.gd")
			var fondos: M.Equipo = M.Equipo.new()
			fondos.dinero = 120
			fondos.materiales[Taller.material(id,cambios[j])] = 1
			assert(Taller.aplicar(fondos,bolsa,id,-1,cambios[j]))
		E.aplicar(bolsa,g,id,false,j==1 and id!="100")
		if j>=4: E.aplicar(bolsa,g,id,false,true)
		assert(bolsa.inventario[id]==0,id)
	assert(g.grado_carga()<4 and g.equipadas().size()==fila[3].size(),str(g.equipadas()))
	return g

func _initialize() -> void:
	probar.call_deferred()

func probar() -> void:
	create_timer(3000).timeout.connect(quit.bind(1))
	var rondas: int = 24 if "--serie" in OS.get_cmdline_user_args() else 1
	var control: bool = "--control" in OS.get_cmdline_user_args()
	var builds: Array[M.Gladiador] = []
	for i: int in 8: builds.append(crear(i))
	var resultados: Dictionary = {}
	var total: Array[int] = []
	var matriz: Array[int] = []
	var contra_muro: Array[int] = []
	for ronda: int in rondas:
		var arenas: Dictionary = {}
		for caso: int in 9:
			var cerca: bool = caso==8
			var i: int = 4 if cerca else caso
			for j: int in 6:
				if i<6 and i>=j or i==6 and j==0 or i==7 and j==2: continue
				var clave: String = "cerca" if cerca else "%d-%d"%[i,j]
				if control and i!=4 and j!=4: continue
				if not resultados.has(clave): resultados[clave] = [0,0,0,0,0,0,[],0]
				var lados: Array = [i,j] if ronda%2==0 else [j,i]
				seed(35000+ronda*100+i*10+j)
				var d: Prueba = Prueba.new(builds[lados[0]],0,0,0)
				d.enfrentar(builds[lados[1]])
				d.anatomia.azar.seed = 35000+ronda*100+i*10+j
				d.turno = (ronda/2)%2
				var m: Motor = Motor.new()
				root.add_child(m)
				m.iniciar(d,Rect2(60+arenas.size()*1700,200,1160,400))
				if cerca:
					m.luchadores[0].position.x += 265
					m.luchadores[1].position.x -= 265
				if ronda==0 and j==5 and not cerca:
					var f: Motor.F = m.luchadores[0]
					print(i," coste ",f.costo_ataque*f.stamina.gasto," AGI ",d.actores[0][4]," peso ",builds[i].peso_total()," DEF ",d.actores[0][3])
				arenas[m] = [clave,randi()]
		for paso: int in 7200:
			await physics_frame
			for m: Motor in arenas.keys():
				var datos: Array = arenas[m]
				seed(datos[1]+paso)
				m.avanzar(1.0/60)
				var d: Prueba = m.duelo
				if not d.terminado() and paso<7199: continue
				var r: Array = resultados[datos[0]]
				var a: int = ronda%2
				if d.terminado():
					r[0 if d.vencedor==a else 1]+=1
					r[6].append(paso+1)
					total.append(paso+1)
					if datos[0]!="cerca" and int(datos[0][0])<6:
						matriz.append(paso+1)
						if "3" in datos[0]: contra_muro.append(paso+1)
				else: r[7]+=1
				for k: int in 2:
					r[2+k*2]+=d.minimos[(a+k)%2]
					r[3+k*2]+=d.golpes[(a+k)%2]
				arenas.erase(m)
				m.free()
			if arenas.is_empty(): break
	for clave: String in resultados:
		var r: Array = resultados[clave]
		r[6] = mediana(r[6])
		print(clave," ",r)
	var cruces: int = 8 if control else 26
	assert(resultados.size()==cruces and total.size()==cruces*rondas)
	print("Matriz ",mediana(matriz)," muro ",mediana(contra_muro))
	print("OK torneo ",total.size()," mediana ",mediana(total))
	quit()

func mediana(t: Array) -> float:
	if t.is_empty(): return 0
	t.sort()
	return snappedf((t[(t.size()-1)/2]+t[t.size()/2])/120.0,0.01)
