import env::u;
import package::physics::{integrate, PI};
import package::viz::{
    posmod, heatmap, num_bins,
    bits_theta, bits_p_theta, bits_length, bits_p_length,
    angular_bits_p_theta, max_p_theta, max_length, max_p_length
};

@uniforms struct Uniforms {
    @auto resolution: vec2f,
    @auto time: f32,
    @range(100, 3000, 100, 1200) num_steps: u32,
    @range(0.001, 0.05, 0.001, 0.01) dt: f32,
    @range(0.0, 20.0, 0.01, 9.81) gravity: f32,
    @range(0.1, 3.0, 0.1, 1.0) rest_length: f32,
    @toggle angular_only: u32,
}

var<private> hist: array<u32, num_bins>;

@fragment fn fs_main(@builtin(position) pos: vec4f) -> @location(0) vec4f {
    // Map pixel to [-1.5, 1.5] x [-1.5, 1.5] (square, centered)
    let res = min(u.resolution.x, u.resolution.y);
    let uv = (pos.xy - 0.5 * u.resolution) / res + 0.5;
    let x0 = mix(-1.5, 1.5, uv.x);
    let y0 = mix(-1.5, 1.5, 1.0 - uv.y);

    // Initial conditions: pixel position ==> (theta, length), zero momentum
    let theta0 = atan2(x0, -y0);
    let length0 = sqrt(x0 * x0 + y0 * y0);

    simulate(vec4f(theta0, 0.0, length0, 0.0));
    return vec4f(heatmap(entropy() / 8.0), 1.0);
}

// Integrate trajectory, binning each step into a phase-space histogram
fn simulate(state: vec4f) {
    var s = state;
    for (var i: u32 = 0u; i < u.num_steps; i++) {
        s = integrate(s, u.dt);
        let b_theta = clamp(u32(f32(1 << bits_theta) * (posmod(s.x, 2 * PI) / (2 * PI))), 0, (1 << bits_theta) - 1);

        var bin: u32;
        if u.angular_only != 0u {
            // Use wider p_theta bins (8 bits) for more angular detail
            let b_pt = clamp(u32((s.y + max_p_theta) / (2 * max_p_theta) * f32(1 << angular_bits_p_theta)), 0, (1 << angular_bits_p_theta) - 1);
            bin = b_theta | (b_pt << bits_theta);
        } else {
            let b_p_theta  = clamp(u32((s.y + max_p_theta) / (2 * max_p_theta) * f32(1 << bits_p_theta)), 0, (1 << bits_p_theta) - 1);
            let b_length   = clamp(u32(s.z / max_length * f32(1 << bits_length)), 0, (1 << bits_length) - 1);
            let b_p_length = clamp(u32((s.w + max_p_length) / (2 * max_p_length) * f32(1 << bits_p_length)), 0, (1 << bits_p_length) - 1);
            bin = b_theta | (b_p_theta << bits_theta)
                          | (b_length << (bits_theta + bits_p_theta))
                          | (b_p_length << (bits_theta + bits_p_theta + bits_length));
        }
        hist[bin] = hist[bin] + 1u;
    }
}

// Shannon entropy of the visit histogram (bits)
fn entropy() -> f32 {
    let effective_bins = select(num_bins, (1u << (bits_theta + angular_bits_p_theta)) - 1u, u.angular_only != 0u);
    var h: f32 = 0.0;
    let total = f32(u.num_steps);
    for (var j: u32 = 0u; j < effective_bins; j++) {
        if hist[j] > 0u {
            let p = f32(hist[j]) / total;
            h -= p * log2(p);
        }
    }
    return h;
}
