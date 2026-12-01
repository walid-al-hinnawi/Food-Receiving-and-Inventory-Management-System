package com.foodinventory.auth;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.AuthenticationException;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.http.converter.HttpMessageNotReadableException;
import org.springframework.web.method.annotation.MethodArgumentTypeMismatchException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import com.foodinventory.catalog.CatalogConflictException;
import com.foodinventory.catalog.InvalidCatalogQueryException;
import com.foodinventory.product.ProductNotFoundException;
import com.foodinventory.supplier.SupplierNotFoundException;
import com.foodinventory.receiving.InvalidReceiptDataException;
import com.foodinventory.receiving.ReceiptAccessDeniedException;
import com.foodinventory.receiving.ReceiptNotFoundException;
import com.foodinventory.receiving.InvalidReceiptTransitionException;
import com.foodinventory.receiving.InspectionNotFoundException;
import com.foodinventory.receiving.ReceiptItemNotFoundException;
import com.foodinventory.receiving.AttachmentNotFoundException;
import com.foodinventory.receiving.InvalidAttachmentException;
import com.foodinventory.receiving.StorageUnavailableException;
import com.foodinventory.receiving.AttachmentTooLargeException;
import com.foodinventory.audit.AuditLogNotFoundException;
import com.foodinventory.inventory.InventoryOperationException;
import com.foodinventory.inventory.WarehouseNotFoundException;
import org.springframework.web.multipart.MaxUploadSizeExceededException;

import java.util.Map;

@RestControllerAdvice
public class ApiExceptionHandler {

	@ExceptionHandler({AuthenticationException.class, InvalidRefreshTokenException.class})
	ResponseEntity<Map<String, Object>> unauthorized(RuntimeException exception) {
		return response(HttpStatus.UNAUTHORIZED, "unauthorized", "Authentication is required or invalid.");
	}

	@ExceptionHandler(UserNotFoundException.class)
	ResponseEntity<Map<String, Object>> notFound(UserNotFoundException exception) {
		return response(HttpStatus.NOT_FOUND, "not_found", exception.getMessage());
	}

	@ExceptionHandler({ProductNotFoundException.class, SupplierNotFoundException.class, AuditLogNotFoundException.class})
	ResponseEntity<Map<String, Object>> catalogNotFound(RuntimeException exception) {
		return response(HttpStatus.NOT_FOUND, "not_found", exception.getMessage());
	}

	@ExceptionHandler({ReceiptNotFoundException.class, InspectionNotFoundException.class,
			ReceiptItemNotFoundException.class, AttachmentNotFoundException.class, WarehouseNotFoundException.class})
	ResponseEntity<Map<String, Object>> receiptNotFound(RuntimeException exception) {
		return response(HttpStatus.NOT_FOUND, "not_found", exception.getMessage());
	}

	@ExceptionHandler(InvalidAttachmentException.class)
	ResponseEntity<Map<String, Object>> invalidAttachment(InvalidAttachmentException exception) {
		return response(HttpStatus.BAD_REQUEST, "bad_request", exception.getMessage());
	}

	@ExceptionHandler(MaxUploadSizeExceededException.class)
	ResponseEntity<Map<String, Object>> uploadTooLarge(MaxUploadSizeExceededException exception) {
		return response(HttpStatus.PAYLOAD_TOO_LARGE, "payload_too_large", "Uploaded image exceeds the maximum size.");
	}

	@ExceptionHandler(AttachmentTooLargeException.class)
	ResponseEntity<Map<String, Object>> attachmentTooLarge(AttachmentTooLargeException exception) {
		return response(HttpStatus.PAYLOAD_TOO_LARGE, "payload_too_large", exception.getMessage());
	}

	@ExceptionHandler(StorageUnavailableException.class)
	ResponseEntity<Map<String, Object>> storageUnavailable(StorageUnavailableException exception) {
		return response(HttpStatus.SERVICE_UNAVAILABLE, "storage_unavailable",
				"Attachment storage is temporarily unavailable.");
	}

	@ExceptionHandler(CatalogConflictException.class)
	ResponseEntity<Map<String, Object>> conflict(CatalogConflictException exception) {
		return response(HttpStatus.CONFLICT, "conflict", exception.getMessage());
	}

	@ExceptionHandler(InventoryOperationException.class)
	ResponseEntity<Map<String, Object>> inventoryConflict(InventoryOperationException exception) {
		return response(HttpStatus.CONFLICT, "inventory_conflict", exception.getMessage());
	}

	@ExceptionHandler(InvalidReceiptDataException.class)
	ResponseEntity<Map<String, Object>> invalidReceiptData(InvalidReceiptDataException exception) {
		return response(HttpStatus.BAD_REQUEST, "bad_request", exception.getMessage());
	}

	@ExceptionHandler(InvalidReceiptTransitionException.class)
	ResponseEntity<Map<String, Object>> invalidReceiptTransition(InvalidReceiptTransitionException exception) {
		return response(HttpStatus.CONFLICT, "conflict", exception.getMessage());
	}

	@ExceptionHandler(ReceiptAccessDeniedException.class)
	ResponseEntity<Map<String, Object>> receiptForbidden(ReceiptAccessDeniedException exception) {
		return response(HttpStatus.FORBIDDEN, "forbidden", exception.getMessage());
	}

	@ExceptionHandler({EmailAlreadyInUseException.class, InvalidRoleException.class})
	ResponseEntity<Map<String, Object>> badRequest(RuntimeException exception) {
		return response(HttpStatus.BAD_REQUEST, "bad_request", exception.getMessage());
	}

	@ExceptionHandler({InvalidCatalogQueryException.class, MethodArgumentTypeMismatchException.class,
			HttpMessageNotReadableException.class})
	ResponseEntity<Map<String, Object>> invalidRequest(Exception exception) {
		return response(HttpStatus.BAD_REQUEST, "bad_request", "Request parameters or body are invalid.");
	}

	@ExceptionHandler(DataIntegrityViolationException.class)
	ResponseEntity<Map<String, Object>> dataConflict(DataIntegrityViolationException exception) {
		return response(HttpStatus.CONFLICT, "conflict", "The request conflicts with existing data.");
	}

	@ExceptionHandler(MethodArgumentNotValidException.class)
	ResponseEntity<Map<String, Object>> validation(MethodArgumentNotValidException exception) {
		return response(HttpStatus.BAD_REQUEST, "bad_request", "Request validation failed.");
	}

	private ResponseEntity<Map<String, Object>> response(HttpStatus status, String error, String message) {
		return ResponseEntity.status(status).body(Map.of(
				"status", status.value(),
				"error", error,
				"message", message));
	}
}
