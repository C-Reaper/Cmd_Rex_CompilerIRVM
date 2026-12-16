import System;

namespace time {
    struct DateTime [
        pub u32 year,
        pub u32 month,
        pub u32 day,
        pub u32 weekday,
        pub u32 yearday,
        pub u32 hour,
        pub u32 minute,
        pub u32 second,
        pub u32 nanosecond
    ];

    u64 nano(){
        return sys::time_nano();
    }
    u64 micro(){
        return sys::time_micro();
    }
    u64 milli(){
        return sys::time_milli();
    }
    u64 seconds(){
        return sys::secs();
    }

    u64 unix_seconds(){
        return (u64)sys::epoch_secs();
    }
    u64 unix_nanoseconds(){
        u64 seconds = time::unix_seconds();
        u64 nanoseconds = sys::epoch_nanos();
        u64 billion = 1000000000;
        return seconds * billion + nanoseconds;
    }

    bool is_leap_year(u32 year){
        return year % 4 == 0 && (year % 100 != 0 || year % 400 == 0);
    }

    u32 days_in_month(u32 year,u32 month){
        if month == 2 {
            if time::is_leap_year(year) { return 29; }
            return 28;
        }
        if month == 4 || month == 6 || month == 9 || month == 11 {
            return 30;
        }
        if month >= 1 && month <= 12 {
            return 31;
        }
        return 0;
    }

    bool valid_date(DateTime* value){
        if value == null { return false; }
        if value->year < 1970 || value->year > 2106 ||
           value->month < 1 || value->month > 12 { return false; }
        if value->day < 1 || value->day > time::days_in_month(value->year,value->month) ||
           value->hour > 23 || value->minute > 59 || value->second > 59 { return false; }
        return true;
    }

    u32 year_from_days(u32* days){
        u32 year = 1970;
        u32 days_in_year = 365;
        if time::is_leap_year(year) { days_in_year = 366; }
        while *days >= days_in_year {
            *days -= days_in_year;
            year += 1;
            days_in_year = 365;
            if time::is_leap_year(year) { days_in_year = 366; }
        }
        return year;
    }

    u32 month_from_days(u32* days,u32 year){
        u32 month = 1;
        u32 month_length = time::days_in_month(year,month);
        while *days >= month_length {
            *days -= month_length;
            month += 1;
            month_length = time::days_in_month(year,month);
        }
        return month;
    }

    u32 day_number(u32 seconds){
        return seconds / 86400;
    }

    void set_year_day(DateTime* value,u32* days){
        value->year = time::year_from_days(days);
        value->yearday = *days + 1;
    }

    void set_month_day(DateTime* value,u32* days){
        value->month = time::month_from_days(days,value->year);
        value->day = *days + 1;
    }

    void set_clock(DateTime* value,u32 seconds){
        u32 day_seconds = seconds % 86400;
        value->hour = day_seconds / 3600;
        value->minute = (day_seconds % 3600) / 60;
        value->second = day_seconds % 60;
    }

    u32 days_before_year(u32 target_year){
        u32 days = 0;
        for u32 year = 1970,year<target_year,year+=1 {
            if time::is_leap_year(year) { days += 366; }
            else { days += 365; }
        }
        return days;
    }

    u32 days_before_month(DateTime* value){
        u32 days = 0;
        for u32 month = 1,month<value->month,month+=1 {
            days += time::days_in_month(value->year,month);
        }
        return days;
    }

    u64 to_unix(DateTime* value){
        if time::valid_date(value) == false { return 0; }
        u32 days = time::days_before_year(value->year);
        days += time::days_before_month(value);
        days += value->day - 1;

        u64 total_seconds = days;
        u64 seconds_per_day = 86400;
        total_seconds *= seconds_per_day;
        total_seconds += value->hour * 3600;
        total_seconds += value->minute * 60;
        total_seconds += value->second;
        u32 high_seconds = (u32)(total_seconds >> 32);
        if high_seconds != 0 { return 0; }
        return total_seconds;
    }

    void from_unix(DateTime* value,u32 seconds){
        if value == null { return; }
        u32 days = time::day_number(seconds);
        value->weekday = (days + 4) % 7;
        time::set_year_day(value,&days);
        time::set_month_day(value,&days);
        time::set_clock(value,seconds);
        value->nanosecond = 0;
    }

    void from_unix_nanoseconds(DateTime* value,u64 timestamp){
        u64 billion = 1000000000;
        u64 seconds = timestamp / billion;
        u32 nanoseconds = (u32)(timestamp % billion);
        u32 high_seconds = (u32)(seconds >> 32);
        if value == null { return; }
        if high_seconds != 0 { return; }
        time::from_unix(value,(u32)seconds);
        value->nanosecond = nanoseconds;
    }

    u64 to_unix_nanoseconds(DateTime* value){
        if value == null { return 0; }
        if value->nanosecond >= 1000000000 { return 0; }
        u64 seconds = time::to_unix(value);
        if seconds == 0 && (value->year != 1970 || value->month != 1 || value->day != 1 ||
            value->hour != 0 || value->minute != 0 || value->second != 0) {
            return 0;
        }
        u64 billion = 1000000000;
        return seconds * billion + value->nanosecond;
    }

    void now(DateTime* value){
        if value == null { return; }
        time::from_unix(value,(u32)time::unix_seconds());
        value->nanosecond = sys::epoch_nanos();
    }
}
