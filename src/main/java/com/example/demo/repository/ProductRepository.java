package com.example.demo.repository;

import com.example.demo.model.Product;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface ProductRepository extends JpaRepository<Product, Long> {
    
    // Método customizado para buscar produtos por nome
    List<Product> findByNameContainingIgnoreCase(String name);
    
    // Método customizado para buscar produtos por faixa de preço
    List<Product> findByPriceBetween(Double minPrice, Double maxPrice);
}
