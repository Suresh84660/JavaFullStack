package com.example.booking.controller;

import com.example.booking.model.Booking;
import com.example.booking.model.ResourceEntity;
import com.example.booking.repository.BookingRepository;
import com.example.booking.repository.ResourceRepository;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.net.URI;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

@RestController
@RequestMapping("/api/bookings")
public class BookingController {
    private final BookingRepository bookingRepository;
    private final ResourceRepository resourceRepository;

    public BookingController(BookingRepository bookingRepository, ResourceRepository resourceRepository) {
        this.bookingRepository = bookingRepository;
        this.resourceRepository = resourceRepository;
    }

    @GetMapping
    public List<Booking> list() {
        return bookingRepository.findAll();
    }

    public static class CreateBookingRequest {
        public Long resourceId;
        public String customerName;
        public LocalDateTime startTime;
        public LocalDateTime endTime;
    }

    @PostMapping
    public ResponseEntity<?> create(@RequestBody CreateBookingRequest req) {
        if (req.startTime == null || req.endTime == null || req.startTime.isAfter(req.endTime)) {
            return ResponseEntity.badRequest().body("Invalid time range");
        }

        Optional<ResourceEntity> r = resourceRepository.findById(req.resourceId);
        if (r.isEmpty()) return ResponseEntity.badRequest().body("Resource not found");

        List<Booking> conflicts = bookingRepository.findOverlapping(req.resourceId, req.startTime, req.endTime);
        if (!conflicts.isEmpty()) {
            return ResponseEntity.status(409).body("Time slot already booked");
        }

        Booking b = new Booking(r.get(), req.customerName, req.startTime, req.endTime);
        Booking saved = bookingRepository.save(b);
        return ResponseEntity.created(URI.create("/api/bookings/" + saved.getId())).body(saved);
    }
}