package com.tastygo.DAO;

import java.util.List;

import com.tastygo.model.Payment;

public interface PaymentDAO {

	int addPayment(Payment payment);

	Payment getPaymentByOrderId(int orderId);

	List<Payment> getPaymentsByCustomer(int customerId);
}
