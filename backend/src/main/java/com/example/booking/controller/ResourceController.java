package com.example.booking.controller;

import com.example.booking.model.ResourceEntity;
import com.example.booking.repository.ResourceRepository;
import jakarta.annotation.PostConstruct;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/resources")
public class ResourceController {
    private final ResourceRepository resourceRepository;

    public ResourceController(ResourceRepository resourceRepository) {
        this.resourceRepository = resourceRepository;
    }

    @PostConstruct
    public void initDefault() {
        if (resourceRepository.count() == 0) {
            resourceRepository.save(new ResourceEntity("Meeting Room A", "Small meeting room", 6));
            resourceRepository.save(new ResourceEntity("Meeting Room B", "Large meeting room", 12));
            resourceRepository.save(new ResourceEntity("Desk 1", "Hot desk", 1));
        }
    }

    @GetMapping
    public List<ResourceEntity> list() {
        return resourceRepository.findAll();
    }

    @PostMapping
    public ResourceEntity create(@RequestBody ResourceEntity r) {
        return resourceRepository.save(r);
    }

    @PutMapping("/{id}")
    public ResourceEntity update(@PathVariable Long id, @RequestBody ResourceEntity r) {
        return resourceRepository.findById(id).map(existing -> {
            existing.setName(r.getName());
            existing.setDescription(r.getDescription());
            existing.setCapacity(r.getCapacity());
            return resourceRepository.save(existing);
        }).orElseGet(() -> {
            r.setId(id);
            return resourceRepository.save(r);
        });
    }

    @DeleteMapping("/{id}")
    public void delete(@PathVariable Long id) {
        resourceRepository.deleteById(id);
    }
}