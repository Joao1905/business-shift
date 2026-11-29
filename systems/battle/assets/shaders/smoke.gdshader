// Smoke for the factory: black square particles that rise out of the chimneys and fade away.
//
// HOW IT WORKS
// All particles are drawn by ONE MultiMeshInstance2D (one draw call). GDScript creates every
// particle once and gives each a position (the chimney mouth) plus four random numbers.
// From then on the GPU does all the animation: the position of a particle is a pure
// function of TIME and its random numbers, so no per-frame CPU work and no stored state.
//
// A shader runs in two stages:
//   vertex()   - once per corner of each square: decides WHERE it is drawn.
//   fragment() - once per covered pixel: decides WHAT COLOR it is.
shader_type canvas_item;

// Uniforms are values we pass in from GDScript (set_shader_parameter) or the inspector.
uniform float particle_size = 1.0;  // Side length of each square, in pixels
uniform float emit_width = 4.0;     // Horizontal range (px) particles spawn across at the chimney mouth
uniform float lifetime = 2.5;       // Seconds for one particle to rise and fade out
uniform float rise_height = 60.0;   // How far (px) a particle travels upward in its lifetime
uniform float spread = 14.0;        // Max random sideways drift (px) by the end of its life
uniform float wind = 8.0;           // Steady sideways push (px) that builds up with age
uniform float max_alpha = 0.8;      // Opacity at the thickest point

// A varying carries a value from vertex() to fragment().
varying float v_alpha;

void vertex() {
	// The 4 random numbers (each 0..1) that GDScript stored for this particle.
	vec4 rnd = INSTANCE_CUSTOM;

	// Each particle lives a slightly different time, so the plume looks uneven.
	float vary = mix(0.6, 1.0, rnd.y);
	float life = lifetime * vary;

	// age: 0 = just born, 1 = dead. fract() keeps only the fractional part, so the value
	// loops 0 -> 1 -> 0 -> 1 forever. Adding rnd.x gives every particle a different starting
	// point in the loop, which is what stops them from all pulsing in sync.
	float age = fract(TIME / life + rnd.x);

	// Ease-out curve: fast right after leaving the chimney, slowing down as it rises.
	float eased = 1.0 - (1.0 - age) * (1.0 - age);

	vec2 offset;
	offset.x = (rnd.z - 0.5) * emit_width;                 // Random spawn point along the chimney mouth
	offset.x += (rnd.w - 0.5) * 2.0 * spread * age;        // Random drift left or right, widening over time
	offset.x += wind * age * age;                          // Wind pushes harder the older the smoke is
	offset.y = -rise_height * vary * eased;                // In Godot 2D, up is negative Y

	// VERTEX starts as the corner of a 1x1 quad centered on (0,0). Scale it to the particle
	// size, then move it. Godot then applies the instance position (the chimney) afterwards.
	VERTEX = VERTEX * particle_size + offset;

	// Quick fade-in (avoids a visible pop at spawn), then a fade-out until it dies.
	// The fade-out reaches 0 exactly when the loop restarts, so the reset is invisible.
	v_alpha = max_alpha * smoothstep(0.0, 0.1, age) * (1.0 - age);
}

void fragment() {
	// Light Grey-ish.
	COLOR = vec4(0.8, 0.8, 0.8, v_alpha);
}
