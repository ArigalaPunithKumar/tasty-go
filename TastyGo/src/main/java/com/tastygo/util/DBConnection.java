package com.tastygo.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/**
 * JDBC Connection utility class for TastyGoDB (MySQL 8.0+).
 * Follows the traditional DAO database connection pattern.
 */
public class DBConnection {

	private static final String DRIVER = "com.mysql.cj.jdbc.Driver";
	private static final String URL = getConfig("TASTYGO_DB_URL",
			"jdbc:mysql://localhost:3306/TastyGoDB?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC");
	private static final String USERNAME = getConfig("TASTYGO_DB_USER", "root");
	private static final String PASSWORD = getConfig("TASTYGO_DB_PASSWORD", "root");

	private DBConnection() {
		// Utility class; prevent direct instantiation
	}

	private static String getConfig(String key, String defaultValue) {
		String sysVal = System.getProperty(key);
		if (sysVal != null && !sysVal.trim().isEmpty()) {
			return sysVal.trim();
		}
		String envVal = System.getenv(key);
		if (envVal != null && !envVal.trim().isEmpty()) {
			return envVal.trim();
		}
		return defaultValue;
	}

	/**
	 * Loads the MySQL JDBC driver and returns an active Connection to TastyGoDB.
	 *
	 * @return active JDBC Connection
	 * @throws SQLException if driver loading or database connection fails
	 */
	public static Connection getConnection() throws SQLException {
		try {
			Class.forName(DRIVER);
		} catch (ClassNotFoundException e) {
			throw new SQLException("MySQL JDBC Driver not found. Ensure mysql-connector-j JAR is in WEB-INF/lib.", e);
		}
		return DriverManager.getConnection(URL, USERNAME, PASSWORD);
	}
}
