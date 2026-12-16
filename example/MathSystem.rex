import System;
import Math;
import "Support.rex";

namespace math_system_tests {
    i32 run() {
        i32 failures = 0;
        failures += test::check(math::uint::pow(3,4) == 81,"integer power");
        failures += test::check(math::uint::logb(2,32) == 5,"integer binary logarithm");
        failures += test::check(math::uint::log10(999) == 2,"integer decimal logarithm");
        failures += test::check(math::uint::min(2,3) == 2,"unsigned minimum");
        failures += test::check(math::uint::max(2,3) == 3,"unsigned maximum");
        failures += test::check(math::int::sign(-5) == -1,"negative integer sign");
        failures += test::check(math::int::sign(0) == 0,"zero integer sign");
        failures += test::check(math::int::sign(7) == 1,"positive integer sign");
        failures += test::check(math::int::min(-4,3) == -4,"signed minimum");
        failures += test::check(math::int::max(-4,3) == 3,"signed maximum");

        asize before = sys::time_nano();
        sys::nanosleep(1000000);
        asize after = sys::time_nano();
        failures += test::check(after >= before,"system monotonic time and sleep");
        return failures;
    }
}
