package com.foodinventory.user;

import jakarta.validation.constraints.NotNull;

public record ActivationRequest(@NotNull Boolean active) {
}
