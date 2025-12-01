package com.example.booking;

import com.example.booking.model.Booking;
import com.example.booking.model.ResourceEntity;
import com.example.booking.repository.BookingRepository;
import com.example.booking.repository.ResourceRepository;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.containers.MySQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;

import java.time.LocalDateTime;
import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;

@SpringBootTest
@Testcontainers
public class BookingRepositoryIntegrationTest {

    @Container
    static MySQLContainer<?> mysql = new MySQLContainer<>("mysql:8.0").withDatabaseName("booking_db").withUsername("test").withPassword("test");

    @DynamicPropertySource
    static void props(DynamicPropertyRegistry r) {
        r.add("spring.datasource.url", () -> mysql.getJdbcUrl());
        r.add("spring.datasource.username", () -> mysql.getUsername());
        r.add("spring.datasource.password", () -> mysql.getPassword());
    }

    @Autowired
    ResourceRepository resourceRepository;

    @Autowired
    BookingRepository bookingRepository;

    @Test
    void overlappingBookingsDetected() {
        ResourceEntity res = resourceRepository.save(new ResourceEntity("Room X", "Test room", 4));
        LocalDateTime start = LocalDateTime.now().plusHours(1);
        LocalDateTime end = start.plusHours(2);

        bookingRepository.save(new Booking(res, "Alice", start, end));

        // overlapping window
        List<Booking> conflicts = bookingRepository.findOverlapping(res.getId(), start.plusMinutes(30), end.plusHours(1));
        assertThat(conflicts).isNotEmpty();
    }

    @Test
    void nonOverlappingBookingsAllowed() {
        ResourceEntity res = resourceRepository.save(new ResourceEntity("Room Y", "Test room", 4));
        LocalDateTime start = LocalDateTime.now().plusHours(10);
        LocalDateTime end = start.plusHours(1);

        bookingRepository.save(new Booking(res, "Bob", start, end));

        // window before
        List<Booking> before = bookingRepository.findOverlapping(res.getId(), start.minusHours(3), start.minusHours(1));
        assertThat(before).isEmpty();
    }
}