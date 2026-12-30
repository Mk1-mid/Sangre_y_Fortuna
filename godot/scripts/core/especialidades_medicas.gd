extends RefCounted

const NOMBRES: Array[String]=["Traumatólogo","Cirujano","Especialista en conmociones","Herbolario","Rehabilitador","Médico de campaña"]
const VALORES: Array=[[4,7,10,2],[15,25,35,5],[5,8,12,2],[5,8,12,2],[10,15,20,5],[10,15,20,5]]
const EXTRAS: Dictionary={2:[10,15,20,5],3:[15,25,35,5],4:[3,5,7,1]}

static func migrar(c: Dictionary) -> void:
	if not c.is_empty() and not c.has("rama_medica"):
		c.rama_medica=String(c.nombre).hash()%NOMBRES.size()

static func valor(c: Dictionary, rama: int, extra: bool=false) -> int:
	if c.get("rama_medica",-1)!=rama: return 0
	var fila: Array=EXTRAS[rama] if extra else VALORES[rama]
	return int(fila[int(c.nivel)])+(int(fila[3]) if c.afinidad>=70 else 0)

static func descripcion(c: Dictionary) -> String:
	var id: int=c.rama_medica
	var n: int=valor(c,id)
	var m: int=valor(c,id,true) if EXTRAS.has(id) else 0
	var efecto: String=""
	match id:
		0: efecto="+%d recuperación diaria en brazos y piernas"%n
		1: efecto="+%d%% recuperación en zonas de baja"%n
		2: efecto="+%d recuperación diaria en cabeza · −%d%% duración de conmociones"%[n,m]
		3: efecto="+%d%% HP al ingresar · −%d%% duración del primer sangrado o veneno"%[n,m]
		4: efecto="−%d fatiga al alta · +%d recuperación diaria leve o moderada"%[n,m]
		5: efecto="+%d%% HP en cura de campaña"%n
	return NOMBRES[id]+" · "+efecto
