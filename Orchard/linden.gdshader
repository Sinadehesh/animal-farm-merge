shader_type spatial;
render_mode cull_disabled, unshaded;
uniform vec3 variety=vec3(1.);
uniform float dusk;
uniform float wind;
uniform float damp;
varying vec3 pigment;
varying float height;
varying vec3 place;
void vertex(){
    pigment=pow(max(COLOR.rgb,vec3(.001)),vec3(.448));
    height=VERTEX.y;
    place=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    float leaf=step(pigment.r,pigment.g);
    VERTEX.x+=leaf*(.016+.015*damp)*sin(wind*1.67+place.x*2.7+place.z*1.36+height*.86)*min(height*3.,1.);
    VERTEX.z+=.013*leaf*sin(wind*2.18+place.z*5.+height*3.48);
}
void fragment(){
    vec3 n=normalize(mat3(INV_VIEW_MATRIX)*NORMAL);
    vec3 sun=normalize(vec3(-.57,.82,.39));
    float warm=1.-abs(2.*dusk-1.);
    vec3 light=mix(vec3(1.,.992,.968),vec3(1.11,.773,.528),warm);
    light=mix(light,vec3(.258,.39,.61),dusk*dusk);
    float face=abs(dot(n,sun));
    float leaf=step(pigment.r,pigment.g);
    float edge=distance(place.xz*vec2(.9,1.),vec2(0.,-.5));
    float shade=1.-.39*smoothstep(7.,13.,edge);
    float air=.67+.22*face+.21*smoothstep(.02,.72,height);
    vec3 paint=pigment*mix(vec3(1.),variety,leaf)*vec3(1.,1.,.955);
    float mottling=sin(place.x*2.81+place.z*.8+sin(place.z*3.14))+cos(place.z*1.46-place.x+height);
    // Tiny flecks of reflected sky break up the shadowed mass under the outer sprays.
    vec3 u=place*vec3(19.,23.,18.);
    float dapple=sin(u.x+1.66*sin(.71*u.z+u.y*.44))*cos(u.z+.71*u.x+1.72*cos(u.y+u.z*.54));
    float bounce=smoothstep(.43,.88,dapple)*leaf;
    paint+=vec3(.039,.061,.017)*bounce;
    paint*=1.+.054*dapple*leaf;
    paint=mix(paint,paint*vec3(.773,.876,1.026),smoothstep(6.7,14.,edge));
    ALBEDO=paint*shade*light*air*(.981+.059*mottling)*(1.-.17*damp);
}
