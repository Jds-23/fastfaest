use std::time::Instant;

const WARMUP_RUNS: usize = 5;
const MICROSECONDS_PER_SECOND: f64 = 1_000_000.0;

pub fn median_microseconds(runs: usize, mut operation: impl FnMut()) -> f64 {
    assert!(runs % 2 == 1);
    for _ in 0..WARMUP_RUNS {
        operation();
    }
    let mut samples = Vec::with_capacity(runs);
    for _ in 0..runs {
        let start = Instant::now();
        operation();
        samples.push(start.elapsed().as_secs_f64() * MICROSECONDS_PER_SECOND);
    }
    samples.sort_by(f64::total_cmp);
    assert_eq!(samples.len(), runs);
    samples[runs / 2]
}
