package model.bean;

import java.time.LocalDate;
import java.time.format.DateTimeParseException;

public final class OrderDateRange {
    private final LocalDate from;
    private final LocalDate to;

    private OrderDateRange(LocalDate from, LocalDate to) {
        this.from = from;
        this.to = to;
    }

    public static OrderDateRange parse(String from, String to) {
        LocalDate start = parseDate(from);
        LocalDate end = parseDate(to);
        if (start != null && end != null && start.isAfter(end)) {
            throw new IllegalArgumentException("Ngày bắt đầu phải trước hoặc bằng ngày kết thúc.");
        }
        return new OrderDateRange(start, end);
    }

    private static LocalDate parseDate(String value) {
        if (value == null || value.trim().isEmpty()) {
            return null;
        }
        try {
            LocalDate date = LocalDate.parse(value);
            if (date.getYear() >= 1970 && date.getYear() <= 9998) {
                return date;
            }
        } catch (DateTimeParseException ignored) {
            // Invalid dates share the same form message.
        }
        throw new IllegalArgumentException("Ngày phải hợp lệ trong khoảng năm 1970 đến 9998.");
    }

    public LocalDate getFrom() {
        return from;
    }

    public LocalDate getTo() {
        return to;
    }
}
