package com.tastygo.DAO;

import java.util.List;

import com.tastygo.model.User;

public interface UserDAO {

	int addUser(User user);

	User getUser(int userId);

	User getUserByEmail(String email);

	void updateUser(User user);

	void updateLastLogin(int userId);

	void updateOnlineStatus(int userId, boolean isOnline);

	void updateLiveLocation(int userId, double lat, double lng);

	int countOnlineDeliveryAgents();

	User getActiveDeliveryAgent();

	void deleteUser(int userId);

	List<User> getAllUsers();
}
