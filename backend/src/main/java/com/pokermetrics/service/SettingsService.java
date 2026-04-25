package com.pokermetrics.service;

import com.pokermetrics.dto.SettingsDTO;
import com.pokermetrics.exception.NotFoundException;
import com.pokermetrics.repository.UserSettingsRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.UUID;

@Service
@RequiredArgsConstructor
public class SettingsService {

    private final UserSettingsRepository settingsRepository;

    @Transactional(readOnly = true)
    public SettingsDTO.Response getSettings(UUID userId) {
        var s = settingsRepository.findByUserId(userId).orElseThrow(NotFoundException::settings);
        return new SettingsDTO.Response(s.getCurrency(), s.getRiskTolerance(), s.getMonthlyGoal(), s.getInitialBankroll(), s.getDarkMode());
    }

    @Transactional
    public SettingsDTO.Response updateSettings(UUID userId, SettingsDTO.UpdateRequest request) {
        var s = settingsRepository.findByUserId(userId).orElseThrow(NotFoundException::settings);

        if (request.currency()         != null) s.setCurrency(request.currency());
        if (request.riskTolerance()    != null) s.setRiskTolerance(request.riskTolerance());
        if (request.monthlyGoal()      != null) s.setMonthlyGoal(request.monthlyGoal());
        if (request.initialBankroll()  != null) s.setInitialBankroll(request.initialBankroll());
        if (request.darkMode()         != null) s.setDarkMode(request.darkMode());

        var saved = settingsRepository.save(s);
        return new SettingsDTO.Response(saved.getCurrency(), saved.getRiskTolerance(), saved.getMonthlyGoal(), saved.getInitialBankroll(), saved.getDarkMode());
    }
}
