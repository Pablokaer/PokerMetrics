package com.pokermetrics.controller;

import com.pokermetrics.dto.ApiResponse;
import com.pokermetrics.dto.UserDTO;
import com.pokermetrics.entity.User;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/users")
@RequiredArgsConstructor
public class UserController {

    @GetMapping("/me")
    public ResponseEntity<ApiResponse<UserDTO>> getMe(@AuthenticationPrincipal User user) {
        return ResponseEntity.ok(ApiResponse.ok(
            new UserDTO(user.getId(), user.getName(), user.getEmail())
        ));
    }
}
