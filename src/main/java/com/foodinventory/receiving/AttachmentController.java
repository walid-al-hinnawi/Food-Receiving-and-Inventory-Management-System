package com.foodinventory.receiving;

import org.springframework.core.io.InputStreamResource;
import org.springframework.http.CacheControl;
import org.springframework.http.ContentDisposition;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.bind.annotation.RequestPart;

import java.util.List;
import java.util.UUID;

@RestController
public class AttachmentController {

	private final AttachmentService attachmentService;

	public AttachmentController(AttachmentService attachmentService) {
		this.attachmentService = attachmentService;
	}

	@PostMapping(path = "/api/v1/receipt-items/{id}/attachments", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
	public ResponseEntity<AttachmentResponse> upload(
			@PathVariable UUID id,
			@RequestPart("file") MultipartFile file,
			@AuthenticationPrincipal Jwt jwt,
			Authentication authentication) {
		AttachmentResponse response = attachmentService.upload(
				id,
				file,
				UUID.fromString(jwt.getSubject()),
				hasRole(authentication, "ROLE_ADMIN"),
				hasRole(authentication, "ROLE_RECEIVER"),
				hasRole(authentication, "ROLE_QUALITY_INSPECTOR"));
		return ResponseEntity.status(HttpStatus.CREATED).body(response);
	}

	@GetMapping("/api/v1/receipt-items/{id}/attachments")
	public List<AttachmentResponse> list(@PathVariable UUID id) {
		return attachmentService.list(id);
	}

	@GetMapping("/api/v1/attachments/{id}")
	public ResponseEntity<InputStreamResource> download(@PathVariable UUID id) {
		AttachmentDownload attachment = attachmentService.load(id);
		HttpHeaders headers = new HttpHeaders();
		headers.setContentType(MediaType.parseMediaType(attachment.metadata().contentType()));
		headers.setContentLength(attachment.metadata().sizeBytes());
		headers.setContentDisposition(ContentDisposition.inline()
				.filename(attachment.metadata().originalFilename())
				.build());
		headers.setCacheControl(CacheControl.noStore());
		headers.set("X-Content-Type-Options", "nosniff");
		return ResponseEntity.ok().headers(headers).body(new InputStreamResource(attachment.content()));
	}

	@DeleteMapping("/api/v1/attachments/{id}")
	public ResponseEntity<Void> delete(
			@PathVariable UUID id,
			@AuthenticationPrincipal Jwt jwt,
			Authentication authentication) {
		boolean removedFromStorage = attachmentService.delete(
				id, UUID.fromString(jwt.getSubject()), hasRole(authentication, "ROLE_ADMIN"));
		return ResponseEntity.status(removedFromStorage ? HttpStatus.NO_CONTENT : HttpStatus.ACCEPTED).build();
	}

	private boolean hasRole(Authentication authentication, String role) {
		return authentication.getAuthorities().stream()
				.anyMatch(authority -> authority.getAuthority().equals(role));
	}
}
