package com.pokermetrics.service;

import com.pokermetrics.dto.RiskAnalysisDTO;
import com.pokermetrics.entity.Tournament;
import com.pokermetrics.exception.NotFoundException;
import com.pokermetrics.repository.TournamentRepository;
import com.pokermetrics.repository.UserSettingsRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.List;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class RiskAnalysisService {

    private final TournamentRepository tournamentRepository;
    private final UserSettingsRepository settingsRepository;

    @Transactional(readOnly = true)
    public RiskAnalysisDTO.Response getRiskAnalysis(UUID userId) {
        var settings    = settingsRepository.findByUserId(userId).orElseThrow(NotFoundException::settings);
        var tournaments = tournamentRepository.findByUserIdAndFromDate(userId, null);

        var totalInvested = tournaments.stream()
            .map(Tournament::getTotalInvested).reduce(BigDecimal.ZERO, BigDecimal::add);
        var totalPrizes = tournaments.stream()
            .map(Tournament::getPrizeWon).reduce(BigDecimal.ZERO, BigDecimal::add);

        var netProfit       = totalPrizes.subtract(totalInvested);
        var currentBankroll = settings.getInitialBankroll().add(netProfit);

        // ABI (average buy-in)
        var abi = tournaments.isEmpty() ? BigDecimal.valueOf(10)
            : totalInvested.divide(BigDecimal.valueOf(tournaments.size()), 2, RoundingMode.HALF_UP);

        // Buy-in recommendations
        var recommended  = currentBankroll.divide(BigDecimal.valueOf(100), 2, RoundingMode.HALF_UP);
        var conservative = currentBankroll.divide(BigDecimal.valueOf(150), 2, RoundingMode.HALF_UP);
        var aggressive   = currentBankroll.divide(BigDecimal.valueOf(50),  2, RoundingMode.HALF_UP);

        // Current buy-ins available
        var currentBuyIns = abi.compareTo(BigDecimal.ZERO) == 0
            ? BigDecimal.valueOf(999)
            : currentBankroll.divide(abi, 1, RoundingMode.FLOOR);

        var riskLevel = classifyRisk(currentBuyIns);

        var suggestions = buildCategorySuggestions(currentBankroll);

        return new RiskAnalysisDTO.Response(
            currentBankroll,
            recommended,
            conservative,
            aggressive,
            riskLevel,
            currentBuyIns,
            suggestions
        );
    }

    private RiskAnalysisDTO.RiskLevel classifyRisk(BigDecimal buyIns) {
        int b = buyIns.intValue();
        if (b >= 150) return RiskAnalysisDTO.RiskLevel.LOW;
        if (b >= 85)  return RiskAnalysisDTO.RiskLevel.MEDIUM;
        if (b >= 30)  return RiskAnalysisDTO.RiskLevel.HIGH;
        return RiskAnalysisDTO.RiskLevel.VERY_HIGH;
    }

    private List<RiskAnalysisDTO.CategorySuggestion> buildCategorySuggestions(BigDecimal bankroll) {
        record Cat(String name, BigDecimal min, BigDecimal max) {}

        var categories = List.of(
            new Cat("MICRO",  BigDecimal.ONE,                BigDecimal.valueOf(10)),
            new Cat("LOW",    BigDecimal.valueOf(10),         BigDecimal.valueOf(50)),
            new Cat("MEDIUM", BigDecimal.valueOf(50),         BigDecimal.valueOf(250)),
            new Cat("HIGH",   BigDecimal.valueOf(250),        BigDecimal.valueOf(1000))
        );

        return categories.stream().map(cat -> {
            // Use mid-point of buy-in range to estimate buy-ins available
            var midBuyIn    = cat.min().add(cat.max()).divide(BigDecimal.TWO, 2, RoundingMode.HALF_UP);
            var buyInsAvail = bankroll.divide(midBuyIn, 0, RoundingMode.FLOOR).intValue();

            var suitability = classifySuitability(buyInsAvail);
            var safetyLabel  = switch (suitability) {
                case SAFE             -> "Muito seguro";
                case IDEAL            -> "Ideal";
                case AGGRESSIVE       -> "Agressivo";
                case NOT_RECOMMENDED  -> "Não recomendado";
            };
            var safetyDetail = switch (suitability) {
                case SAFE            -> buyInsAvail + "+ buy-ins · Volatilidade baixa";
                case IDEAL           -> buyInsAvail + " buy-ins · Volatilidade média";
                case AGGRESSIVE      -> buyInsAvail + " buy-ins · Volatilidade alta";
                case NOT_RECOMMENDED -> buyInsAvail + " buy-ins · Risco muito alto";
            };

            return new RiskAnalysisDTO.CategorySuggestion(
                cat.name(), cat.min(), cat.max(), safetyLabel, safetyDetail, buyInsAvail, suitability
            );
        }).toList();
    }

    private RiskAnalysisDTO.Suitability classifySuitability(int buyIns) {
        if (buyIns >= 150) return RiskAnalysisDTO.Suitability.SAFE;
        if (buyIns >= 85)  return RiskAnalysisDTO.Suitability.IDEAL;
        if (buyIns >= 30)  return RiskAnalysisDTO.Suitability.AGGRESSIVE;
        return RiskAnalysisDTO.Suitability.NOT_RECOMMENDED;
    }
}
