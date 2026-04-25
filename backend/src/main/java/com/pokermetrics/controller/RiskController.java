package com.pokermetrics.controller;

import com.pokermetrics.dto.ApiResponse;
import com.pokermetrics.dto.RiskAnalysisDTO;
import com.pokermetrics.entity.User;
import com.pokermetrics.service.RiskAnalysisService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/risk-analysis")
@RequiredArgsConstructor
public class RiskController {

    private final RiskAnalysisService riskAnalysisService;

    @GetMapping
    public ResponseEntity<ApiResponse<RiskAnalysisDTO.Response>> getRiskAnalysis(
        @AuthenticationPrincipal User user
    ) {
        return ResponseEntity.ok(ApiResponse.ok(riskAnalysisService.getRiskAnalysis(user.getId())));
    }
}
