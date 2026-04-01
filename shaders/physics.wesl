// Spring pendulum in Hamiltonian form
// State vector: (theta, p_theta, length, p_length)
//   theta    = pendulum angle from vertical
//   length   = spring length
//   p_theta  = angular momentum = mass * length^2 * theta_dot
//   p_length = radial momentum  = mass * length_dot
//
// Hamilton's equations:
//   theta_dot    =  p_theta / (mass * length^2)
//   p_theta_dot  = -mass * gravity * length * sin(theta)
//   length_dot   =  p_length / mass
//   p_length_dot =  p_theta^2 / (mass * length^3)
//                  + spring_force(rest_length - length)
//                  + mass * gravity * cos(theta)

import env::u;

const mass: f32 = 1.0;
const PI: f32 = 3.14159265358979323;

// Spring potential P(x) = x^4 - x^2, where x = rest_length - length
// P'(x) = 4x^3 - 9x^2
fn spring_force(x: f32) -> f32 {
    return 4.0 * x * x * x - 9.0 * x * x;
}

// Time derivatives of the state vector
fn derivatives(state: vec4f) -> vec4f {
    let theta    = state.x;
    let p_theta  = state.y;
    let length   = max(state.z, 0.001);
    let p_length = state.w;
    let length2  = length * length;
    let length3  = length2 * length;

    let theta_dot    = p_theta / (mass * length2);
    let p_theta_dot  = -mass * u.gravity * length * sin(theta);
    let length_dot   = p_length / mass;
    let p_length_dot = p_theta * p_theta / (mass * length3)
                     + spring_force(u.rest_length - length)
                     + mass * u.gravity * cos(theta);

    return vec4f(theta_dot, p_theta_dot, length_dot, p_length_dot);
}

// 4th-order Runge-Kutta integrator
fn integrate(state: vec4f, dt: f32) -> vec4f {
    let k1 = derivatives(state);
    let k2 = derivatives(state + 0.5 * dt * k1);
    let k3 = derivatives(state + 0.5 * dt * k2);
    let k4 = derivatives(state + dt * k3);
    return state + (dt / 6.0) * (k1 + 2.0 * k2 + 2.0 * k3 + k4);
}
