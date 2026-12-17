import System;

namespace time {
    struct TimeValue [
        pub u32 seconds,
        pub u32 nanoseconds
    ];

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

    bool monotonic(TimeValue* value){
        if value == null { return false; }
        return sys::monotonic(&value->seconds,&value->nanoseconds);
    }

    bool unix_time(TimeValue* value){
        if value == null { return false; }
        return sys::realtime(&value->seconds,&value->nanoseconds);
    }

    u32 nano(){
        TimeValue value;
        if time::monotonic(&value) == false { return 0; }
        return value.nanoseconds;
    }

    u32 micro(){
        return time::nano() / 1000;
    }

    u32 milli(){
        return time::nano() / 1000000;
    }

    u32 seconds(){
        TimeValue value;
        if time::monotonic(&value) == false { return 0; }
        return value.seconds;
    }

    u32 unix_seconds(){
        TimeValue value;
        if time::unix_time(&value) == false { return 0; }
        return value.seconds;
    }

    bool sleep(u32 seconds,u32 nanoseconds){
        if nanoseconds >= 1000000000 { return false; }
        for u32 i = 0,i<seconds,i+=1 {
            if sys::nanosleep(1000000000) == false { return false; }
        }
        return sys::nanosleep(nanoseconds);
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
           value->hour > 23 || value->minute > 59 || value->second > 59 ||
           value->nanosecond >= 1000000000 { return false; }
        return true;
    }

    u32 day_number(u32 seconds){
        return seconds / 86400;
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

    bool to_unix_time(DateTime* value,TimeValue* timestamp){
        if timestamp == null || time::valid_date(value) == false { return false; }
        u32 days = time::days_before_year(value->year);
        days += time::days_before_month(value);
        days += value->day - 1;

        u32 day_seconds = value->hour * 3600;
        day_seconds += value->minute * 60;
        day_seconds += value->second;
        if days > (0xFFFFFFFF - day_seconds) / 86400 { return false; }

        timestamp->seconds = days * 86400 + day_seconds;
        timestamp->nanoseconds = value->nanosecond;
        return true;
    }

    u32 to_unix(DateTime* value){
        TimeValue timestamp;
        if time::to_unix_time(value,&timestamp) == false { return 0; }
        return timestamp.seconds;
    }

    void from_unix_core(DateTime* value,u32 seconds){
        if value == null { return; }
        u32 days = time::day_number(seconds);
        value->weekday = (days + 4) % 7;
        time::set_year_day(value,&days);
        time::set_month_day(value,&days);
        time::set_clock(value,seconds);
    }

    void from_unix(DateTime* value,u32 seconds){
        if value == null { return; }
        value->nanosecond = 0;
        time::from_unix_core(value,seconds);
    }

    bool from_unix_time(DateTime* value,u32 seconds,u32 nanoseconds){
        if value == null { return false; }
        if nanoseconds >= 1000000000 { return false; }
        value->nanosecond = nanoseconds;
        time::from_unix_core(value,seconds);
        return true;
    }

    bool now(DateTime* value){
        if value == null { return false; }
        TimeValue timestamp;
        if time::unix_time(&timestamp) == false { return false; }
        value->nanosecond = timestamp.nanoseconds;
        time::from_unix_core(value,timestamp.seconds);
        return true;
    }
}
