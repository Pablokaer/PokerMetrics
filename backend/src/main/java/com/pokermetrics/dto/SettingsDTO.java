package com.pokermetrics.dto;

import com.pokermetrics.enums.RiskTolerance;
import jakarta.validation.constraints.DecimalMin;

import java.math.BigDecimal;

public class SettingsDTO {

    public record Response(
        String currency,
        RiskTolerance riskTolerance,
        BigDecimal monthlyGoal,
        BigDecimal initialBankroll,
        Boolean darkMode
    ) {}

    public record UpdateRequest(
        String currency,
        RiskTolerance riskTolerance,
        @DecimalMin("0.0") BigDecimal monthlyGoal,
        @DecimalMin("0.0") BigDecimal initialBankroll,
        Boolean darkMode
    ) {}
}
