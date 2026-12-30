extends RefCounted

# Frecuencia, duración, ruido de ataque y caída de tono.
const PERFIL: Dictionary = {
	"esquiva":[310,0.21,0.94,0.7], "madera":[185,0.24,0.65,0.4], "corte":[790,0.19,0.87,0.6],
	"punta":[365,0.14,0.48,0.75], "mazazo":[107,0.32,0.34,0.8],
	"critico":[1550,0.4,0.19,0.1], "ruptura":[265,0.36,0.78,0.72],
	"lesion":[85,0.48,0.26,0.6], "caida":[493,0.45,0.37,0.09],
	"cambio":[530,0.3,0.55,-0.9], "remate":[78,0.85,0.16,0.38],
	"clic":[390,0.065,0.25,0.34], "papel":[640,0.09,0.9,0.38],
	"apodo":[660,1.1,0.015,0], "rudis":[392,1.65,0.01,0], "victoria":[523,2.0,0.012,0]
}
const HZ: int = 16000
static var cache: Dictionary = {}

static func crear(clave: String) -> AudioStreamWAV:
	if cache.has(clave): return cache[clave]
	var bucle: bool = not PERFIL.has(clave)
	var p: Array = PERFIL.get(clave,[0,4.0,0,0])
	var n: int = int(HZ*p[1])
	var datos: PackedByteArray = PackedByteArray()
	datos.resize(2*n)
	var azar: RandomNumberGenerator = RandomNumberGenerator.new()
	azar.seed = clave.hash()
	var grave: float = 0
	var medio: float = 0
	var campana: bool = clave in ["apodo","rudis","victoria"]
	for i: int in n:
		var t: float = float(i)/HZ
		var u: float = float(i)/n
		var ruido: float = azar.randf_range(-1,1)
		var muestra: float
		if bucle:
			grave = lerpf(grave,ruido,0.045)
			medio = lerpf(medio,ruido,0.29)
			var viento: float = grave*(1.2+0.42*sin(TAU*u))
			match clave:
				"arena","barracas":
					muestra = viento+medio*0.36+sin(TAU*185*t+sin(31*t))*0.035
					if clave=="barracas":
						muestra = muestra*0.55+0.36*sin(TAU*152*t)*exp(-36*fmod(t,1.0))
					else:
						# Formantes desfasados para distinguir la tribuna del viento.
						for j: int in 4:
							var fase_voz: float = TAU*(143+31*j)*t+4*sin((6+j)*t)
							var vocal: float = sin(fase_voz)+0.6*sin(3*fase_voz)+0.32*sin(5*fase_voz)
							muestra += vocal*0.042*(1+sin((3+j)*t+j))
				"villa":
					muestra = viento+0.19*sin(TAU*1280*t)*exp(-9*fmod(t,2.0))
				"hospital": muestra = viento*0.5+medio*0.2+0.06*sin(TAU*740*t)*exp(-18*fmod(t,1.33))
				_: muestra = viento*0.55+0.045*sin(TAU*132*t)
			muestra *= minf(1,minf(u,1-u)*180)
		else:
			var fase: float = TAU*p[0]*t*(1-0.5*p[3]*u)
			var tono: float = 0.72*sin(fase)+0.28*sin(fase*2.73)
			if campana: tono = 0.55*sin(fase)+0.3*sin(fase*1.5)+0.15*sin(fase*2.01)
			muestra = lerpf(tono,ruido,p[2])*exp(-5*u)*minf(1,t*600)*(1-u)
		if clave=="esquiva":
				medio = lerpf(medio,ruido,0.28)
				muestra = medio*0.65*sin(PI*u)
		datos.encode_s16(2*i,int(30000*clampf(muestra,-1,1)))
	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.mix_rate = HZ
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.data = datos
	if bucle:
		wav.loop_end = n
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	cache[clave] = wav
	return wav
