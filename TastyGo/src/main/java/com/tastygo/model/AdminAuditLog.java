package com.tastygo.model;

import java.sql.Timestamp;

/**
 * POJO mapped to ADMIN_AUDIT_LOG table in TastyGoDB.
 */
public class AdminAuditLog {

	private int logId;
	private int actorUserId;
	private String actorName;
	private String action;
	private String entityType;
	private int entityId;
	private String details;
	private Timestamp createdAt;

	public AdminAuditLog() {
	}

	public int getLogId() {
		return logId;
	}

	public void setLogId(int logId) {
		this.logId = logId;
	}

	public int getActorUserId() {
		return actorUserId;
	}

	public void setActorUserId(int actorUserId) {
		this.actorUserId = actorUserId;
	}

	public String getActorName() {
		return actorName;
	}

	public void setActorName(String actorName) {
		this.actorName = actorName;
	}

	public String getAction() {
		return action;
	}

	public void setAction(String action) {
		this.action = action;
	}

	public String getEntityType() {
		return entityType;
	}

	public void setEntityType(String entityType) {
		this.entityType = entityType;
	}

	public int getEntityId() {
		return entityId;
	}

	public void setEntityId(int entityId) {
		this.entityId = entityId;
	}

	public String getDetails() {
		return details;
	}

	public void setDetails(String details) {
		this.details = details;
	}

	public Timestamp getCreatedAt() {
		return createdAt;
	}

	public void setCreatedAt(Timestamp createdAt) {
		this.createdAt = createdAt;
	}
}
