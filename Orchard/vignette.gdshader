shader_type canvas_item;
void fragment() {
    vec4 portrait=texture(TEXTURE,UV);
    vec2 d=(UV-vec2(.5,.485))*vec2(.98,.95);
    float r=length(d);
    vec3 fill=mix(vec3(1.,.945,.799),vec3(.997,.805,.522),smoothstep(.15,.55,r));
    vec3 color=fill*(1.-portrait.a)+portrait.rgb;
    COLOR=vec4(color,1.-smoothstep(.468,.491,r));
}
