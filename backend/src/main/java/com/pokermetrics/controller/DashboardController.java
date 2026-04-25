package com.pokermetrics.controller;

import com.pokermetrics.dto.ApiResponse;
import com.pokermetrics.dto.DashboardDTO;
import com.pokermetrics.entity.User;
import com.pokermetrics.enums.Period;
import com.pokermetrics.service.BankrollService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping
@RequiredArgsConstructor
public class DashboardController {

    private final BankrollService bankrollService;

    @GetMapping("/dashboard")
    public ResponseEntity<ApiResponse<DashboardDTO.Response>> getDashboard(
        @AuthenticationPrincipal User user,
        @RequestParam(defaultValue = "30D") String period
    ) {
        var p = Period.fromString(period);
        return ResponseEntity.ok(ApiResponse.ok(bankrollService.getDashboard(user.getId(), p)));
    }

    @GetMapping("/bankroll/history")
    public ResponseEntity<ApiResponse<List<DashboardDTO.ChartPoint>>> getBankrollHistory(
        @AuthenticationPrincipal User user,
        @RequestParam(defaultValue = "30D") String period
    ) {
        var p = Period.fromString(period);
        return ResponseEntity.ok(ApiResponse.ok(bankrollService.getBankrollHistory(user.getId(), p)));
    }
}
