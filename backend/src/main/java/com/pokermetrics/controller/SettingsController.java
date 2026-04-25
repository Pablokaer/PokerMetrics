package com.pokermetrics.controller;

import com.pokermetrics.dto.ApiResponse;
import com.pokermetrics.dto.SettingsDTO;
import com.pokermetrics.entity.User;
import com.pokermetrics.service.SettingsService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/settings")
@RequiredArgsConstructor
public class SettingsController {

    private final SettingsService settingsService;

    @GetMapping
    public ResponseEntity<ApiResponse<SettingsDTO.Response>> getSettings(
        @AuthenticationPrincipal User user
    ) {
        return ResponseEntity.ok(ApiResponse.ok(settingsService.getSettings(user.getId())));
    }

    @PutMapping
    public ResponseEntity<ApiResponse<SettingsDTO.Response>> updateSettings(
        @AuthenticationPrincipal User user,
        @Valid @RequestBody SettingsDTO.UpdateRequest request
    ) {
        return ResponseEntity.ok(ApiResponse.ok(settingsService.updateSettings(user.getId(), request)));
    }
}
