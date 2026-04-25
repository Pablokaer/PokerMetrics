package com.pokermetrics.dto;

import java.math.BigDecimal;
import java.util.List;

public class PerformanceDTO {

    public record Response(
        BigDecimal roi,
        BigDecimal itm,
        BigDecimal netProfit,
        int tournamentsPlayed,
        BigDecimal abi,
        Trend trend,
        BigDecimal previousRoi,
        BigDecimal previousNetProfit,
        int previousTournamentsPlayed,
        String period,
        List<DashboardDTO.ChartPoint> chartPoints
    ) {}

    public enum Trend {
        POSITIVE, NEGATIVE, NEUTRAL
    }
}
