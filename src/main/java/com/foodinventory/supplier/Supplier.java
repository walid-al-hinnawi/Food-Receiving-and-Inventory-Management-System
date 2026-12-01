package com.foodinventory.supplier;

import com.foodinventory.common.persistence.AuditableEntity;
import com.foodinventory.receiving.GoodsReceipt;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.OneToMany;
import jakarta.persistence.Table;

import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

@Entity
@Table(name = "suppliers")
public class Supplier extends AuditableEntity {

	@Id
	@GeneratedValue(strategy = GenerationType.UUID)
	private UUID id;

	@Column(name = "name", nullable = false, length = 200)
	private String name;

	@Column(name = "contact_name", length = 160)
	private String contactName;

	@Column(name = "email", length = 320)
	private String email;

	@Column(name = "phone", nullable = false, length = 40)
	private String phone;

	@Column(name = "address", nullable = false, length = 500)
	private String address;

	@Column(name = "notes", length = 2000)
	private String notes;

	@Column(name = "active", nullable = false)
	private boolean active = true;

	@OneToMany(mappedBy = "supplier")
	private List<GoodsReceipt> receipts = new ArrayList<>();

	public Supplier() {
	}

	public UUID getId() {
		return id;
	}

	public String getName() {
		return name;
	}

	public void setName(String name) {
		this.name = name;
	}

	public String getContactName() {
		return contactName;
	}

	public void setContactName(String contactName) {
		this.contactName = contactName;
	}

	public String getEmail() {
		return email;
	}

	public void setEmail(String email) {
		this.email = email;
	}

	public String getPhone() {
		return phone;
	}

	public void setPhone(String phone) {
		this.phone = phone;
	}

	public String getAddress() {
		return address;
	}

	public void setAddress(String address) {
		this.address = address;
	}

	public String getNotes() {
		return notes;
	}

	public void setNotes(String notes) {
		this.notes = notes;
	}

	public boolean isActive() {
		return active;
	}

	public void setActive(boolean active) {
		this.active = active;
	}

	public List<GoodsReceipt> getReceipts() {
		return receipts;
	}
}
