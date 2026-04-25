package com.pokermetrics.enums;

import java.time.LocalDate;
import java.util.Optional;

public enum Period {
    DAYS_7,
    DAYS_30,
    DAYS_90,
    YEAR_1,
    ALL_TIME;

    public Optional<LocalDate> getFromDate() {
        return switch (this) {
            case DAYS_7   -> Optional.of(LocalDate.now().minusDays(7));
            case DAYS_30  -> Optional.of(LocalDate.now().minusDays(30));
            case DAYS_90  -> Optional.of(LocalDate.now().minusDays(90));
            case YEAR_1   -> Optional.of(LocalDate.now().minusYears(1));
            case ALL_TIME -> Optional.empty();
        };
    }

    public static Period fromString(String value) {
        return switch (value.toUpperCase()) {
            case "7D"   -> DAYS_7;
            case "30D"  -> DAYS_30;
            case "90D"  -> DAYS_90;
            case "1Y"   -> YEAR_1;
            default     -> ALL_TIME;
        };
    }
}
