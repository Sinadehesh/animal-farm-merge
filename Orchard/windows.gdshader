shader_type spatial;
render_mode unshaded;
uniform float dusk;
varying vec3 color;
varying vec3 object_pos;
void vertex(){
    object_pos=VERTEX;
    color=COLOR.rgb;
}
void fragment(){
    float shine=smoothstep(.18,.22,object_pos.x-object_pos.y)*smoothstep(-.46,-.37,object_pos.y-object_pos.x);
    vec3 pane=color+vec3(.11,.143,.17)*shine;
    float shade=1.-.6*pow(max(abs(object_pos.x),abs(object_pos.y))*2.,6.);
    ALBEDO=mix(pane,vec3(1.,.75,.287)*(.96+.1*object_pos.y),smoothstep(.07,.82,dusk))*(.45+.55*shade);
}
