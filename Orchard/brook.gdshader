shader_type spatial;
render_mode unshaded;
uniform float time;
uniform float night;
uniform float silt;
uniform float rain;
varying vec2 site;
void vertex(){site=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
void fragment(){
    vec2 p=site;
    float t=time*(1.+rain*.49);
    float ripple=sin(p.x*3.76+sin(p.y*1.79-t)+t*.558);
    float glint=cos(p.y*12.2+t*1.3+1.7*sin(p.x*3.53+t));
    float light=sin(p.y*28.+t*3.+ripple*3.)*sin(p.x*4.+t);
    float border=min(min(5.946-abs(p.x),-.436-p.y),p.y+8.41);
    float ford=1.-smoothstep(.66,1.44,abs(p.x+2.031)+ripple*.13);
    float edge=1.-smoothstep(.19,1.9,border+.184*ripple);
    float sky=.53+.29*sin(p.y*1.94+p.x*.72+.49*ripple)+.14*ripple+.083*glint;
    vec3 clear=mix(vec3(.055,.242,.329),vec3(.197,.609,.584),sky);
    vec3 base=mix(clear,vec3(.332,.377,.208),silt*.82);
    vec3 surface=base*(1.-.42*ford-.36*edge);
    surface+=vec3(.46,.687,.68)*(.19*smoothstep(.84,.998,light)+.42*smoothstep(.923,.994,glint)*smoothstep(.74,.97,ripple))*(1.-.91*ford);
    if(rain>.1){
        vec2 cell=p*1.34;
        float phase=fract(time*1.54+fract(sin(dot(floor(cell),vec2(7.397,64.881)))*847.48));
        surface+=vec3(.36,.533,.616)*.74*(1.-phase)*(1.-smoothstep(.012,.049,abs(length(fract(cell)-.5)-phase*.401)));
    }
    ALBEDO=mix(surface,surface*vec3(.213,.361,.622),night);
}
