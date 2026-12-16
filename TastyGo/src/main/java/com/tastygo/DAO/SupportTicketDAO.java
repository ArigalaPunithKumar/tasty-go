package com.tastygo.DAO;

import java.util.List;

import com.tastygo.model.SupportMessage;
import com.tastygo.model.SupportTicket;

public interface SupportTicketDAO {

	int createTicket(SupportTicket ticket, String initialMessage);

	List<SupportTicket> getAllTickets();

	List<SupportTicket> getTicketsByUser(int userId);

	List<SupportMessage> getMessagesByTicket(int ticketId);

	void addMessage(int ticketId, int senderUserId, String message);

	void updateTicketStatus(int ticketId, String status);
}
