package com.pokermetrics.service;

import com.pokermetrics.dto.DashboardDTO;
import com.pokermetrics.dto.PerformanceDTO;
import com.pokermetrics.entity.Tournament;
import com.pokermetrics.enums.Period;
import com.pokermetrics.repository.TournamentRepository;
import com.pokermetrics.repository.UserSettingsRepository;
import com.pokermetrics.exception.NotFoundException;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class PerformanceService {

    private final TournamentRepository tournamentRepository;
    private final UserSettingsRepository settingsRepository;

    @Transactional(readOnly = true)
    public PerformanceDTO.Response getPerformance(UUID userId, Period period) {
        var fromDate    = period.getFromDate().orElse(null);
        var tournaments = tournamentRepository.findByUserIdAndFromDate(userId, fromDate);

        // Current period metrics
        var current = computeMetrics(tournaments);

        // Previous period (same length)
        var prevFrom   = getPreviousPeriodStart(period);
        var prevTournaments = prevFrom != null
            ? tournamentRepository.findByUserIdAndFromDate(userId, prevFrom).stream()
                .filter(t -> fromDate == null || t.getPlayedAt().isBefore(fromDate))
                .toList()
            : List.<Tournament>of();
        var previous = computeMetrics(prevTournaments);

        var trend = determineTrend(current.roi(), previous.roi());

        // Chart points
        var settings    = settingsRepository.findByUserId(userId).orElseThrow(NotFoundException::settings);
        var chartPoints = buildChartPoints(userId, settings.getInitialBankroll(), fromDate);

        return new PerformanceDTO.Response(
            current.roi(),
            current.itm(),
            current.netProfit(),
            current.count(),
            current.abi(),
            trend,
            previous.roi(),
            previous.netProfit(),
            previous.count(),
            period.name(),
            chartPoints
        );
    }

    private record Metrics(BigDecimal roi, BigDecimal itm, BigDecimal netProfit, BigDecimal abi, int count) {}

    private Metrics computeMetrics(List<Tournament> ts) {
        if (ts.isEmpty()) return new Metrics(BigDecimal.ZERO, BigDecimal.ZERO, BigDecimal.ZERO, BigDecimal.ZERO, 0);

        var invested = ts.stream().map(Tournament::getTotalInvested).reduce(BigDecimal.ZERO, BigDecimal::add);
        var prizes   = ts.stream().map(Tournament::getPrizeWon).reduce(BigDecimal.ZERO, BigDecimal::add);
        var net      = prizes.subtract(invested);

        var roi = invested.compareTo(BigDecimal.ZERO) == 0 ? BigDecimal.ZERO
            : net.divide(invested, 4, RoundingMode.HALF_UP).multiply(BigDecimal.valueOf(100)).setScale(2, RoundingMode.HALF_UP);

        var itmCount = ts.stream().filter(Tournament::isItm).count();
        var itm      = BigDecimal.valueOf(itmCount * 100.0 / ts.size()).setScale(2, RoundingMode.HALF_UP);
        var abi      = invested.divide(BigDecimal.valueOf(ts.size()), 2, RoundingMode.HALF_UP);

        return new Metrics(roi, itm, net, abi, ts.size());
    }

    private PerformanceDTO.Trend determineTrend(BigDecimal current, BigDecimal previous) {
        int cmp = current.compareTo(previous);
        if (cmp > 0) return PerformanceDTO.Trend.POSITIVE;
        if (cmp < 0) return PerformanceDTO.Trend.NEGATIVE;
        return PerformanceDTO.Trend.NEUTRAL;
    }

    private LocalDate getPreviousPeriodStart(Period period) {
        return switch (period) {
            case DAYS_7  -> LocalDate.now().minusDays(14);
            case DAYS_30 -> LocalDate.now().minusDays(60);
            case DAYS_90 -> LocalDate.now().minusDays(180);
            case YEAR_1  -> LocalDate.now().minusYears(2);
            default      -> null;
        };
    }

    private List<DashboardDTO.ChartPoint> buildChartPoints(UUID userId, BigDecimal initial, LocalDate fromDate) {
        var dailyNets = tournamentRepository.getDailyNetByUserId(userId, fromDate);
        var points    = new ArrayList<DashboardDTO.ChartPoint>();
        var running   = initial;
        for (var d : dailyNets) {
            running = running.add(d.getDailyNet());
            points.add(new DashboardDTO.ChartPoint(d.getDate(), running));
        }
        return points;
    }
}
