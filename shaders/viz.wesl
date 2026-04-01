// Histogram bin layout: theta | p_theta | length | p_length
// Total bits <= 11 (2048 u32s = 8192 bytes, the private address space limit)
const bits_theta: u32 = 5;
const bits_p_theta: u32 = 2;
const bits_length: u32 = 2;
const bits_p_length: u32 = 2;

// Angular-only mode: reallocate length/p_length bits to p_theta
const angular_bits_p_theta: u32 = bits_p_theta + bits_length + bits_p_length;

const num_bins: u32 = (1 << (bits_theta + bits_p_theta + bits_length + bits_p_length)) - 1;

// Clamp ranges for binning
const max_p_theta: f32 = 25.0;
const max_length: f32 = 6.0;
const max_p_length: f32 = 10.0;

fn posmod(a: f32, n: f32) -> f32 {
    return a - n * floor(a / n);
}

// Heatmap: black ==> blue ==> cyan ==> green ==> yellow ==> red
fn heatmap(t: f32) -> vec3f {
    let s = clamp(t, 0.0, 1.0) * 5.0;
    let i = min(u32(s), 4u);
    let f = fract(s);
    switch i {
        case 0u: { return mix(vec3f(0.0, 0.0, 0.05), vec3f(0.0, 0.0, 1.0), f); }
        case 1u: { return mix(vec3f(0.0, 0.0, 1.0), vec3f(0.0, 1.0, 1.0), f); }
        case 2u: { return mix(vec3f(0.0, 1.0, 1.0), vec3f(0.0, 1.0, 0.0), f); }
        case 3u: { return mix(vec3f(0.0, 1.0, 0.0), vec3f(1.0, 1.0, 0.0), f); }
        case 4u: { return mix(vec3f(1.0, 1.0, 0.0), vec3f(1.0, 0.0, 0.0), f); }
        default: { return vec3f(1.0, 0.0, 0.0); }
    }
}
