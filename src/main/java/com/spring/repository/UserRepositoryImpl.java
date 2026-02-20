package com.spring.repository;

import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.springframework.stereotype.Repository;

import com.spring.entity.UserEntity;

import lombok.RequiredArgsConstructor;

@Repository
@RequiredArgsConstructor
public class UserRepositoryImpl implements UserRepository {

    private final SessionFactory sessionFactory;

    private Session currentSession() {
        return sessionFactory.getCurrentSession();
    }

    @Override
    public Integer createUser(UserEntity user) {
        return (Integer) currentSession().save(user);
    }

    @Override
    public UserEntity getByEmail(String email) {
        if (email == null) return null;

        return currentSession()
                .createQuery(
                    "from UserEntity u where u.email = :email",
                    UserEntity.class
                )
                .setParameter("email", email)
                .uniqueResult();
    }

    @Override
    public UserEntity getByUsername(String username) {
        if (username == null) return null;

        return currentSession()
                .createQuery(
                    "from UserEntity u where u.username = :username",
                    UserEntity.class
                )
                .setParameter("username", username)
                .uniqueResult();
    }

    /**
     * ✅ Login lookup with role loaded (avoid LazyInitializationException)
     */
    @Override
    public UserEntity findByUsernameOrEmail(String usernameOrEmail) {
        if (usernameOrEmail == null) return null;

        String v = usernameOrEmail.trim().toLowerCase();

        return currentSession()
                .createQuery(
                    "select u from UserEntity u " +
                    "join fetch u.role r " +
                    "where lower(u.username) = :v or lower(u.email) = :v",
                    UserEntity.class
                )
                .setParameter("v", v)
                .uniqueResult();
    }

    @Override
    public UserEntity findById(Integer id) {
        if (id == null) return null;
        return currentSession().get(UserEntity.class, id);
    }

    // ✅ NEW
    @Override
    public int updateDeactivate(Integer userId, boolean deactivate) {
        if (userId == null) return 0;

        return currentSession()
                .createQuery("update UserEntity u set u.isDeactivate = :d where u.id = :id")
                .setParameter("d", deactivate)
                .setParameter("id", userId)
                .executeUpdate();
    }

    @Override
    public int update(UserEntity user) {
        if (user == null || user.getId() == null) return 0;
        currentSession().update(user);
        return 1;
    }

	
}
