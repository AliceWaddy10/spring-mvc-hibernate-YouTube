package com.spring.repository;

import java.util.List;

import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.springframework.stereotype.Repository;

import com.spring.entity.ReportEntity;

import lombok.RequiredArgsConstructor;

@Repository
@RequiredArgsConstructor
public class ReportRepositoryImpl implements ReportRepository {

    private final SessionFactory sessionFactory;

    private Session s() {
        return sessionFactory.getCurrentSession();
    }

    @Override
    public void save(ReportEntity report) {
        if (report == null) return;
        if (report.getId() == null) s().save(report);
        else s().merge(report);
    }

    @Override
    public ReportEntity findById(Integer id) {
        if (id == null) return null;
        return s().get(ReportEntity.class, id);
    }

    @Override
    public void deleteById(Integer id) {
        if (id == null) return;
        // Fast HQL delete (no need to fetch the entity)
        s().createQuery("delete from ReportEntity r where r.id = :id")
           .setParameter("id", id)
           .executeUpdate();
    }

    @Override
    public long countUnread() {
        Long c = s().createQuery(
                "select count(r.id) from ReportEntity r where r.read = false",
                Long.class
        ).uniqueResult();
        return c == null ? 0 : c;
    }

    @Override
    public List<ReportEntity> findTopUnread(int limit) {
        return s().createQuery(
                "select r from ReportEntity r where r.read = false order by r.createdAt desc",
                ReportEntity.class
        ).setMaxResults(limit)
         .list();
    }

    @Override
    public List<ReportEntity> findAllLatest(int limit) {
        return s().createQuery(
                "select r from ReportEntity r order by r.createdAt desc",
                ReportEntity.class
        ).setMaxResults(limit)
         .list();
    }

    @Override
    public void markRead(Integer id) {
        if (id == null) return;
        s().createQuery("update ReportEntity r set r.read = true where r.id = :id")
         .setParameter("id", id)
         .executeUpdate();
    }

    @Override
    public void markAllRead() {
        s().createQuery("update ReportEntity r set r.read = true where r.read = false")
         .executeUpdate();
    }

    @Override
    public void updateStatus(Integer id, ReportEntity.Status status) {
        if (id == null || status == null) return;
        s().createQuery("update ReportEntity r set r.status = :st where r.id = :id")
         .setParameter("st", status)
         .setParameter("id", id)
         .executeUpdate();
    }
}
