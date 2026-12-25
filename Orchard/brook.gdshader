shader_type spatial;
render_mode unshaded;
uniform float time = 0.0;
uniform float night = 0.0;
uniform float silt = 0.0;
uniform float rain = 0.0;
uniform bool is_river = false;
varying vec3 site;
void vertex() {site=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
	vec2 p=site.xz;
	float f=sin(p.x*3.0+sin(p.y*1.6-time*1.05)+time*.68)*.5+.5;
	float d=cos(p.y*4.8+time*1.35+sin(p.x*2.8+time*.9));
	float caust=sin(p.x*6.2+time*1.4)*cos(p.y*5.7-time*1.1)+sin((p.x+p.y)*4.5+time*1.7)*.6;
	float caust_hi=smoothstep(.82,1.38,caust);
	float foam=smoothstep(.86,.96,d)*smoothstep(.70,.94,f);
	float edge_foam=0.0;
	if (is_river){
		float bank=abs(p.x-4.2);
		edge_foam=smoothstep(1.38,1.74,bank)*(.55+.45*sin(p.y*5.5-time*2.2));
	}else{
		float shore=smoothstep(-.82,-.46,p.y)+smoothstep(5.45,5.92,abs(p.x));
		edge_foam=clamp(shore,0.,1.)*(.5+.5*sin(p.x*4.8+p.y*3.6-time*2.0));
	}
	float ray=sin(p.y*13.+time*3.1+f*5.)*sin(p.x*2.1+time*1.1);
	float ripple=0.0;
	if (rain>.01){
		vec2 cell=floor(p*1.45);
		vec2 loc=fract(p*1.45)-.5;
		float h=fract(sin(dot(cell,vec2(127.1,311.7)))*43758.5453);
		float phase=fract(time*1.15+h);
		float ring=abs(length(loc)-phase*.44);
		ripple=(1.-smoothstep(.01,.045,ring))*(1.-phase)*rain;
	}
	vec3 deep=vec3(.018,.355,.52);
	vec3 shallow=vec3(.085,.78,.67);
	vec3 clear=mix(deep,shallow,.24+f*.40+d*.08+caust_hi*.18);
	vec3 base=mix(clear,vec3(.22,.32,.14),silt*.82);
	float sunset=1.-abs(night*2.-1.);
	vec3 glint_col=mix(vec3(.60,.86,.82),vec3(1.,.74,.48),sunset*.72);
	glint_col=mix(glint_col,vec3(.65,.82,1.),night*night*.65);
	vec3 sun_water=base+glint_col*(foam*.46+.44*smoothstep(.85,.99,ray)+edge_foam*.34+ripple*.55);
	vec3 dusk_tint=mix(sun_water,sun_water*vec3(1.06,.86,.72),sunset*.32);
	ALBEDO=mix(dusk_tint,sun_water*vec3(.19,.32,.58),night*night);
}
