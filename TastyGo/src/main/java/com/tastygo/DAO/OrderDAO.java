package com.tastygo.DAO;

import java.util.List;

import com.tastygo.model.Order;
import com.tastygo.model.OrderItem;
import com.tastygo.model.Payment;

public interface OrderDAO {

	int addOrder(Order order);

	int placeOrderWithItems(Order order, List<OrderItem> orderItems);

	int placeOrderWithItemsAndPayment(Order order, List<OrderItem> orderItems, Payment payment);

	Order getOrder(int orderId);

	List<Order> getAllOrdersByUser(int customerId);

	List<Order> getAllOrdersByRestaurant(int restaurantId);

	List<Order> getAllOrders();

	List<Order> getOrdersVisibleToDeliveryAgent(int deliveryAgentId);

	List<Integer> getOrderIdsClaimedByOtherAgent(int deliveryAgentId);

	boolean claimOrderForDelivery(int orderId, int deliveryAgentId);

	boolean updateOrderStatusForDeliveryAgent(int orderId, int deliveryAgentId, String status);

	void updateOrderStatus(int orderId, String status);

	boolean assignDeliveryAgent(int orderId, int deliveryAgentId);

	boolean updateOrderDeliveryAddress(int orderId, int customerId, String deliveryAddress);

	boolean updateOrderCustomerLocation(int orderId, int customerId, String deliveryAddress, double lat, double lng);

	void deleteOrder(int orderId);
}
