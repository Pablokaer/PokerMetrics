package com.pokermetrics.service;

import com.pokermetrics.dto.DashboardDTO;
import com.pokermetrics.entity.Tournament;
import com.pokermetrics.entity.UserSettings;
import com.pokermetrics.enums.Period;
import com.pokermetrics.exception.NotFoundException;
import com.pokermetrics.repository.TournamentRepository;
import com.pokermetrics.repository.UserSettingsRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.util.*;

@Service
@RequiredArgsConstructor
public class BankrollService {

    private final TournamentRepository tournamentRepository;
    private final UserSettingsRepository settingsRepository;

    @Transactional(readOnly = true)
    public DashboardDTO.Response getDashboard(UUID userId, Period period) {
        var settings   = getSettings(userId);
        var fromDate   = period.getFromDate().orElse(null);
        var tournaments = tournamentRepository.findByUserIdAndFromDate(userId, fromDate);

        var metrics     = calculateMetrics(tournaments);
        var chartPoints = buildChartPoints(userId, settings.getInitialBankroll(), fromDate);
        var currentBankroll = settings.getInitialBankroll().add(metrics.netProfit());

        // Today change
        var today    = tournamentRepository.findByUserIdAndFromDate(userId, LocalDate.now());
        var todayNet = sumNet(today);

        // 7d change
        var from7d  = tournamentRepository.findByUserIdAndFromDate(userId, LocalDate.now().minusDays(7));
        var net7d   = sumNet(from7d);

        return new DashboardDTO.Response(
            currentBankroll,
            metrics.netProfit(),
            metrics.roi(),
            metrics.itm(),
            metrics.abi(),
            metrics.count(),
            todayNet,
            net7d,
            classifyBankroll(currentBankroll, metrics.abi()),
            period.name(),
            chartPoints
        );
    }

    @Transactional(readOnly = true)
    public List<DashboardDTO.ChartPoint> getBankrollHistory(UUID userId, Period period) {
        var settings  = getSettings(userId);
        var fromDate  = period.getFromDate().orElse(null);
        return buildChartPoints(userId, settings.getInitialBankroll(), fromDate);
    }

    // ---- private helpers ----

    private record Metrics(BigDecimal netProfit, BigDecimal roi, BigDecimal itm, BigDecimal abi, int count) {}

    private Metrics calculateMetrics(List<Tournament> tournaments) {
        if (tournaments.isEmpty()) {
            return new Metrics(BigDecimal.ZERO, BigDecimal.ZERO, BigDecimal.ZERO, BigDecimal.ZERO, 0);
        }

        var totalInvested = tournaments.stream()
            .map(Tournament::getTotalInvested)
            .reduce(BigDecimal.ZERO, BigDecimal::add);

        var totalPrizes = tournaments.stream()
            .map(Tournament::getPrizeWon)
            .reduce(BigDecimal.ZERO, BigDecimal::add);

        var netProfit = totalPrizes.subtract(totalInvested);

        var roi = totalInvested.compareTo(BigDecimal.ZERO) == 0
            ? BigDecimal.ZERO
            : netProfit.divide(totalInvested, 4, RoundingMode.HALF_UP)
                       .multiply(BigDecimal.valueOf(100))
                       .setScale(2, RoundingMode.HALF_UP);

        long itmCount = tournaments.stream().filter(Tournament::isItm).count();
        var  itm      = BigDecimal.valueOf(itmCount * 100.0 / tournaments.size())
                                  .setScale(2, RoundingMode.HALF_UP);

        var abi = totalInvested.divide(BigDecimal.valueOf(tournaments.size()), 2, RoundingMode.HALF_UP);

        return new Metrics(netProfit, roi, itm, abi, tournaments.size());
    }

    private List<DashboardDTO.ChartPoint> buildChartPoints(UUID userId, BigDecimal initial, LocalDate fromDate) {
        var dailyNets = tournamentRepository.getDailyNetByUserId(userId, fromDate);

        // Build cumulative chart
        var points = new ArrayList<DashboardDTO.ChartPoint>();
        var running = initial;

        for (var daily : dailyNets) {
            running = running.add(daily.getDailyNet());
            points.add(new DashboardDTO.ChartPoint(daily.getDate(), running));
        }

        if (points.isEmpty()) {
            points.add(new DashboardDTO.ChartPoint(LocalDate.now(), initial));
        }

        return points;
    }

    private DashboardDTO.BankrollStatus classifyBankroll(BigDecimal bankroll, BigDecimal abi) {
        if (abi == null || abi.compareTo(BigDecimal.ZERO) == 0) return DashboardDTO.BankrollStatus.HEALTHY;

        var buyIns = bankroll.divide(abi, 0, RoundingMode.FLOOR).intValue();

        if (buyIns >= 85) return DashboardDTO.BankrollStatus.HEALTHY;
        if (buyIns >= 30) return DashboardDTO.BankrollStatus.WARNING;
        return DashboardDTO.BankrollStatus.RISK;
    }

    private BigDecimal sumNet(List<Tournament> tournaments) {
        return tournaments.stream()
            .map(Tournament::getNetResult)
            .reduce(BigDecimal.ZERO, BigDecimal::add);
    }

    private UserSettings getSettings(UUID userId) {
        return settingsRepository.findByUserId(userId)
            .orElseThrow(NotFoundException::settings);
    }
}
