use crate::config::N200_VECTOR_LANES;

/// Functional arithmetic engine for the AINeuronX N200 Virtual Runtime.
///
/// Implements 16-bit scalar and four-lane vector arithmetic,
/// with 32-bit accumulators for multiply-accumulate operations.
///
/// This engine performs real arithmetic operations in software.
/// It does not yet implement matrix scheduling, systolic execution,
/// cycle-accurate simulation, or multi-instance orchestration.
#[derive(Debug, Default, Clone, Copy)]
pub struct N200ComputeEngine;

impl N200ComputeEngine {
    /// Creates a new functional compute engine.
    pub const fn new() -> Self {
        Self
    }

    /// Performs signed 16-bit addition with modular overflow.
    pub fn add_i16(&self, lhs: i16, rhs: i16) -> i16 {
        lhs.wrapping_add(rhs)
    }

    /// Performs signed 16-bit subtraction with modular overflow.
    pub fn sub_i16(&self, lhs: i16, rhs: i16) -> i16 {
        lhs.wrapping_sub(rhs)
    }

    /// Performs signed 16-bit multiplication with modular overflow.
    pub fn mul_i16(&self, lhs: i16, rhs: i16) -> i16 {
        lhs.wrapping_mul(rhs)
    }

    /// Performs signed 32-bit multiply-accumulate.
    ///
    /// The 16-bit operands are multiplied exactly in 32 bits.
    /// The accumulator addition uses modular overflow.
    pub fn mac_i16(&self, accumulator: i32, lhs: i16, rhs: i16) -> i32 {
        let product = i32::from(lhs) * i32::from(rhs);
        accumulator.wrapping_add(product)
    }

    /// Performs four-lane signed 16-bit vector addition.
    pub fn vector_add_i16(
        &self,
        lhs: [i16; N200_VECTOR_LANES],
        rhs: [i16; N200_VECTOR_LANES],
    ) -> [i16; N200_VECTOR_LANES] {
        std::array::from_fn(|lane| self.add_i16(lhs[lane], rhs[lane]))
    }

    /// Performs four-lane signed 16-bit vector subtraction.
    pub fn vector_sub_i16(
        &self,
        lhs: [i16; N200_VECTOR_LANES],
        rhs: [i16; N200_VECTOR_LANES],
    ) -> [i16; N200_VECTOR_LANES] {
        std::array::from_fn(|lane| self.sub_i16(lhs[lane], rhs[lane]))
    }

    /// Performs four-lane signed 16-bit vector multiplication.
    pub fn vector_mul_i16(
        &self,
        lhs: [i16; N200_VECTOR_LANES],
        rhs: [i16; N200_VECTOR_LANES],
    ) -> [i16; N200_VECTOR_LANES] {
        std::array::from_fn(|lane| self.mul_i16(lhs[lane], rhs[lane]))
    }

    /// Performs four-lane signed 32-bit multiply-accumulate.
    pub fn vector_mac_i16(
        &self,
        accumulator: [i32; N200_VECTOR_LANES],
        lhs: [i16; N200_VECTOR_LANES],
        rhs: [i16; N200_VECTOR_LANES],
    ) -> [i32; N200_VECTOR_LANES] {
        std::array::from_fn(|lane| {
            self.mac_i16(accumulator[lane], lhs[lane], rhs[lane])
        })
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn engine() -> N200ComputeEngine {
        N200ComputeEngine::new()
    }

    #[test]
    fn scalar_addition_is_correct() {
        assert_eq!(engine().add_i16(15, 5), 20);
    }

    #[test]
    fn scalar_subtraction_is_correct() {
        assert_eq!(engine().sub_i16(15, 5), 10);
    }

    #[test]
    fn scalar_multiplication_is_correct() {
        assert_eq!(engine().mul_i16(50, -24), -1200);
    }

    #[test]
    fn scalar_mac_is_correct() {
        assert_eq!(engine().mac_i16(0, 50, -24), -1200);
    }

    #[test]
    fn scalar_addition_wraps_on_overflow() {
        assert_eq!(engine().add_i16(i16::MAX, 1), i16::MIN);
    }

    #[test]
    fn scalar_subtraction_wraps_on_underflow() {
        assert_eq!(engine().sub_i16(i16::MIN, 1), i16::MAX);
    }

    #[test]
    fn scalar_multiplication_wraps_on_overflow() {
        assert_eq!(engine().mul_i16(i16::MIN, -1), i16::MIN);
    }

    #[test]
    fn scalar_mac_wraps_accumulator_overflow() {
        assert_eq!(engine().mac_i16(i32::MAX, 1, 1), i32::MIN);
    }

    #[test]
    fn vector_addition_processes_four_lanes() {
        let result = engine().vector_add_i16(
            [10, 20, 30, 40],
            [5, 10, 15, 20],
        );

        assert_eq!(result, [15, 30, 45, 60]);
    }

    #[test]
    fn vector_subtraction_processes_four_lanes() {
        let result = engine().vector_sub_i16(
            [10, 20, 30, 40],
            [5, 10, 15, 20],
        );

        assert_eq!(result, [5, 10, 15, 20]);
    }

    #[test]
    fn vector_multiplication_processes_four_lanes() {
        let result = engine().vector_mul_i16(
            [2, 3, 4, 5],
            [10, 20, 30, 40],
        );

        assert_eq!(result, [20, 60, 120, 200]);
    }

    #[test]
    fn vector_mac_processes_four_lanes() {
        let result = engine().vector_mac_i16(
            [10, 20, 30, 40],
            [2, 3, 4, 5],
            [10, 20, 30, 40],
        );

        assert_eq!(result, [30, 80, 150, 240]);
    }

    #[test]
    fn vector_operations_wrap_independently_per_lane() {
        let result = engine().vector_add_i16(
            [i16::MAX, 10, i16::MIN, 100],
            [1, 20, -1, 200],
        );

        assert_eq!(result, [i16::MIN, 30, i16::MAX, 300]);
    }
}
