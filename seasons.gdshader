shader_type canvas_item;

// Change foliage on the outdoor atlas. Keep the untextured avatar and the UI unchanged.
uniform int season = 0;
uniform float tide = 0.0;
varying vec2 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

// Fold at the edges of the water tile, then blend two different scales.
// Snap to world pixels before moving the highlights to keep scrolling steady.
vec2 lake_uv(vec2 at) {
	vec2 folded = abs(fract(at*0.5)*2.0-1.0);
	return (vec2(1.0,273.0) + folded*269.0)/544.0;
}

void fragment() {
	vec3 c = COLOR.rgb;
	if (textureSize(TEXTURE,0).x == 544 && UV.x < 0.5 && UV.y > 0.5) {
		vec2 p = floor(world);
		float shadow = sin(p.x*0.023 + p.y*0.019) * cos(p.y*0.033 - p.x*0.011);
		float swell = sin(p.y*0.13 + p.x*0.023 + tide*0.9);
		vec2 a = p + vec2(5.0*swell + 7.0*sin(p.y*0.067), 2.0*sin(p.x*0.042));
		vec2 b = p + vec2(10.0*sin(p.y*0.062 - tide*0.35), 1.0);
		vec3 near_wave = texture(TEXTURE,lake_uv(a/vec2(157.0,149.0))).rgb;
		vec3 far_wave = texture(TEXTURE,lake_uv(b/vec2(99.0,112.0)+vec2(0.39,0.65))).rgb;
		vec3 tone = mix(near_wave,far_wave,0.40 + 0.22*shadow);
		COLOR.rgb = tone*vec3(0.68,0.81,0.87)*(0.98+0.07*shadow+0.025*swell);
	} else if (season > 0 && TEXTURE_PIXEL_SIZE.x < 0.01 && c.g > c.r * 1.03 && c.g > c.b * 1.35) {
		float value = dot(c, vec3(0.23, 0.67, 0.10));
		if (season == 1) {
			COLOR.rgb = mix(c, vec3(c.r*0.70, c.g*0.94, c.b+0.12), 0.65);
		} else if (season == 2) {
			COLOR.rgb = vec3(value*1.53, value*0.91, value*0.30) + vec3(0.035,0.02,0.01);
		} else {
			vec3 frost = mix(vec3(0.1,0.21,0.29), vec3(0.95,0.99,1.0), smoothstep(0.09,0.66,value));
			COLOR.rgb = frost;
		}
	}
}
