package com.pokermetrics.service;

import com.pokermetrics.dto.AuthDTO;
import com.pokermetrics.dto.UserDTO;
import com.pokermetrics.entity.User;
import com.pokermetrics.entity.UserSettings;
import com.pokermetrics.exception.ConflictException;
import com.pokermetrics.repository.UserRepository;
import com.pokermetrics.repository.UserSettingsRepository;
import com.pokermetrics.security.JwtService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
@Slf4j
public class AuthService {

    private final UserRepository userRepository;
    private final UserSettingsRepository settingsRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;
    private final AuthenticationManager authenticationManager;

    @Transactional
    public AuthDTO.AuthResponse register(AuthDTO.RegisterRequest request) {
        if (userRepository.existsByEmail(request.email())) {
            throw new ConflictException("Email already registered: " + request.email());
        }

        var user = User.builder()
            .name(request.name())
            .email(request.email())
            .password(passwordEncoder.encode(request.password()))
            .build();

        user = userRepository.save(user);

        // Create default settings
        var settings = UserSettings.builder()
            .user(user)
            .build();
        settingsRepository.save(settings);

        var accessToken  = jwtService.generateToken(user);
        var refreshToken = jwtService.generateRefreshToken(user);

        log.info("User registered: {}", user.getEmail());

        return AuthDTO.AuthResponse.of(accessToken, refreshToken, jwtService.getExpiration(), toDTO(user));
    }

    public AuthDTO.AuthResponse login(AuthDTO.LoginRequest request) {
        authenticationManager.authenticate(
            new UsernamePasswordAuthenticationToken(request.email(), request.password())
        );

        var user = userRepository.findByEmail(request.email()).orElseThrow();
        var accessToken  = jwtService.generateToken(user);
        var refreshToken = jwtService.generateRefreshToken(user);

        return AuthDTO.AuthResponse.of(accessToken, refreshToken, jwtService.getExpiration(), toDTO(user));
    }

    public AuthDTO.AuthResponse refresh(AuthDTO.RefreshRequest request) {
        var email = jwtService.extractUsername(request.refreshToken());
        var user  = userRepository.findByEmail(email).orElseThrow();

        if (!jwtService.isTokenValid(request.refreshToken(), user)) {
            throw new com.pokermetrics.exception.NotFoundException("Invalid or expired refresh token");
        }

        var accessToken  = jwtService.generateToken(user);
        var refreshToken = jwtService.generateRefreshToken(user);

        return AuthDTO.AuthResponse.of(accessToken, refreshToken, jwtService.getExpiration(), toDTO(user));
    }

    private UserDTO toDTO(User user) {
        return new UserDTO(user.getId(), user.getName(), user.getEmail());
    }
}
