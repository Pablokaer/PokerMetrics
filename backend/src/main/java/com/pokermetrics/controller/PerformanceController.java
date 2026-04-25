package com.pokermetrics.controller;

import com.pokermetrics.dto.ApiResponse;
import com.pokermetrics.dto.PerformanceDTO;
import com.pokermetrics.entity.User;
import com.pokermetrics.enums.Period;
import com.pokermetrics.service.PerformanceService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/performance")
@RequiredArgsConstructor
public class PerformanceController {

    private final PerformanceService performanceService;

    @GetMapping
    public ResponseEntity<ApiResponse<PerformanceDTO.Response>> getPerformance(
        @AuthenticationPrincipal User user,
        @RequestParam(defaultValue = "30D") String period
    ) {
        var p = Period.fromString(period);
        return ResponseEntity.ok(ApiResponse.ok(performanceService.getPerformance(user.getId(), p)));
    }
}
