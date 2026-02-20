package com.spring.util;

import java.time.Duration;
import java.time.LocalDateTime;

public class TimeAgoUtil {

    // ✅ keep old name to support your NotificationServiceImpl
    public static String toTimeAgo(LocalDateTime t) {
        return timeAgo(t);
    }

    // ✅ new generic method (we can use anywhere)
    public static String timeAgo(LocalDateTime t) {
        if (t == null) return "";
        LocalDateTime now = LocalDateTime.now();
        if (t.isAfter(now)) return "just now";

        Duration d = Duration.between(t, now);
        long sec = d.getSeconds();

        if (sec < 60) return "just now";

        long min = sec / 60;
        if (min < 60) return min + (min == 1 ? " minute ago" : " minutes ago");

        long hour = min / 60;
        if (hour < 24) return hour + (hour == 1 ? " hour ago" : " hours ago");

        long day = hour / 24;
        if (day < 7) return day + (day == 1 ? " day ago" : " days ago");

        long week = day / 7;
        if (week < 4) return week + (week == 1 ? " week ago" : " weeks ago");

        long month = day / 30;
        if (month < 12) return month + (month == 1 ? " month ago" : " months ago");

        long year = day / 365;
        return year + (year == 1 ? " year ago" : " years ago");
    }
}
