package com.pokermetrics.dto;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;

public class DashboardDTO {

    public record Response(
        BigDecimal currentBankroll,
        BigDecimal netProfit,
        BigDecimal roi,
        BigDecimal itm,
        BigDecimal abi,
        int tournamentsPlayed,
        BigDecimal changeToday,
        BigDecimal change7d,
        BankrollStatus bankrollStatus,
        String period,
        List<ChartPoint> chartPoints
    ) {}

    public record ChartPoint(
        LocalDate date,
        BigDecimal bankroll
    ) {}

    public enum BankrollStatus {
        HEALTHY,   // >= 85 buy-ins
        WARNING,   // 30-84 buy-ins
        RISK       // < 30 buy-ins
    }
}
