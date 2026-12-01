package com.foodinventory.supplier;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record SupplierRequest(
		@NotBlank @Size(max = 200) String name,
		@Size(max = 160) String contactName,
		@NotBlank @Size(max = 40) String phone,
		@NotBlank @Size(max = 500) String address,
		@Email @Size(max = 320) String email,
		@Size(max = 2000) String notes) {
}
