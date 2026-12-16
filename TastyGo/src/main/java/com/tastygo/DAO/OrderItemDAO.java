package com.tastygo.DAO;

import java.util.List;

import com.tastygo.model.OrderItem;

public interface OrderItemDAO {

	void addOrderItem(OrderItem orderItem);

	void addOrderItemsBatch(List<OrderItem> orderItems);

	List<OrderItem> getOrderItems(int orderId);
}
