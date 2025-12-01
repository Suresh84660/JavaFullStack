package com.example.booking.repository;

import com.example.booking.model.Booking;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.data.jpa.repository.JpaRepository;

import java.time.LocalDateTime;
import java.util.List;

public interface BookingRepository extends JpaRepository<Booking, Long> {
    @Query("SELECT b FROM Booking b WHERE b.resource.id = :resourceId AND b.startTime < :end AND b.endTime > :start")
    List<Booking> findOverlapping(@Param("resourceId") Long resourceId, @Param("start") LocalDateTime start, @Param("end") LocalDateTime end);
}