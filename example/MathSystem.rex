import System;
import Math;
import Time;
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

        u64 before = time::nano();
        sys::nanosleep(1000000);
        u64 after = time::nano();
        failures += test::check(after >= before,"system monotonic time and sleep");

        failures += test::check(time::is_leap_year(2000),"Gregorian leap century");
        failures += test::check(!time::is_leap_year(1900),"Gregorian common century");
        failures += test::check(time::days_in_month(2000,2) == 29,"leap February length");

        time::DateTime epoch;
        time::from_unix(&epoch,0);
        failures += test::check(
            epoch.year == 1970 && epoch.month == 1 && epoch.day == 1 &&
            epoch.hour == 0 && epoch.minute == 0 && epoch.second == 0 &&
            epoch.weekday == 4 && epoch.yearday == 1,
            "Unix epoch date conversion"
        );

        u32 leap_day_timestamp = 951782400;
        time::DateTime leap_day;
        time::from_unix(&leap_day,leap_day_timestamp);
        failures += test::check(
            leap_day.year == 2000 && leap_day.month == 2 && leap_day.day == 29,
            "leap day timestamp conversion"
        );
        failures += test::check(
            time::to_unix(&leap_day) == leap_day_timestamp,
            "date to timestamp conversion"
        );

        time::DateTime current;
        time::now(&current);
        failures += test::check(
            current.month >= 1 && current.month <= 12 &&
            current.day >= 1 && current.day <= time::days_in_month(current.year,current.month) &&
            current.hour < 24 && current.minute < 60 && current.second < 60 &&
            current.nanosecond < 1000000000,
            "current UTC date and time"
        );
        failures += test::check(time::unix_nanoseconds() > 0,"current Unix timestamp");
        return failures;
    }
}
