// Rhai script to generate TAC5xxx Biquad registers
// Arguments: start_page, filter_count, channel_name, start_filter_idx

let start_page = args["start_page"];
let filter_count = args["filter_count"];
let channel_name = args["channel_name"];
let start_filter_idx = args["start_filter_idx"];

let registers = [];

for i in 0..filter_count {
    let page = start_page + (i / 6);
    let base = 8 + (i % 6) * 20;
    let filter_idx = start_filter_idx + i;

    // Coefficients: N0, N1, N2, D1, D2
    let coeffs = ["N0", "N1", "N2", "D1", "D2"];

    for coeff_idx in 0..5 {
        let coeff = coeffs[coeff_idx];
        let coeff_base = base + coeff_idx * 4;

        // Reset values: N0 has special values, others are 0
        let reset_vals = if coeff == "N0" {
            [0x7F, 0xFF, 0xFF, 0xFF]
        } else {
            [0x00, 0x00, 0x00, 0x00]
        };

        for byte_idx in 0..4 {
            let addr = coeff_base + byte_idx;
            let name = `${channel_name}_BQ${filter_idx}_${coeff}_BYT${byte_idx + 1}`;

            let bits_start = 31 - byte_idx * 8;
            let bits_end = bits_start - 7;
            let desc = `Programmable ${channel_name} biquad ${filter_idx}, ${coeff} coefficient byte[${bits_start}:${bits_end}]`;

            let reg = #{
                "name": name,
                "address": addr,
                "access": "RW",
                "reset_value": reset_vals[byte_idx],
                "description": desc,
                "width_bits": 8
            };

            registers.push(reg);
        }
    }
}

registers
