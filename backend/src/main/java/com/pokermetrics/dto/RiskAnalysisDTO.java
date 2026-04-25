package com.pokermetrics.dto;

import java.math.BigDecimal;
import java.util.List;

public class RiskAnalysisDTO {

    public record Response(
        BigDecimal currentBankroll,
        BigDecimal recommendedBuyIn,
        BigDecimal conservativeBuyIn,
        BigDecimal aggressiveBuyIn,
        RiskLevel currentRiskLevel,
        BigDecimal currentBuyIns,
        List<CategorySuggestion> categorySuggestions
    ) {}

    public enum RiskLevel {
        LOW, MEDIUM, HIGH, VERY_HIGH
    }

    public record CategorySuggestion(
        String category,      // MICRO, LOW, MEDIUM, HIGH
        BigDecimal minBuyIn,
        BigDecimal maxBuyIn,
        String safetyLabel,   // "Muito seguro", "Ideal", "Agressivo"
        String safetyDetail,
        int buyInsAvailable,
        Suitability suitability
    ) {}

    public enum Suitability {
        SAFE, IDEAL, AGGRESSIVE, NOT_RECOMMENDED
    }
}
