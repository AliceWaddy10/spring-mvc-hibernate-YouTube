package com.spring.service;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.spring.dto.ProfileUpdateForm;
import com.spring.entity.RoleEntity;
import com.spring.entity.UserEntity;
import com.spring.repository.ChannelRepository;
import com.spring.repository.RoleRepository;
import com.spring.repository.UserRepository;

import lombok.RequiredArgsConstructor;

@Service
@RequiredArgsConstructor
public class UserServiceImpl implements UserService {

    private final UserRepository userRepo;
    private final RoleRepository roleRepo;
    private final ChannelRepository channelRepo; // ✅ NEW

    @Override
    @Transactional
    public Integer register(UserEntity user) {
        if (user == null) throw new IllegalArgumentException("User is null");

        if (user.getUsername() != null) user.setUsername(user.getUsername().trim());
        if (user.getEmail() != null) user.setEmail(user.getEmail().trim().toLowerCase());

        if (user.getUsername() == null || user.getUsername().isEmpty())
            throw new RuntimeException("Username is required");

        if (user.getEmail() == null || user.getEmail().isEmpty())
            throw new RuntimeException("Email is required");

        RoleEntity roleUser = roleRepo.getRoleByName("USER");
        if (roleUser == null) roleUser = roleRepo.getRoleByName("user");
        if (roleUser == null) {
            throw new RuntimeException("Role USER not found. Insert roles first (ADMIN, USER).");
        }
        user.setRole(roleUser);

        if (userRepo.getByEmail(user.getEmail()) != null) {
            throw new RuntimeException("Email already exists");
        }
        if (userRepo.getByUsername(user.getUsername()) != null) {
            throw new RuntimeException("Username already exists");
        }

        return userRepo.createUser(user);
    }

    @Override
    @Transactional // ✅ IMPORTANT: must be transactional because we update DB here
    public UserEntity login(String usernameOrEmail, String password) {

        if (usernameOrEmail == null || usernameOrEmail.trim().isEmpty())
            throw new RuntimeException("Username or Email is required");

        if (password == null || password.trim().isEmpty())
            throw new RuntimeException("Password is required");

        UserEntity dbUser = userRepo.findByUsernameOrEmail(usernameOrEmail);
        if (dbUser == null) throw new RuntimeException("Account not found");

        if (dbUser.getPassword() == null || !dbUser.getPassword().equals(password)) {
            throw new RuntimeException("Incorrect password");
        }

        // ✅ banned still blocked
        if (Boolean.TRUE.equals(dbUser.getIsBan())) {
            throw new RuntimeException("Your account is banned.");
        }

        // ✅ AUTO-ACTIVATE user + all channels on login
        if (Boolean.TRUE.equals(dbUser.getIsDeactivate())) {
            dbUser.setIsDeactivate(false);

            // update user in DB
            userRepo.update(dbUser);

            // IMPORTANT: public video queries filter channel.isDeactivate
            channelRepo.activateAllByUser(dbUser.getId());
        }

        return dbUser;
    }

    @Override
    @Transactional
    public int deactivateAccount(Integer userId, boolean deactivate) {
        if (userId == null) return 0;
        return userRepo.updateDeactivate(userId, deactivate);
    }

    @Override
    @Transactional(readOnly = true)
    public UserEntity findById(Integer userId) {
        return userRepo.findById(userId);
    }

    @Override
    @Transactional
    public int update(UserEntity user) {
        return userRepo.update(user);
    }
    
    @Override
    public UserEntity updateProfile(Integer userId, ProfileUpdateForm form, String newAvatarPath) {

        UserEntity u = userRepo.findById(userId);
        if (u == null) throw new IllegalArgumentException("User not found.");

        // basic validations
        if (form.getEmail() == null || form.getEmail().trim().isEmpty()) {
            throw new IllegalArgumentException("Email is required.");
        }

        // update fields
        u.setFirstName(form.getFirstName());
        u.setLastName(form.getLastName());
        u.setUsername(form.getUsername());
        u.setEmail(form.getEmail());

        // avatar path update (optional)
        if (newAvatarPath != null && !newAvatarPath.trim().isEmpty()) {
            u.setProfilePath(newAvatarPath); // <-- change to your field name
        }

        // password update (optional)
        boolean wantsPasswordChange =
                form.getNewPassword() != null && !form.getNewPassword().trim().isEmpty();

        if (wantsPasswordChange) {
            if (form.getCurrentPassword() == null || form.getCurrentPassword().isEmpty()) {
                throw new IllegalArgumentException("Current password is required.");
            }
            if (!form.getNewPassword().equals(form.getConfirmPassword())) {
                throw new IllegalArgumentException("New password and confirm password do not match.");
            }

            // ✅ IMPORTANT: adjust based on your password storage
            // If you use BCrypt, verify & encode here.
            if (!u.getPassword().equals(form.getCurrentPassword())) {
                throw new IllegalArgumentException("Current password is incorrect.");
            }

            u.setPassword(form.getNewPassword());
        }

        userRepo.update(u);
        return u;
    }

}
