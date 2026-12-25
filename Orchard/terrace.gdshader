shader_type spatial;
varying vec3 pt;
uniform vec3 high : source_color=vec3(.655,.83,.295);
uniform vec3 low : source_color=vec3(.285,.635,.27);
uniform vec3 path_col : source_color=vec3(.892,.692,.426);
uniform float wet = 0.0;
void vertex() {pt=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
uniform vec4 roads[16];
uniform int links;
uniform bool crossing;
void fragment(){
	vec2 p=pt.xz;
	float m=.52+.22*sin(p.x*1.7+p.y*.63)+.14*sin(p.y*2.25-p.x*.82)+.08*cos(4.0*p.y+sin(p.x*5.4));
	float micro=.5+.5*sin(p.x*17.3+cos(p.y*15.1))*.5+.25*cos(p.y*23.7-p.x*11.9);
	float dapple=smoothstep(.28,.82,.5+.36*sin(p.x*.55+p.y*.42)+.22*cos(p.x*.31-p.y*.68));
	vec3 meadow=mix(low,high,clamp(m*.86+micro*.14,0.,1.));
	meadow=mix(meadow,meadow*vec3(1.07,1.06,.96),dapple*.45);
	float width=12.;
	for (int i=0;i<links;i++){
		vec2 u=p-roads[i].xy;
		vec2 v=roads[i].zw-roads[i].xy;
		float dist=length(u-v*clamp(dot(u,v)/max(.001,dot(v,v)),0.,1.));
		width=min(width,dist+(i<7?.0:.26));
	}
	if (crossing && p.x>2.32 && p.x<6.08)width=12.;
	float wobble=.076*sin(p.x*7.+cos(p.y*4.))+.043*cos(p.y*9.);
	float a=smoothstep(.85,1.04,width+wobble);
	float verge=smoothstep(.78,.96,width+wobble)*(1.-smoothstep(.96,1.22,width+wobble));
	float pebble=smoothstep(.68,.95,sin(p.x*19.5+sin(p.y*14.))*cos(p.y*18.3));
	vec3 gravel=path_col*(.93+.12*m+.08*pebble);
	vec3 col=mix(gravel,meadow*(1.-verge*.11),a);
	col=mix(col,col*vec3(.80,.84,.88),wet*.42);
	ALBEDO=col;
	ROUGHNESS=mix(.96,.38,wet*(1.-a*.35));
	SPECULAR=mix(.12,.48,wet);
}
