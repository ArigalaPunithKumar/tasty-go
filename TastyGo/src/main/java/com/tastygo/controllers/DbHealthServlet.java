package com.tastygo.controllers;

import java.io.IOException;
import java.io.PrintWriter;
import java.util.Map;

import com.tastygo.util.DBConnection;
import com.tastygo.util.DatabaseBootstrapListener;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/db-health")
public class DbHealthServlet extends HttpServlet {

	private static final long serialVersionUID = 1L;

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		if ("1".equals(req.getParameter("init"))) {
			DatabaseBootstrapListener.ensureSchemaReady();
		}
		Map<String, Object> summary = DBConnection.getHealthSummary();
		boolean connected = Boolean.TRUE.equals(summary.get("connected"));
		boolean tablesReady = Boolean.TRUE.equals(summary.get("tablesReady"));

		resp.setHeader("Cache-Control", "no-store, no-cache, must-revalidate");
		resp.setContentType("application/json");
		resp.setCharacterEncoding("UTF-8");
		resp.setStatus((connected && tablesReady) ? HttpServletResponse.SC_OK : HttpServletResponse.SC_SERVICE_UNAVAILABLE);

		PrintWriter out = resp.getWriter();
		out.print("{");
		out.print("\"connected\":" + connected + ",");
		out.print("\"tablesReady\":" + tablesReady + ",");
		out.print("\"hasUrl\":" + Boolean.TRUE.equals(summary.get("hasUrl")) + ",");
		out.print("\"hasUser\":" + Boolean.TRUE.equals(summary.get("hasUser")) + ",");
		out.print("\"urlTarget\":\"" + esc(summary.get("urlTarget")) + "\",");
		out.print("\"error\":\"" + esc(summary.get("error")) + "\"");
		out.print("}");
		out.flush();
	}

	private String esc(Object val) {
		if (val == null) {
			return "";
		}
		return String.valueOf(val).replace("\\", "\\\\").replace("\"", "\\\"").replace("\n", " ").replace("\r", " ");
	}
}
